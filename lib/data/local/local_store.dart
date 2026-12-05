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
  static const familyOwners = 'family_owners';
  static const children = 'children';

  static String apps(String user) => 'apps:$user';
  static String goal(String user) => 'goal:$user';
  static String schedules(String user) => 'schedules:$user';
  static String focus(String user) => 'focus:$user';
  static String dismissedNotifications(String user) => 'dismissed:$user';
  static String readNotifications(String user) => 'read:$user';
}
