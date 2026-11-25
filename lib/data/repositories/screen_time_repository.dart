import '../models/focus_settings.dart';
import '../models/schedule.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';

/// Screen-time data and rules for a personal account.
abstract interface class ScreenTimeRepository {
  /// Today's usage for each tracked app, with the user's limits applied.
  Future<List<TrackedApp>> fetchApps(String userId);

  /// Sets the daily limit for one app. `null` removes it, `0` blocks the app.
  Future<void> saveAppLimit(String userId, String appName, int? limit);

  /// Daily screen-time goal in minutes. `0` means unlimited.
  Future<int> fetchDailyGoal(String userId);

  Future<void> saveDailyGoal(String userId, int minutes);

  Future<List<Schedule>> fetchSchedules(String userId);

  Future<void> saveSchedules(String userId, List<Schedule> schedules);

  Future<FocusSettings> fetchFocusSettings(String userId);

  Future<void> saveFocusSettings(String userId, FocusSettings settings);

  Future<WeeklyActivity> fetchWeeklyActivity(String userId);

  /// Removes all stored data for [userId].
  Future<void> clear(String userId);
}
