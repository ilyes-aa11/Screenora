import 'package:flutter/material.dart' show ThemeMode;

import '../../l10n/l10n.dart';

/// App preferences.
///
/// Theme, language and reminders are device preferences, so they usually stay local
/// even with a backend. Family mode belongs to the account
/// (`PersonalSession.parentalModeEnabled`, set through `AuthRepository`).
abstract interface class SettingsRepository {
  Future<ThemeMode> fetchThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<AppLanguage> fetchLanguage();

  Future<void> saveLanguage(AppLanguage language);

  Future<bool> fetchRemindersEnabled();

  Future<void> saveRemindersEnabled(bool enabled);
}
