import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/schedule.dart';
import '../../data/models/tracked_app.dart';
import '../../data/models/weekly_activity.dart';
import '../../data/repositories/screen_time_repository.dart';

part 'screen_time_state.dart';

/// Usage numbers and the personal rules (limits, goal, schedules).
///
/// Changes are shown at once, then saved through the repository.
class ScreenTimeCubit extends Cubit<ScreenTimeState> {
  ScreenTimeCubit(this._repository) : super(const ScreenTimeState());

  final ScreenTimeRepository _repository;

  /// Whose data is loaded (email or pairing code).
  String _userId = '';
  bool _refreshing = false;

  /// The rules last sent to the device, so unchanged rules aren't resent.
  String? _syncedRules;

  /// The day [ScreenTimeState.weeklyActivity] was read, so it's re-read after midnight.
  DateTime? _weeklyReadOn;

  Future<void> load(String userId) async {
    _userId = userId;
    final results = await Future.wait([
      _repository.fetchApps(userId),
      _repository.fetchDailyGoal(userId),
      _repository.fetchSchedules(userId),
      _repository.fetchWeeklyActivity(userId),
      _repository.hasUsageAccess(),
      _repository.hasOverlayAccess(),
    ]);
    _syncedRules = null; // a new user: always send their rules
    _weeklyReadOn = _today();
    emit(ScreenTimeState(
      apps: results[0] as List<TrackedApp>,
      dailyGoal: results[1] as int,
      schedules: results[2] as List<Schedule>,
      weeklyActivity: results[3] as WeeklyActivity,
      usageAccessGranted: results[4] as bool,
      overlayAccessGranted: results[5] as bool,
    ));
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
      if (isClosed) return;
      final usageAccess = results[1] as bool;
      // A new day, or access just granted: the history has changed too.
      final readWeekly = _weeklyReadOn != _today() || (usageAccess && !state.usageAccessGranted);
      final weekly = readWeekly ? await _repository.fetchWeeklyActivity(_userId) : null;
      if (isClosed) return;
      if (weekly != null) _weeklyReadOn = _today();
      emit(state.copyWith(
        apps: results[0] as List<TrackedApp>,
        weeklyActivity: weekly,
        usageAccessGranted: usageAccess,
        overlayAccessGranted: results[2] as bool,
      ));
    } catch (error) {
      debugPrint('Usage refresh failed: $error');
    } finally {
      _refreshing = false;
    }
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> openUsageAccessSettings() => _repository.openUsageAccessSettings();

  Future<void> openOverlaySettings() => _repository.openOverlaySettings();

  /// Sends the rules that apply right now to the device's blocker.
  ///
  /// [apps] should be the effective list (for a child, the parent-set limits),
  /// [dailyGoal] the daily screen limit and [schedules] the effective
  /// schedules (paused ones aren't sent). Does nothing if the rules haven't
  /// changed since the last call.
  Future<void> syncBlocking(
    List<TrackedApp> apps,
    int dailyGoal,
    List<Schedule> schedules,
  ) async {
    final limits = {
      for (final app in apps)
        if (app.limit != null) app.appId: app.limit!,
    };
    final active = [
      for (final schedule in schedules)
        if (schedule.isActive) schedule,
    ];
    final key = jsonEncode([
      dailyGoal,
      limits.entries.map((e) => '${e.key}=${e.value}').toList()..sort(),
      [for (final schedule in active) schedule.toJson()],
    ]);
    if (key == _syncedRules) return;
    _syncedRules = key;
    try {
      await _repository.applyBlockingRules(limits, dailyGoal, active);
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
    emit(state.copyWith(dailyGoal: minutes));
    await _repository.saveDailyGoal(_userId, minutes);
  }

  /// `null` removes the rule, `0` blocks the app.
  Future<void> setAppLimit(TrackedApp target, int? limit) async {
    emit(state.copyWith(apps: [
      for (final app in state.apps) app.appId == target.appId ? app.withLimit(limit) : app,
    ]));
    await _repository.saveAppLimit(_userId, target.appId, limit);
  }

  Future<void> saveSchedules(List<Schedule> schedules) async {
    final next = List<Schedule>.unmodifiable(schedules);
    emit(state.copyWith(schedules: next));
    await _repository.saveSchedules(_userId, next);
  }

  Future<void> toggleSchedule(String scheduleId) {
    return saveSchedules([
      for (final s in state.schedules) s.id == scheduleId ? s.copyWith(enabled: !s.enabled) : s,
    ]);
  }
}
