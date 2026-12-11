import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screenora/data/api/api_client.dart';
import 'package:screenora/data/api/api_family_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/child_profile.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/data/services/push_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the native push channel.
class FakePushService implements PushService {
  String? token = 'push-1';
  final sources = <String>[];
  final controller = StreamController<PushEvent>.broadcast();

  @override
  Stream<PushEvent> get events => controller.stream;

  @override
  Future<String?> getToken() async => token;

  @override
  Future<void> setRemoteRulesSource(String apiUrl, String token) async => sources.add('$apiUrl $token');
}

void main() {
  late LocalStore store;
  late List<http.Request> requests;
  late FakePushService push;

  const parent = PersonalSession(
    name: 'P',
    email: 'p@example.com',
    parentalModeEnabled: true,
    token: 'parent-token',
  );
  const child = ChildSession(profileId: '7', childName: 'Sam', token: 'device-token');

  /// A repository whose server answers with [handler].
  ApiFamilyRepository repository(Future<http.Response> Function(http.Request request) handler) {
    final client = MockClient((request) {
      requests.add(request);
      return handler(request);
    });
    return ApiFamilyRepository(
      ApiClient(store, httpClient: client, baseUrl: 'http://server'),
      store,
      push: push,
    );
  }

  http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

  Future<void> signIn(Session session) => store.write(StorageKeys.session, session.toJson());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.create();
    requests = [];
    push = FakePushService();
  });

  test('fetchChildren maps server profiles, keyed by profile id', () async {
    await signIn(parent);
    final repo = repository((_) async => json({
          'profiles': [
            {
              'profileId': 7,
              'childName': 'Sam',
              'linked': true,
              'deviceName': 'Pixel 8',
              'lastSeenAt': DateTime.now().toUtc().toIso8601String(),
              'pairingCode': null,
              'pairingExpiresAt': null,
              'dailyGoal': 90,
              'limits': {'com.roblox.client': 0},
              'schedules': [
                {'id': '3', 'name': 'Night', 'start': '21:00', 'end': '07:00', 'weekdays': [0, 6], 'enabled': true},
              ],
            },
          ],
        }));

    final children = await repo.fetchChildren(parent.email);

    expect(requests.single.url.path, '/child/profiles');
    expect(requests.single.headers['Authorization'], 'Bearer parent-token');
    final sam = children.single;
    expect(sam.id, '7');
    expect(sam.linked, isTrue);
    expect(sam.deviceName, 'Pixel 8');
    expect(sam.dailyGoal, 90);
    expect(sam.limits, {'com.roblox.client': 0});
    expect(sam.schedules.single.startMinutes, 21 * 60);
    expect(sam.schedules.single.weekdays, [0, 6]);
    expect(await repo.fetchStatus(sam), ChildStatus.active);
  });

  test('rule changes go to the package-keyed and whole-list routes', () async {
    await signIn(parent);
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.setAppLimit('7', 'com.roblox.client', 0);
    await repo.setAppLimit('7', 'com.roblox.client', null);
    await repo.setDailyGoal('7', 0);
    await repo.saveSchedules('7', const [
      Schedule(id: 'a', name: 'Night', startMinutes: 1260, endMinutes: 420, weekdays: [0, 1]),
    ]);

    expect([for (final r in requests) '${r.method} ${r.url.path}'], [
      'PUT /app_limit/parental/7/com.roblox.client',
      'DELETE /app_limit/parental/7/com.roblox.client',
      'PUT /screen_limit/parental/7',
      'PUT /scheduled_window/parental/7',
    ]);
    expect(jsonDecode(requests[0].body), {'limit': 0});
    expect(jsonDecode(requests[2].body), {'limit': 0});
    final schedule = (jsonDecode(requests[3].body)['schedules'] as List).single as Map;
    expect(schedule['start'], '21:00');
    expect(schedule['end'], '07:00');
    expect(schedule['weekdays'], [0, 1]);
  });

  test('a failed save throws the server message', () async {
    await signIn(parent);
    final repo = repository((_) async => json({'message': 'Package not linked to child'}, 400));

    expect(
      () => repo.setAppLimit('7', 'com.example', 30),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Package not linked to child')),
    );
  });

  test('a child device gets its rules with the device token', () async {
    await signIn(child);
    final repo = repository((request) async => switch (request.url.path) {
          '/child/device/me' => json({'deviceId': 'uuid', 'profileId': 7, 'childName': 'Sam'}),
          '/child/device/rules' => json({
              'dailyGoal': 120,
              'limits': {'com.zhiliaoapp.musically': 30},
              'schedules': <Object>[],
            }),
          _ => json({}, 404),
        });

    final profile = await repo.fetchForChild(child);

    expect(requests.first.headers['Authorization'], 'Bearer device-token');
    expect(profile!.id, '7');
    expect(profile.name, 'Sam');
    expect(profile.dailyGoal, 120);
    expect(profile.limits, {'com.zhiliaoapp.musically': 30});
    // The native side can now fetch rules itself when a push arrives.
    expect(push.sources, ['http://server device-token']);
  });

  test('an unlinked child device gets null; offline it keeps the last rules', () async {
    await signIn(child);
    var mode = 'ok';
    final repo = repository((request) async {
      if (mode == 'offline') throw const SocketException('no network');
      if (mode == 'unlinked') return json({'message': 'unlinked'}, 403);
      return request.url.path == '/child/device/me'
          ? json({'childName': 'Sam'})
          : json({'dailyGoal': 45, 'limits': <String, int>{}, 'schedules': <Object>[]});
    });

    expect((await repo.fetchForChild(child))!.dailyGoal, 45);
    mode = 'offline';
    expect((await repo.fetchForChild(child))!.dailyGoal, 45);
    mode = 'unlinked';
    expect(await repo.fetchForChild(child), isNull);
    mode = 'offline';
    // The cache is dropped once the server says the device is unlinked.
    expect(() => repo.fetchForChild(child), throwsA(isA<SocketException>()));
  });

  test('reportDevice sends the app list only when it changes', () async {
    await signIn(child);
    final repo = repository((_) async => json({'message': 'ok'}));
    const apps = [TrackedApp(name: 'Roblox', appId: 'com.roblox.client', category: 'Games')];

    await repo.reportDevice(child, apps);
    await repo.reportDevice(child, apps);

    expect([for (final r in requests) '${r.method} ${r.url.path}'], [
      'PATCH /child/device',
      'PUT /child/device/packages',
      'PATCH /child/device',
    ]);
    expect(jsonDecode(requests[1].body), {
      'packages': [
        {'packageName': 'com.roblox.client', 'appLabel': 'Roblox'},
      ],
    });
  });

  test('reportDevice resends the app list after the device is linked again', () async {
    await signIn(child);
    final repo = repository((_) async => json({'message': 'ok'}));
    const apps = [TrackedApp(name: 'Roblox', appId: 'com.roblox.client', category: 'Games')];
    const relinked = ChildSession(profileId: '7', childName: 'Sam', token: 'new-device-token');

    await repo.reportDevice(child, apps);
    await signIn(relinked);
    await repo.reportDevice(relinked, apps);

    expect([for (final r in requests) '${r.method} ${r.url.path}'], [
      'PATCH /child/device',
      'PUT /child/device/packages',
      'PATCH /child/device',
      'PUT /child/device/packages',
    ]);
  });

  test('registerPushToken sends the token once per session and token', () async {
    await signIn(parent);
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.registerPushToken(parent);
    await repo.registerPushToken(parent);
    push.token = 'push-2';
    await repo.registerPushToken(parent);

    expect([for (final r in requests) '${r.method} ${r.url.path} ${r.body}'], [
      'PUT /account/push-token {"token":"push-1"}',
      'PUT /account/push-token {"token":"push-2"}',
    ]);
  });

  test('a child device registers its push token with the device token', () async {
    await signIn(child);
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.registerPushToken(child);

    expect(requests.single.url.path, '/child/device/push-token');
    expect(requests.single.headers['Authorization'], 'Bearer device-token');
  });

  test('without push support nothing is registered', () async {
    await signIn(parent);
    push.token = null;
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.registerPushToken(parent);

    expect(requests, isEmpty);
  });

  test('signing out removes an adult push token; a child keeps its own', () async {
    await signIn(parent);
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.unregisterPushToken(parent);
    await repo.unregisterPushToken(child);

    expect([for (final r in requests) '${r.method} ${r.url.path}'], ['DELETE /account/push-token']);
  });

  test('push messages surface as remote changes', () async {
    final repo = repository((_) async => json({}));
    final changes = <void>[];
    final subscription = repo.remoteChanges.listen(changes.add);

    push.controller.add(const PushEvent('rules_changed'));
    await Future<void>.delayed(Duration.zero);

    expect(changes, hasLength(1));
    await subscription.cancel();
  });
}
