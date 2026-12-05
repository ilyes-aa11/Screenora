part of 'settings_cubit.dart';

/// Theme, language, reminders and family mode.
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.language = AppLanguage.system,
    this.remindersEnabled = true,
    this.familyEnabled = false,
  });

  final ThemeMode themeMode;

  /// The language picked in Settings ([AppLanguage.system] follows the phone).
  final AppLanguage language;
  final bool remindersEnabled;

  /// Whether the signed-in parent has the Children tab turned on.
  final bool familyEnabled;

  SettingsState copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    bool? remindersEnabled,
    bool? familyEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      familyEnabled: familyEnabled ?? this.familyEnabled,
    );
  }

  @override
  List<Object?> get props => [themeMode, language, remindersEnabled, familyEnabled];
}
