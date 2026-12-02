import 'package:flutter/services.dart';

import '../models/focus_settings.dart';
import '../models/schedule.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';
import '../repositories/screen_time_repository.dart';
import '../services/app_blocker_service.dart';
import '../services/app_fetch_service.dart';
import 'demo_data.dart';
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
  Future<void> applyBlockingRules(Map<String, int> limits, int dailyGoal) =>
      AppBlockerService.setRules(limits, dailyGoal);

  @override
  Future<void> stopBlocking() => AppBlockerService.stop();

  /// Installed apps with usage. Falls back to 0 minutes without usage access,
  /// and to sample data where the native side doesn't exist.
  Future<List<TrackedApp>> _fetchDeviceApps() async {
    try {
      return await AppFetchService.fetchInstalledAppsWithUsage();
    } on UsagePermissionException {
      return AppFetchService.fetchInstalledApps();
    } on MissingPluginException {
      return DemoData.apps;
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
}
