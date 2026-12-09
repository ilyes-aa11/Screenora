import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screenora/data/api/api_client.dart';
import 'package:screenora/data/api/synced_screen_time_repository.dart';
import 'package:screenora/data/local/local_screen_time_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/data/models/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStore store;
  late LocalScreenTimeRepository local;
  late List<http.Request> requests;

  const user = 'p@example.com';
  const adult =
      PersonalSession(name: 'P', email: user, parentalModeEnabled: false, token: 'token-1');

  const night = Schedule(
    id: 'sch_local',
    name: 'Night',
    startMinutes: 22 * 60,
    endMinutes: 7 * 60,
    weekdays: [0, 1],
    apps: ['com.game'],
  );

  /// A repository whose server answers with [handler].
  SyncedScreenTimeRepository repository(
      Future<http.Response> Function(http.Request request) handler) {
    final client = MockClient((request) {
      requests.add(request);
      return handler(request);
    });
    return SyncedScreenTimeRepository(
      local,
      ApiClient(store, httpClient: client, baseUrl: 'http://server'),
      store,
    );
  }

  http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

  Map<String, Object?> rules(
          {int goal = 0, Map<String, int> limits = const {}, List<Object> schedules = const []}) =>
      {'dailyGoal': goal, 'limits': limits, 'schedules': schedules};

  Future<void> signIn(Session session) => store.write(StorageKeys.session, session.toJson());

  List<String> calls() => [for (final r in requests) '${r.method} ${r.url.path}'];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.create();
    local = LocalScreenTimeRepository(store);
    requests = [];
  });

  test('a sync replaces local rules with the server ones, keeping schedule apps', () async {
    await signIn(adult);
    await local.saveSchedules(user, [night]);
    await local.saveAppLimit(user, 'com.old', 5);
    await store.write(StorageKeys.rulesSync(user), 'clean');
    final repo = repository((_) async => json(rules(
          goal: 120,
          limits: {'com.video': 30},
          schedules: [
            {
              'id': '9',
              'name': 'Night',
              'start': '21:00',
              'end': '06:00',
              'weekdays': [4],
              'enabled': true
            },
          ],
        )));

    final results = await Future.wait([
      repo.fetchDailyGoal(user),
      repo.fetchSchedules(user),
    ]);
    final limits = await local.readLimits(user);

    expect(calls(), ['GET /account/rules'], reason: 'parallel reads share one sync');
    expect(results[0], 120);
    expect(limits, {'com.video': 30});
    final schedule = (results[1] as List<Schedule>).single;
    expect(schedule.startMinutes, 21 * 60);
    expect(schedule.weekdays, [4]);
    expect(schedule.id, 'sch_local');
    expect(schedule.apps, ['com.game']);
  });

  test('a first sync with an empty server uploads the rules on this phone', () async {
    await signIn(adult);
    await local.saveDailyGoal(user, 90);
    await local.saveAppLimit(user, 'com.game', 0);
    await local.saveSchedules(user, [night]);
    final repo = repository(
        (request) async => request.method == 'GET' ? json(rules()) : json({'message': 'ok'}));

    expect(await repo.fetchDailyGoal(user), 90);

    expect(calls(), [
      'GET /account/rules',
      'PUT /screen_limit/personal',
      'PUT /app_limit/personal/com.game',
      'PUT /scheduled_window/personal',
    ]);
    expect(jsonDecode(requests[2].body), {'limit': 0});
    expect(jsonDecode(requests[3].body), {
      'schedules': [
        {
          'name': 'Night',
          'start': '22:00',
          'end': '07:00',
          'weekdays': [0, 1],
          'enabled': true
        },
      ],
    });
    expect(store.read<String>(StorageKeys.rulesSync(user), (j) => j! as String), 'clean');
  });

  test('changes made offline are sent on the next sign-in', () async {
    await signIn(adult);
    var online = true;
    final repo = repository((request) async {
      if (!online) throw const SocketException('offline');
      return request.method == 'GET'
          ? json(rules(goal: 60, limits: {'com.gone': 10}))
          : json({'message': 'ok'});
    });
    await repo.fetchDailyGoal(user); // pulls goal 60 and com.gone

    online = false;
    await repo.saveAppLimit(user, 'com.game', 15);
    await repo.saveAppLimit(user, 'com.gone', null);
    expect(store.read<String>(StorageKeys.rulesSync(user), (j) => j! as String), 'dirty');
    expect(await local.readLimits(user), {'com.game': 15}, reason: 'saved locally anyway');

    online = true;
    requests.clear();
    await signIn(adult.copyWith(token: 'token-2'));
    await repo.fetchDailyGoal(user);

    expect(calls(), [
      'GET /account/rules',
      'PUT /app_limit/personal/com.game',
      'DELETE /app_limit/personal/com.gone',
      'PUT /scheduled_window/personal',
    ]);
    expect(await local.readLimits(user), {'com.game': 15}, reason: 'not overwritten by the server');
  });

  test('offline at load: local rules are used and the sync is retried', () async {
    await signIn(adult);
    await local.saveDailyGoal(user, 45);
    var online = false;
    final repo = repository((_) async {
      if (!online) throw const SocketException('offline');
      return json(rules(goal: 45));
    });

    expect(await repo.fetchDailyGoal(user), 45);
    online = true;
    await repo.fetchDailyGoal(user);

    expect(calls(), ['GET /account/rules', 'GET /account/rules']);
  });

  test('a child device never calls the personal routes', () async {
    await signIn(const ChildSession(profileId: '7', childName: 'Sam', token: 'device'));
    final repo = repository((_) async => json(rules()));

    await repo.fetchDailyGoal('7');
    await repo.saveDailyGoal('7', 30);

    expect(requests, isEmpty);
    expect(await local.fetchDailyGoal('7'), 30);
  });
}
