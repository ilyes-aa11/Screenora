import 'package:flutter/material.dart' show ThemeMode;

import '../../l10n/l10n.dart';

/// App preferences.
///
/// Theme, language and reminders are device preferences, so they usually stay local
/// even with a backend. Family mode belongs to the account.
abstract interface class SettingsRepository {
  Future<ThemeMode> fetchThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<AppLanguage> fetchLanguage();

  Future<void> saveLanguage(AppLanguage language);

  Future<bool> fetchRemindersEnabled();

  Future<void> saveRemindersEnabled(bool enabled);

  /// Whether the parent has turned on the Children tab.
  Future<bool> fetchFamilyEnabled(String email);

  Future<void> saveFamilyEnabled(String email, bool enabled);
}
