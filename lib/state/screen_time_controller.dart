import 'package:flutter/foundation.dart';

import '../data/models/focus_settings.dart';
import '../data/models/schedule.dart';
import '../data/models/tracked_app.dart';
import '../data/models/weekly_activity.dart';
import '../data/repositories/screen_time_repository.dart';

/// Usage numbers and the personal rules (limits, goal, schedules, focus).
///
/// Changes are applied to the UI first, then saved through the repository.
class ScreenTimeController extends ChangeNotifier {
  ScreenTimeController(this._repository);

  final ScreenTimeRepository _repository;

  String _userId = '';
  List<TrackedApp> _apps = const [];
  int _dailyGoal = 0;
  List<Schedule> _schedules = const [];
  FocusSettings _focusSettings = const FocusSettings();
  WeeklyActivity? _weeklyActivity;

  List<TrackedApp> get apps => _apps;
  int get dailyGoal => _dailyGoal;
  List<Schedule> get schedules => _schedules;
  FocusSettings get focusSettings => _focusSettings;
  WeeklyActivity? get weeklyActivity => _weeklyActivity;

  Future<void> load(String userId) async {
    _userId = userId;
    final results = await Future.wait([
      _repository.fetchApps(userId),
      _repository.fetchDailyGoal(userId),
      _repository.fetchSchedules(userId),
      _repository.fetchFocusSettings(userId),
      _repository.fetchWeeklyActivity(userId),
    ]);
    _apps = results[0] as List<TrackedApp>;
    _dailyGoal = results[1] as int;
    _schedules = results[2] as List<Schedule>;
    _focusSettings = results[3] as FocusSettings;
    _weeklyActivity = results[4] as WeeklyActivity;
    notifyListeners();
  }

  Future<void> setDailyGoal(int minutes) async {
    _dailyGoal = minutes;
    notifyListeners();
    await _repository.saveDailyGoal(_userId, minutes);
  }

  /// `null` removes the rule, `0` blocks the app.
  Future<void> setAppLimit(String appName, int? limit) async {
    _apps = [
      for (final app in _apps) app.name == appName ? app.withLimit(limit) : app,
    ];
    notifyListeners();
    await _repository.saveAppLimit(_userId, appName, limit);
  }

  Future<void> saveSchedules(List<Schedule> schedules) async {
    _schedules = List.unmodifiable(schedules);
    notifyListeners();
    await _repository.saveSchedules(_userId, _schedules);
  }

  Future<void> toggleSchedule(String scheduleId) {
    return saveSchedules([
      for (final s in _schedules) s.id == scheduleId ? s.copyWith(enabled: !s.enabled) : s,
    ]);
  }

  Future<void> saveFocusSettings(FocusSettings settings) async {
    _focusSettings = settings;
    notifyListeners();
    await _repository.saveFocusSettings(_userId, settings);
  }
}
