import 'package:flutter/services.dart';

import '../models/schedule.dart';

/// Controls the native blocker (Android only): a background service that
/// re-checks usage every few seconds and covers an app with a full-screen
/// block screen once its limit, or the daily screen limit, is used up, or
/// while a schedule is running.
///
/// The rules are saved on the native side, so blocking keeps working while
/// Screenora is closed and after a reboot. Off Android every call is a no-op.
class AppBlockerService {
  AppBlockerService._();

  /// The same channel `AppFetchService` uses; `MainActivity` handles both.
  static const _channel = MethodChannel('screenora/screen_time');

  /// Whether Screenora may draw over other apps ("Display over other apps").
  /// Without it the rules are saved but nothing gets covered.
  static Future<bool> hasOverlayPermission() async {
    try {
      return await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
    } on MissingPluginException {
      return true; // nothing to grant off Android
    }
  }

  /// Opens the system page where the user allows "Display over other apps".
  static Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod<void>('openOverlaySettings');
    } on MissingPluginException {
      // not on Android
    }
  }

  /// Replaces the enforced rules and starts the blocker (or stops it when
  /// there are none).
  ///
  /// [limits] maps package ID to daily minutes, where `0` blocks the app.
  /// [dailyGoal] is the daily screen limit in minutes, `0` for none.
  /// Every app is blocked while one of the [schedules] is running.
  static Future<void> setRules(
    Map<String, int> limits,
    int dailyGoal,
    List<Schedule> schedules,
  ) async {
    try {
      await _channel.invokeMethod<void>('setBlockingRules', {
        'limits': limits,
        'dailyGoal': dailyGoal,
        'schedules': [for (final schedule in schedules) schedule.toJson()],
      });
    } on MissingPluginException {
      // not on Android
    }
  }

  static String? _language;

  /// Sets the language of the native block screen and its notification.
  /// Does nothing if [languageCode] was already sent.
  static Future<void> setLanguage(String languageCode) async {
    if (languageCode == _language) return;
    _language = languageCode;
    try {
      await _channel.invokeMethod<void>('setLanguage', {'language': languageCode});
    } on MissingPluginException {
      // not on Android
    } on PlatformException {
      _language = null; // try again next time
    }
  }

  /// Clears the rules and stops the blocker, e.g. on sign-out.
  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stopBlocking');
    } on MissingPluginException {
      // not on Android
    }
  }
}
