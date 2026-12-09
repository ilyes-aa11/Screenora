import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/data/local/local_screen_time_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const channel = MethodChannel('screenora/screen_time');
  const user = 'u1';
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  late List<MethodCall> calls;
  late bool permission;
  late List<Map<String, Object>> installed;

  Future<LocalScreenTimeRepository> repo([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    return LocalScreenTimeRepository(await LocalStore.create());
  }

  setUp(() {
    calls = [];
    permission = true;
    installed = [
      {'appId': 'com.b', 'name': 'Bravo', 'category': 'Social', 'usageMs': 30 * 60000},
      {'appId': 'com.a', 'name': 'Alpha', 'category': 'Games', 'usageMs': 5 * 60000},
    ];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'hasUsagePermission':
          return permission;
        case 'getInstalledApps':
          return [
            for (final app in installed) {...app}..remove('usageMs'),
          ];
        case 'getInstalledAppsWithUsage':
          if (!permission) throw PlatformException(code: 'NO_PERMISSION');
          return installed;
      }
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('returns device apps sorted, with live usage and saved limits', () async {
    final r = await repo();
    await r.saveAppLimit(user, 'com.b', 45);

    installed[0]['usageMs'] = 50 * 60000; // more usage since the limit was saved
    final apps = await r.fetchApps(user);

    expect(apps.map((a) => a.name), ['Alpha', 'Bravo']);
    expect(apps[1].minutesUsed, 50);
    expect(apps[1].limit, 45);
    expect(apps[0].limit, isNull);
  });

  test('uninstalled apps drop out of the list', () async {
    final r = await repo();
    await r.saveAppLimit(user, 'com.a', 10);
    installed.removeWhere((app) => app['appId'] == 'com.a');

    final apps = await r.fetchApps(user);

    expect(apps.map((a) => a.appId), ['com.b']);
  });

  test('saveAppLimit does not call the device and null removes the rule', () async {
    final r = await repo();
    await r.saveAppLimit(user, 'com.a', 0);
    await r.saveAppLimit(user, 'com.a', null);

    expect(calls, isEmpty);
    expect((await r.fetchApps(user)).every((a) => a.limit == null), isTrue);
  });

  test('without usage access, apps are listed with 0 minutes', () async {
    permission = false;
    final r = await repo();

    final apps = await r.fetchApps(user);

    expect(apps, hasLength(2));
    expect(apps.every((a) => a.minutesUsed == 0), isTrue);
    expect(await r.hasUsageAccess(), isFalse);
  });

  test('migrates the old saved-list format, matching by name when appId is missing', () async {
    final r = await repo({
      StorageKeys.apps(user): jsonEncode([
        {'name': 'Alpha', 'category': 'Games', 'minutesUsed': 99, 'limit': 20},
        {'name': 'Bravo', 'appId': 'com.b', 'category': 'Social', 'limit': 0},
        {'name': 'Gone', 'category': 'Other', 'limit': 5},
        {'name': 'NoRule', 'appId': 'com.x', 'category': 'Other', 'limit': null},
      ]),
    });

    final apps = await r.fetchApps(user);

    expect(apps.firstWhere((a) => a.appId == 'com.a').limit, 20);
    expect(apps.firstWhere((a) => a.appId == 'com.a').minutesUsed, 5);
    expect(apps.firstWhere((a) => a.appId == 'com.b').isBlocked, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString(StorageKeys.apps(user))!), {'com.a': 20, 'com.b': 0});
  });

  test('shows no apps when the native side is missing', () async {
    messenger.setMockMethodCallHandler(channel, null);
    final r = await repo();

    expect(await r.fetchApps(user), isEmpty);
    expect(await r.hasUsageAccess(), isTrue);
  });

  group('weekly activity', () {
    final now = DateTime.now();
    final todayIndex = now.weekday - 1;

    test('comes from the device: last week, then this week up to today', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'getDailyScreenTime') return null;
        final requested = (call.arguments as Map)['days'] as int;
        expect(requested, 8 + todayIndex); // Monday of last week through today
        // Oldest day has no data; the rest are 1, 2, 3… hours (+30 s, rounded down).
        return [null, for (var i = 1; i < requested; i++) i * 3600000 + 30000];
      });
      final r = await repo();

      final weekly = await r.fetchWeeklyActivity(user);

      expect(weekly.weekStart, DateTime(now.year, now.month, now.day - todayIndex));
      expect(weekly.previousWeek, [null, 60, 120, 180, 240, 300, 360]);
      expect(weekly.currentWeek, [
        for (var i = 0; i < 7; i++) i <= todayIndex ? (7 + i) * 60 : null,
      ]);
    });

    test('is empty without usage access or off Android', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'NO_PERMISSION');
      });
      final noAccess = await (await repo()).fetchWeeklyActivity(user);
      expect([...noAccess.previousWeek, ...noAccess.currentWeek], everyElement(isNull));

      messenger.setMockMethodCallHandler(channel, null);
      final offDevice = await (await repo()).fetchWeeklyActivity(user);
      expect([...offDevice.previousWeek, ...offDevice.currentWeek], everyElement(isNull));
    });
  });
}
