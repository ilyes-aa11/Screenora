import 'package:flutter/services.dart';

import '../models/schedule.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';
import '../repositories/screen_time_repository.dart';
import '../services/app_blocker_service.dart';
import '../services/app_fetch_service.dart';
import 'local_store.dart';

/// Reads installed apps and today's usage from the device, and stores the
/// user's rules locally.
///
/// Only the limits are saved (as `{appId: minutes}`). The app list and the
/// minutes used always come fresh from the device.
class LocalScreenTimeRepository implements ScreenTimeRepository {
  LocalScreenTimeRepository(this._store);

  final LocalStore _store;

  @override
  Future<List<TrackedApp>> fetchApps(String userId) async {
    final deviceApps = await _fetchDeviceApps();
    final limits = await _readLimits(userId, deviceApps);
    return [for (final app in deviceApps) app.withLimit(limits[app.appId])]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<void> saveAppLimit(String userId, String appId, int? limit) async {
    final limits = await _readLimits(userId, const []);
    if (limit == null) {
      limits.remove(appId);
    } else {
      limits[appId] = limit;
    }
    await _store.write(StorageKeys.apps(userId), limits);
  }

  @override
  Future<bool> hasUsageAccess() async {
    try {
      return await AppFetchService.hasUsagePermission();
    } on MissingPluginException {
      // Not on Android (tests, desktop): there's nothing to grant.
      return true;
    }
  }

  @override
  Future<void> openUsageAccessSettings() => AppFetchService.openUsageSettings();

  @override
  Future<bool> hasOverlayAccess() => AppBlockerService.hasOverlayPermission();

  @override
  Future<void> openOverlaySettings() => AppBlockerService.openOverlaySettings();

  @override
  Future<void> applyBlockingRules(
    Map<String, int> limits,
    int dailyGoal,
    List<Schedule> schedules,
  ) =>
      AppBlockerService.setRules(limits, dailyGoal, schedules);

  @override
  Future<void> stopBlocking() => AppBlockerService.stop();

  /// Saved limits by app ID (`0` = blocked).
  Future<Map<String, int>> readLimits(String userId) => _readLimits(userId, const []);

  /// Replaces all saved limits, e.g. with the ones from the server.
  Future<void> writeLimits(String userId, Map<String, int> limits) =>
      _store.write(StorageKeys.apps(userId), limits);

  /// Installed apps with usage. Falls back to 0 minutes without usage access,
  /// and to no apps where the native side doesn't exist (tests, desktop).
  Future<List<TrackedApp>> _fetchDeviceApps() async {
    try {
      return await AppFetchService.fetchInstalledAppsWithUsage();
    } on UsagePermissionException {
      return AppFetchService.fetchInstalledApps();
    } on MissingPluginException {
      return const [];
    }
  }

  /// Saved limits by app ID.
  ///
  /// Older versions saved the whole app list (with usage, and sometimes no
  /// `appId`). That format is converted once, matching by name against
  /// [deviceApps] when the ID is missing, and written back.
  Future<Map<String, int>> _readLimits(String userId, List<TrackedApp> deviceApps) async {
    final key = StorageKeys.apps(userId);
    final raw = _store.read<Object?>(key, (json) => json);

    if (raw is Map) {
      return {
        for (final entry in raw.entries)
          if (entry.value is num) entry.key as String: (entry.value as num).toInt(),
      };
    }
    if (raw is! List) return {};

    final limits = <String, int>{};
    for (final entry in raw.whereType<Map>()) {
      final limit = entry['limit'];
      if (limit is! num) continue;
      final name = entry['name'];
      final appId = entry['appId'] as String? ??
          deviceApps.where((app) => app.name == name).firstOrNull?.appId;
      if (appId != null) limits[appId] = limit.toInt();
    }
    await _store.write(key, limits);
    return limits;
  }

  @override
  Future<int> fetchDailyGoal(String userId) async {
    return _store.read<int>(StorageKeys.goal(userId), (json) => (json! as num).toInt()) ?? 0;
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
        [];
  }

  @override
  Future<void> saveSchedules(String userId, List<Schedule> schedules) {
    return _store.write(
      StorageKeys.schedules(userId),
      schedules.map((s) => s.toJson()).toList(),
    );
  }

  @override
  Future<WeeklyActivity> fetchWeeklyActivity(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayIndex = today.weekday - 1;
    // Monday of last week through today.
    final days = 7 + todayIndex + 1;

    var history = <int?>[];
    try {
      history = await AppFetchService.fetchDailyScreenTime(days);
    } on UsagePermissionException {
      // No usage access: no history to show.
    } on MissingPluginException {
      // Not on Android (tests, desktop).
    }
    if (history.length != days) history = List<int?>.filled(days, null);

    return WeeklyActivity(
      weekStart: today.subtract(Duration(days: todayIndex)),
      previousWeek: history.sublist(0, 7),
      currentWeek: [
        ...history.sublist(7),
        for (var i = todayIndex + 1; i < 7; i++) null, // later this week
      ],
    );
  }

  @override
  Future<void> clear(String userId) async {
    await _store.remove(StorageKeys.apps(userId));
    await _store.remove(StorageKeys.goal(userId));
    await _store.remove(StorageKeys.schedules(userId));
  }
}
