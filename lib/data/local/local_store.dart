import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A thin JSON wrapper around [SharedPreferences].
///
/// Only the `Local*Repository` classes use this. When you connect a backend,
/// your API repositories replace them and this class can stay for caching.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> create() async {
    return LocalStore(await SharedPreferences.getInstance());
  }

  /// Reads and decodes a JSON value. Returns `null` if missing or unreadable.
  T? read<T>(String key, T Function(Object? json) decode) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return decode(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object? value) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}

/// Every storage key in one place.
abstract final class StorageKeys {
  static const session = 'session';
  static const themeMode = 'theme_mode';
  static const language = 'language';
  static const reminders = 'schedule_reminders';
  /// Emails with family mode on (offline mode; a backend keeps it on the account).
  static const familyOwners = 'family_owners';

  /// Offline mode: the name given at sign-up, by email.
  static const accountNames = 'account_names';
  static const children = 'children';

  /// Backend mode: the child device's last fetched profile, used while offline.
  static const pairedChild = 'paired_child';

  /// Backend mode: device-alert switches per child id (not on the server yet).
  static const childAlerts = 'child_alerts';

  static String apps(String user) => 'apps:$user';
  /// Backend mode: whether this user's personal rules match the server
  /// (`"clean"`), have changes waiting to be sent (`"dirty"`), or were never
  /// synced on this phone (missing).
  static String rulesSync(String user) => 'rules_sync:$user';
  static String goal(String user) => 'goal:$user';
  static String schedules(String user) => 'schedules:$user';
  static String dismissedNotifications(String user) => 'dismissed:$user';
  static String readNotifications(String user) => 'read:$user';
}
