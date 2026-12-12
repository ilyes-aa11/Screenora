import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/core/utils/formatters.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/l10n/l10n.dart';

void main() {
  const supported = AppLocalizations.supportedLocales;

  group('resolveAppLocale', () {
    test('uses the phone language when it is supported', () {
      expect(resolveAppLocale(const [Locale('ar', 'DZ')], supported), const Locale('ar'));
      expect(resolveAppLocale(const [Locale('fr', 'FR')], supported), const Locale('fr'));
      expect(resolveAppLocale(const [Locale('en', 'US')], supported), const Locale('en'));
    });

    test('falls back to English for any other phone language', () {
      expect(resolveAppLocale(const [Locale('de'), Locale('fr')], supported), const Locale('en'));
      expect(resolveAppLocale(const [Locale('es', 'ES')], supported), const Locale('en'));
      expect(resolveAppLocale(const [], supported), const Locale('en'));
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });

  test('AppLanguage round-trips its stored code', () {
    for (final language in AppLanguage.values) {
      expect(AppLanguage.fromCode(language.code), language);
    }
    expect(AppLanguage.fromCode('de'), AppLanguage.system);
    expect(AppLanguage.system.locale, isNull);
    expect(AppLanguage.arabic.locale, const Locale('ar'));
  });

  group('formatting follows the active language', () {
    tearDown(() => L10n.update(lookupAppLocalizations(const Locale('en'))));

    const schedule = Schedule(
      id: 's',
      name: 'Evening',
      startMinutes: 22 * 60,
      endMinutes: 7 * 60,
      weekdays: [1, 3],
    );

    test('French', () {
      L10n.update(lookupAppLocalizations(const Locale('fr')));
      expect(Formatters.duration(90), '1 h 30');
      expect(Formatters.clockTime(22 * 60), '22:00');
      expect(schedule.daysLabel, 'Lun, Mer');
      expect(Formatters.longDate(DateTime(2026, 10, 23)), 'Vendredi 23 oct.');
    });

    test('Arabic', () {
      L10n.update(lookupAppLocalizations(const Locale('ar')));
      expect(Formatters.duration(45), '45 د');
      expect(Formatters.clockTime(22 * 60), '10:00 م');
      expect(schedule.daysLabel, 'اثنين، أربعاء');
    });
  });
}
