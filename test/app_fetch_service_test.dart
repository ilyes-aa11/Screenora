import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/data/services/app_fetch_service.dart';

void main() {
  const channel = MethodChannel('screenora/screen_time');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    AppFetchService.clearIconCache();
  });

  test('fetches an app icon once and serves it from the cache', () async {
    final png = Uint8List.fromList([137, 80, 78, 71]);
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getAppIcon');
      expect(call.arguments, {'appId': 'com.example'});
      calls++;
      return png;
    });

    // Two badges asking at the same time share one native call.
    final results = await Future.wait([
      AppFetchService.fetchAppIcon('com.example'),
      AppFetchService.fetchAppIcon('com.example'),
    ]);
    await AppFetchService.fetchAppIcon('com.example');

    expect(results, [png, png]);
    expect(AppFetchService.cachedAppIcon('com.example'), png);
    expect(calls, 1);
  });

  test('icon is null when the app has none or the platform is missing', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    expect(await AppFetchService.fetchAppIcon('gone.app'), isNull);

    messenger.setMockMethodCallHandler(channel, null);
    expect(await AppFetchService.fetchAppIcon('other.app'), isNull);
  });

  test('fetches installed apps with package ID, name, and category', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getInstalledApps');
      return [
        {
          'appId': 'com.example.social',
          'name': 'Example Social',
          'category': 'Social',
        },
      ];
    });

    final apps = await AppFetchService.fetchInstalledApps();

    expect(apps, hasLength(1));
    expect(
      apps.single,
      isA<TrackedApp>()
          .having((app) => app.appId, 'appId', 'com.example.social')
          .having((app) => app.name, 'name', 'Example Social')
          .having((app) => app.category, 'category', 'Social'),
    );
  });

  test('fetches installed apps with today\'s usage in minutes', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getInstalledAppsWithUsage');
      return [
        {'appId': 'a.used', 'name': 'Used', 'category': 'Social', 'usageMs': 125000},
        {'appId': 'b.unused', 'name': 'Unused', 'category': 'Other', 'usageMs': 0},
      ];
    });

    final apps = await AppFetchService.fetchInstalledAppsWithUsage();

    expect(apps.map((a) => a.minutesUsed), [2, 0]);
  });

  test('maps NO_PERMISSION to UsagePermissionException', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'NO_PERMISSION', message: 'denied');
    });

    expect(
      AppFetchService.fetchInstalledAppsWithUsage(),
      throwsA(isA<UsagePermissionException>()),
    );
  });

  test('refreshUsage updates minutes and keeps limits', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getTodayUsageByApp');
      return {'a.used': 600000};
    });

    final refreshed = await AppFetchService.refreshUsage(const [
      TrackedApp(name: 'Used', appId: 'a.used', category: 'Social', limit: 30),
      TrackedApp(name: 'Idle', appId: 'b.idle', category: 'Other', minutesUsed: 5),
    ]);

    expect(refreshed[0].minutesUsed, 10);
    expect(refreshed[0].limit, 30);
    expect(refreshed[1].minutesUsed, 0);
  });
}
