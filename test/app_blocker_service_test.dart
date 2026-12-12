import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/data/repositories/screen_time_repository.dart';
import 'package:screenora/data/services/app_blocker_service.dart';
import 'package:screenora/state/screen_time/screen_time_cubit.dart';

void main() {
  const channel = MethodChannel('screenora/screen_time');
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  const night = Schedule(
    id: 'n',
    name: 'Night',
    startMinutes: 22 * 60,
    endMinutes: 7 * 60,
    weekdays: [0, 6],
  );

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('AppBlockerService', () {
    test('setRules sends limits, the daily limit and schedules to the native blocker', () async {
      MethodCall? sent;
      messenger.setMockMethodCallHandler(channel, (call) async {
        sent = call;
        return null;
      });

      await AppBlockerService.setRules({'com.video': 30, 'com.game': 0}, 120, [night]);

      expect(sent?.method, 'setBlockingRules');
      expect(sent?.arguments, {
        'limits': {'com.video': 30, 'com.game': 0},
        'dailyGoal': 120,
        'schedules': [
          {
            'id': 'n',
            'name': 'Night',
            'start': '22:00',
            'end': '07:00',
            'weekdays': [0, 6],
            'enabled': true,
          },
        ],
      });
    });

    test('does nothing off Android', () async {
      await AppBlockerService.setRules({'a': 1}, 0, const []);
      await AppBlockerService.stop();
      expect(await AppBlockerService.hasOverlayPermission(), isTrue);
    });
  });

  group('ScreenTimeCubit.syncBlocking', () {
    test('sends only apps with a limit, and skips unchanged rules', () async {
      final repository = _RecordingRepository();
      final cubit = ScreenTimeCubit(repository);
      const apps = [
        TrackedApp(name: 'Video', appId: 'com.video', category: 'Video', limit: 30),
        TrackedApp(name: 'Game', appId: 'com.game', category: 'Games', limit: 0),
        TrackedApp(name: 'Notes', appId: 'com.notes', category: 'Other'),
      ];

      await cubit.syncBlocking(apps, 120, const []);
      await cubit.syncBlocking(apps.reversed.toList(), 120, const []); // same rules
      await cubit.syncBlocking(apps, 90, const []); // new daily limit

      expect(repository.applied.map((r) => r.$1), [
        {'com.video': 30, 'com.game': 0},
        {'com.video': 30, 'com.game': 0},
      ]);
      expect(repository.applied.map((r) => r.$2), [120, 90]);
    });

    test('sends schedules that are on, again whenever they change', () async {
      final repository = _RecordingRepository();
      final cubit = ScreenTimeCubit(repository);

      await cubit.syncBlocking(const [], 0, [night]);
      await cubit.syncBlocking(const [], 0, [night.copyWith()]); // same rules
      await cubit.syncBlocking(const [], 0, [night.copyWith(endMinutes: 8 * 60)]);
      await cubit.syncBlocking(const [], 0, [night.copyWith(enabled: false)]);

      expect(
        [
          for (final (_, _, schedules) in repository.applied)
            [for (final s in schedules) s.endMinutes],
        ],
        [
          [7 * 60],
          [8 * 60],
          <int>[],
        ],
      );
    });

    test('resends after stopBlocking', () async {
      final repository = _RecordingRepository();
      final cubit = ScreenTimeCubit(repository);
      const apps = [TrackedApp(name: 'A', appId: 'a', category: 'Other', limit: 5)];

      await cubit.syncBlocking(apps, 0, const []);
      await cubit.stopBlocking();
      await cubit.syncBlocking(apps, 0, const []);

      expect(repository.applied, hasLength(2));
      expect(repository.stopped, 1);
    });
  });
}

class _RecordingRepository implements ScreenTimeRepository {
  final applied = <(Map<String, int>, int, List<Schedule>)>[];
  var stopped = 0;

  @override
  Future<void> applyBlockingRules(
    Map<String, int> limits,
    int dailyGoal,
    List<Schedule> schedules,
  ) async {
    applied.add((Map.of(limits), dailyGoal, schedules));
  }

  @override
  Future<void> stopBlocking() async => stopped++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
