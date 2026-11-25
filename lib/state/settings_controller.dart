import 'package:flutter/material.dart';

import '../data/models/session.dart';
import '../data/repositories/settings_repository.dart';

/// Theme, reminders and family mode.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;

  ThemeMode _themeMode = ThemeMode.light;
  bool _remindersEnabled = true;
  bool _familyEnabled = false;

  ThemeMode get themeMode => _themeMode;
  bool get remindersEnabled => _remindersEnabled;

  /// Whether the signed-in parent has the Children tab turned on.
  bool get familyEnabled => _familyEnabled;

  /// Loads preferences that apply before anyone signs in.
  Future<void> loadDevicePreferences() async {
    _themeMode = await _repository.fetchThemeMode();
    _remindersEnabled = await _repository.fetchRemindersEnabled();
    notifyListeners();
  }

  /// Loads preferences tied to the signed-in account.
  Future<void> loadForSession(Session session) async {
    _familyEnabled = session is PersonalSession
        ? await _repository.fetchFamilyEnabled(session.email)
        : false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    _remindersEnabled = enabled;
    notifyListeners();
    await _repository.saveRemindersEnabled(enabled);
  }

  Future<void> setFamilyEnabled(String email, bool enabled) async {
    _familyEnabled = enabled;
    notifyListeners();
    await _repository.saveFamilyEnabled(email, enabled);
  }
}
