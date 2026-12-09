import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/tracked_app.dart';

/// Thrown when an operation needs Usage Access and the user hasn't granted it.
///
/// Call [AppFetchService.openUsageSettings] to send the user to the right page in Settings.
class UsagePermissionException implements Exception {
  const UsagePermissionException([this.message = 'Usage access not granted']);

  final String message;

  @override
  String toString() => 'UsagePermissionException: $message';
}

/// Reads the device's installed apps and today's per-app screen time
/// through the native `screenora/screen_time` channel (Android only).
///
/// Usage is counted from local midnight. The values returned are in whole
/// minutes, rounded down, to match [TrackedApp.minutesUsed].
class AppFetchService {
  AppFetchService._();

  @visibleForTesting
  static const channel = MethodChannel('screenora/screen_time');

  /// Whether the user has granted Usage Access to Screenora.
  static Future<bool> hasUsagePermission() async =>
      await channel.invokeMethod<bool>('hasUsagePermission') ?? false;

  /// Opens the system Usage Access page so the user can grant permission.
  static Future<void> openUsageSettings() =>
      channel.invokeMethod<void>('openUsageSettings');

  /// Every launchable app on the device, sorted by name, with no usage data.
  ///
  /// This doesn't need Usage Access.
  static Future<List<TrackedApp>> fetchInstalledApps() async {
    final raw = await channel.invokeListMethod<Map>('getInstalledApps') ?? const [];
    return [for (final entry in raw) _appFromNative(entry)];
  }

  /// Every launchable app on the device with today's usage filled in.
  ///
  /// Apps not opened today have `minutesUsed == 0`.
  /// Throws [UsagePermissionException] if Usage Access isn't granted.
  static Future<List<TrackedApp>> fetchInstalledAppsWithUsage() async {
    final raw = await _guard(
      () => channel.invokeListMethod<Map>('getInstalledAppsWithUsage'),
    );
    return [for (final entry in raw ?? const <Map>[]) _appFromNative(entry)];
  }

  /// Today's usage per package ID, in minutes. Only apps used today appear.
  ///
  /// Throws [UsagePermissionException] if Usage Access isn't granted.
  static Future<Map<String, int>> fetchTodayUsageByApp() async {
    final raw = await _guard(
      () => channel.invokeMapMethod<String, num>('getTodayUsageByApp'),
    );
    return {
      for (final entry in (raw ?? const <String, num>{}).entries)
        entry.key: _msToMinutes(entry.value),
    };
  }

  /// Today's usage for one app, in minutes. `0` if it wasn't used.
  ///
  /// Throws [UsagePermissionException] if Usage Access isn't granted.
  static Future<int> fetchTodayUsageForApp(String appId) async {
    final usage = await fetchTodayUsageByApp();
    return usage[appId] ?? 0;
  }

  /// Returns [apps] with today's usage refreshed, keeping each app's limit.
  ///
  /// Throws [UsagePermissionException] if Usage Access isn't granted.
  static Future<List<TrackedApp>> refreshUsage(List<TrackedApp> apps) async {
    final usage = await fetchTodayUsageByApp();
    return [for (final app in apps) app.withUsage(usage[app.appId] ?? 0)];
  }

  /// Total screen time for each of the last [days] days, oldest first and
  /// ending with today, in whole minutes. A day is `null` when Android no
  /// longer keeps usage data that far back.
  ///
  /// Throws [UsagePermissionException] if Usage Access isn't granted.
  static Future<List<int?>> fetchDailyScreenTime(int days) async {
    final raw = await _guard(
      () => channel.invokeListMethod<num?>('getDailyScreenTime', {'days': days}),
    );
    return [for (final ms in raw ?? const <num?>[]) ms == null ? null : _msToMinutes(ms)];
  }

  static final _iconCache = <String, Uint8List?>{};
  static final _iconRequests = <String, Future<Uint8List?>>{};

  /// The app's launcher icon as PNG bytes, or `null` if it has none
  /// (uninstalled, or not on Android).
  ///
  /// Each icon is fetched once and kept in memory. Simultaneous requests for
  /// the same app share one native call.
  static Future<Uint8List?> fetchAppIcon(String appId) {
    if (_iconCache.containsKey(appId)) return Future.value(_iconCache[appId]);
    return _iconRequests[appId] ??= _loadIcon(appId);
  }

  /// The icon if it's already loaded, so widgets can draw it without waiting a frame.
  static Uint8List? cachedAppIcon(String appId) => _iconCache[appId];

  @visibleForTesting
  static void clearIconCache() {
    _iconCache.clear();
    _iconRequests.clear();
  }

  static Future<Uint8List?> _loadIcon(String appId) async {
    try {
      final bytes = await channel.invokeMethod<Uint8List>('getAppIcon', {'appId': appId});
      _iconCache[appId] = bytes;
      return bytes;
    } on MissingPluginException {
      _iconCache[appId] = null;
      return null;
    } on PlatformException {
      return null; // not cached, so a later badge can try again
    } finally {
      _iconRequests.remove(appId);
    }
  }

  static TrackedApp _appFromNative(Map entry) {
    final appId = entry['appId'] as String;
    return TrackedApp(
      appId: appId,
      name: (entry['name'] as String?) ?? appId,
      category: (entry['category'] as String?) ?? 'Other',
      minutesUsed: _msToMinutes(entry['usageMs'] as num?),
    );
  }

  static int _msToMinutes(num? ms) =>
      ms == null ? 0 : Duration(milliseconds: ms.toInt()).inMinutes;

  /// Turns the native NO_PERMISSION error into a [UsagePermissionException].
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      if (e.code == 'NO_PERMISSION') {
        throw UsagePermissionException(e.message ?? 'Usage access not granted');
      }
      rethrow;
    }
  }
}
