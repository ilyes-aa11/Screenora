import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/data/repositories/screen_time_repository.dart';
import 'package:screenora/data/services/app_blocker_service.dart';
import 'package:screenora/state/screen_time_controller.dart';

void main() {
  const channel = MethodChannel('screenora/screen_time');
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('AppBlockerService', () {
    test('setRules sends limits and the daily limit to the native blocker', () async {
      MethodCall? sent;
      messenger.setMockMethodCallHandler(channel, (call) async {
        sent = call;
        return null;
      });

      await AppBlockerService.setRules({'com.video': 30, 'com.game': 0}, 120);

      expect(sent?.method, 'setBlockingRules');
      expect(sent?.arguments, {
        'limits': {'com.video': 30, 'com.game': 0},
        'dailyGoal': 120,
      });
    });

    test('does nothing off Android', () async {
      await AppBlockerService.setRules({'a': 1}, 0);
      await AppBlockerService.stop();
      expect(await AppBlockerService.hasOverlayPermission(), isTrue);
    });
  });

  group('ScreenTimeController.syncBlocking', () {
    test('sends only apps with a limit, and skips unchanged rules', () async {
      final repository = _RecordingRepository();
      final controller = ScreenTimeController(repository);
      const apps = [
        TrackedApp(name: 'Video', appId: 'com.video', category: 'Video', limit: 30),
        TrackedApp(name: 'Game', appId: 'com.game', category: 'Games', limit: 0),
        TrackedApp(name: 'Notes', appId: 'com.notes', category: 'Other'),
      ];

      await controller.syncBlocking(apps, 120);
      await controller.syncBlocking(apps.reversed.toList(), 120); // same rules
      await controller.syncBlocking(apps, 90); // new daily limit

      expect(repository.applied.map((r) => r.$1), [
        {'com.video': 30, 'com.game': 0},
        {'com.video': 30, 'com.game': 0},
      ]);
      expect(repository.applied.map((r) => r.$2), [120, 90]);
    });

    test('resends after stopBlocking', () async {
      final repository = _RecordingRepository();
      final controller = ScreenTimeController(repository);
      const apps = [TrackedApp(name: 'A', appId: 'a', category: 'Other', limit: 5)];

      await controller.syncBlocking(apps, 0);
      await controller.stopBlocking();
      await controller.syncBlocking(apps, 0);

      expect(repository.applied, hasLength(2));
      expect(repository.stopped, 1);
    });
  });
}

class _RecordingRepository implements ScreenTimeRepository {
  final applied = <(Map<String, int>, int)>[];
  var stopped = 0;

  @override
  Future<void> applyBlockingRules(Map<String, int> limits, int dailyGoal) async {
    applied.add((Map.of(limits), dailyGoal));
  }

  @override
  Future<void> stopBlocking() async => stopped++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
