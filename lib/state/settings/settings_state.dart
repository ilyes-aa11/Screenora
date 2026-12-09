part of 'settings_cubit.dart';

/// Theme, language and reminders (device preferences).
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.language = AppLanguage.system,
    this.remindersEnabled = true,
  });

  final ThemeMode themeMode;

  /// The language picked in Settings ([AppLanguage.system] follows the phone).
  final AppLanguage language;
  final bool remindersEnabled;

  SettingsState copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    bool? remindersEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  @override
  List<Object?> get props => [themeMode, language, remindersEnabled];
}
