import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// The language picked in Settings.
///
/// [system] follows the phone's language when it is one Screenora supports
/// (English, Arabic or French) and falls back to English otherwise.
enum AppLanguage {
  system(null),
  english('en'),
  arabic('ar'),
  french('fr');

  const AppLanguage(this.code);

  /// Language code, or `null` for [system].
  final String? code;

  /// The locale to force, or `null` to follow the phone.
  Locale? get locale => code == null ? null : Locale(code!);

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (language) => language.code == code && language != system,
      orElse: () => AppLanguage.system,
    );
  }
}

/// Picks the app locale from the phone's language.
///
/// Only the phone's primary language is considered: if it isn't one of the
/// supported languages, English is used.
Locale resolveAppLocale(List<Locale>? deviceLocales, Iterable<Locale> supported) {
  final primary = deviceLocales?.firstOrNull;
  if (primary != null) {
    for (final locale in supported) {
      if (locale.languageCode == primary.languageCode) return locale;
    }
  }
  return L10n.fallbackLocale;
}

/// Access to the current translations.
abstract final class L10n {
  static const fallbackLocale = Locale('en');

  static AppLocalizations _current = lookupAppLocalizations(fallbackLocale);

  /// The translations for the language on screen.
  ///
  /// For code without a `BuildContext` (formatters, models, controllers).
  /// Widgets should prefer `context.l10n`, which also rebuilds them when the
  /// language changes.
  static AppLocalizations get current => _current;

  /// Called by the app whenever the active locale changes.
  static void update(AppLocalizations localizations) => _current = localizations;
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension AppLocalizationsX on AppLocalizations {
  /// Display name for an app category. Categories are stored in English
  /// (from Android or the sample data); unknown ones are shown unchanged.
  String category(String name) {
    return switch (name) {
      'Games' => categoryGames,
      'Music' => categoryMusic,
      'Video' => categoryVideo,
      'Photography' => categoryPhotography,
      'Social' => categorySocial,
      'News' => categoryNews,
      'Maps' => categoryMaps,
      'Productivity' => categoryProductivity,
      'Entertainment' => categoryEntertainment,
      'Education' => categoryEducation,
      'Travel' => categoryTravel,
      'Messaging' => categoryMessaging,
      'Lifestyle' => categoryLifestyle,
      'Utilities' => categoryUtilities,
      'Other' => categoryOther,
      _ => name,
    };
  }

  /// The name of [language] in that language, e.g. `Français`.
  String languageName(AppLanguage language) {
    return switch (language) {
      AppLanguage.english => languageEnglish,
      AppLanguage.arabic => languageArabic,
      AppLanguage.french => languageFrench,
      AppLanguage.system => languageSystem,
    };
  }
}
