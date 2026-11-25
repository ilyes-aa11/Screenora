import '../models/focus_settings.dart';
import '../models/schedule.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';
import '../repositories/screen_time_repository.dart';
import 'demo_data.dart';
import 'local_store.dart';

/// Stores screen-time rules on the device and serves sample usage numbers.
class LocalScreenTimeRepository implements ScreenTimeRepository {
  LocalScreenTimeRepository(this._store);

  final LocalStore _store;

  @override
  Future<List<TrackedApp>> fetchApps(String userId) async {
    final saved = _store.read<List<TrackedApp>>(StorageKeys.apps(userId), _decodeApps) ?? const [];
    // Start from the full catalogue so newly added apps always appear.
    return [
      for (final app in DemoData.apps)
        saved.firstWhere((s) => s.name == app.name, orElse: () => app),
    ];
  }

  @override
  Future<void> saveAppLimit(String userId, String appName, int? limit) async {
    final apps = await fetchApps(userId);
    final updated = [
      for (final app in apps) app.name == appName ? app.withLimit(limit) : app,
    ];
    await _store.write(
      StorageKeys.apps(userId),
      updated.map((app) => app.toJson()).toList(),
    );
  }

  @override
  Future<int> fetchDailyGoal(String userId) async {
    return _store.read<int>(StorageKeys.goal(userId), (json) => (json! as num).toInt()) ??
        DemoData.defaultDailyGoal;
  }

  @override
  Future<void> saveDailyGoal(String userId, int minutes) {
    return _store.write(StorageKeys.goal(userId), minutes);
  }

  @override
  Future<List<Schedule>> fetchSchedules(String userId) async {
    return _store.read<List<Schedule>>(
          StorageKeys.schedules(userId),
          (json) => (json! as List<dynamic>)
              .map((e) => Schedule.fromJson(e as Map<String, dynamic>))
              .toList(),
        ) ??
        DemoData.schedules;
  }

  @override
  Future<void> saveSchedules(String userId, List<Schedule> schedules) {
    return _store.write(
      StorageKeys.schedules(userId),
      schedules.map((s) => s.toJson()).toList(),
    );
  }

  @override
  Future<FocusSettings> fetchFocusSettings(String userId) async {
    return _store.read<FocusSettings>(
          StorageKeys.focus(userId),
          (json) => FocusSettings.fromJson(json! as Map<String, dynamic>),
        ) ??
        DemoData.focusSettings;
  }

  @override
  Future<void> saveFocusSettings(String userId, FocusSettings settings) {
    return _store.write(StorageKeys.focus(userId), settings.toJson());
  }

  @override
  Future<WeeklyActivity> fetchWeeklyActivity(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayIndex = today.weekday - 1;
    return WeeklyActivity(
      weekStart: today.subtract(Duration(days: todayIndex)),
      // Past days get sample data; today and later days are empty.
      currentWeek: [
        for (var i = 0; i < 7; i++) i < todayIndex ? DemoData.currentWeekSamples[i] : null,
      ],
      previousWeek: DemoData.previousWeek,
    );
  }

  @override
  Future<void> clear(String userId) async {
    await _store.remove(StorageKeys.apps(userId));
    await _store.remove(StorageKeys.goal(userId));
    await _store.remove(StorageKeys.schedules(userId));
    await _store.remove(StorageKeys.focus(userId));
  }

  static List<TrackedApp> _decodeApps(Object? json) {
    return (json! as List<dynamic>)
        .map((e) => TrackedApp.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
