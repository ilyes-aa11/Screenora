import '../models/schedule.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';

/// Screen-time data and rules for a personal account.
abstract interface class ScreenTimeRepository {
  /// Today's usage for each installed app, with the user's limits applied.
  ///
  /// Without usage access the apps are still returned, with 0 minutes used.
  Future<List<TrackedApp>> fetchApps(String userId);

  /// Sets the daily limit for the app with [appId]. `null` removes it, `0` blocks the app.
  Future<void> saveAppLimit(String userId, String appId, int? limit);

  /// Whether the device lets Screenora read per-app usage.
  Future<bool> hasUsageAccess();

  /// Opens the system page where the user grants usage access.
  Future<void> openUsageAccessSettings();

  /// Whether Screenora may draw its block screen over other apps.
  Future<bool> hasOverlayAccess();

  /// Opens the system page where the user allows drawing over other apps.
  Future<void> openOverlaySettings();

  /// Replaces the rules the device enforces: [limits] by app ID (`0` blocks
  /// the app), the daily screen limit [dailyGoal] (`0` for none) and the
  /// [schedules] during which every app is blocked.
  Future<void> applyBlockingRules(
    Map<String, int> limits,
    int dailyGoal,
    List<Schedule> schedules,
  );

  /// Stops enforcing any rules on this device.
  Future<void> stopBlocking();

  /// Daily screen-time goal in minutes. `0` means unlimited.
  Future<int> fetchDailyGoal(String userId);

  Future<void> saveDailyGoal(String userId, int minutes);

  Future<List<Schedule>> fetchSchedules(String userId);

  Future<void> saveSchedules(String userId, List<Schedule> schedules);

  /// This device's daily screen time for this week and last week. Days with
  /// no data (no usage access, history Android no longer keeps, later this
  /// week) are `null`.
  Future<WeeklyActivity> fetchWeeklyActivity(String userId);

  /// Removes all stored data for [userId].
  Future<void> clear(String userId);
}
