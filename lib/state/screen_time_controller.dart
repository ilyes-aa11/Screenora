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

  bool _usageAccessGranted = true;
  bool _overlayAccessGranted = true;
  bool _refreshing = false;

  /// The rules last sent to the device, so unchanged rules aren't resent.
  String? _syncedRules;

  List<TrackedApp> get apps => _apps;

  /// False when Android hasn't given Screenora usage access, so minutes show as 0.
  bool get usageAccessGranted => _usageAccessGranted;

  /// False when Screenora may not draw over other apps, so limits can't block anything.
  bool get overlayAccessGranted => _overlayAccessGranted;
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
      _repository.hasUsageAccess(),
      _repository.hasOverlayAccess(),
    ]);
    _apps = results[0] as List<TrackedApp>;
    _dailyGoal = results[1] as int;
    _schedules = results[2] as List<Schedule>;
    _focusSettings = results[3] as FocusSettings;
    _weeklyActivity = results[4] as WeeklyActivity;
    _usageAccessGranted = results[5] as bool;
    _overlayAccessGranted = results[6] as bool;
    _syncedRules = null; // a new user: always send their rules
    notifyListeners();
  }

  /// Re-reads installed apps and today's usage, e.g. when the app is resumed.
  /// Keeps the current data if the read fails.
  Future<void> refreshUsage() async {
    if (_userId.isEmpty || _refreshing) return;
    _refreshing = true;
    try {
      final results = await Future.wait([
        _repository.fetchApps(_userId),
        _repository.hasUsageAccess(),
        _repository.hasOverlayAccess(),
      ]);
      _apps = results[0] as List<TrackedApp>;
      _usageAccessGranted = results[1] as bool;
      _overlayAccessGranted = results[2] as bool;
      notifyListeners();
    } catch (error) {
      debugPrint('Usage refresh failed: $error');
    } finally {
      _refreshing = false;
    }
  }

  Future<void> openUsageAccessSettings() => _repository.openUsageAccessSettings();

  Future<void> openOverlaySettings() => _repository.openOverlaySettings();

  /// Sends the rules that apply right now to the device's blocker.
  ///
  /// [apps] should be the effective list (a child's parent-set limits, or
  /// focus-blocked apps shown as blocked), and [dailyGoal] the daily screen
  /// limit. Does nothing if the rules haven't changed since the last call.
  Future<void> syncBlocking(List<TrackedApp> apps, int dailyGoal) async {
    final limits = {
      for (final app in apps)
        if (app.limit != null) app.appId: app.limit!,
    };
    final key =
        '$dailyGoal|${(limits.entries.map((e) => '${e.key}=${e.value}').toList()..sort()).join(',')}';
    if (key == _syncedRules) return;
    _syncedRules = key;
    try {
      await _repository.applyBlockingRules(limits, dailyGoal);
    } catch (error) {
      _syncedRules = null; // try again next time
      debugPrint('Blocking rules sync failed: $error');
    }
  }

  /// Stops blocking on this device (sign-out).
  Future<void> stopBlocking() async {
    _syncedRules = null;
    await _repository.stopBlocking();
  }

  Future<void> setDailyGoal(int minutes) async {
    _dailyGoal = minutes;
    notifyListeners();
    await _repository.saveDailyGoal(_userId, minutes);
  }

  /// `null` removes the rule, `0` blocks the app.
  Future<void> setAppLimit(TrackedApp target, int? limit) async {
    _apps = [
      for (final app in _apps) app.appId == target.appId ? app.withLimit(limit) : app,
    ];
    notifyListeners();
    await _repository.saveAppLimit(_userId, target.appId, limit);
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
