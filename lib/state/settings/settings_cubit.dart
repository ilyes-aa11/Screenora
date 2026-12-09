import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/settings_repository.dart';
import '../../l10n/l10n.dart';

part 'settings_state.dart';

/// Theme, language and reminders (device preferences).
///
/// Changes are shown at once, then saved through the repository.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;

  /// Loads preferences that apply before anyone signs in.
  Future<void> loadDevicePreferences() async {
    emit(state.copyWith(
      themeMode: await _repository.fetchThemeMode(),
      language: await _repository.fetchLanguage(),
      remindersEnabled: await _repository.fetchRemindersEnabled(),
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _repository.saveThemeMode(mode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    emit(state.copyWith(language: language));
    await _repository.saveLanguage(language);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    emit(state.copyWith(remindersEnabled: enabled));
    await _repository.saveRemindersEnabled(enabled);
  }
}
