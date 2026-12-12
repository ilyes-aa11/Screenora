import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/core/theme/app_colors.dart';
import 'package:screenora/core/utils/toast.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/ui/schedules/widgets/schedules_section.dart';
import 'package:screenora/ui/widgets/app_button.dart';
import 'package:screenora/ui/widgets/weekday_selector.dart';

/// The schedule list and form. Uses a plain theme, like
/// `child_detail_language_test.dart`.
void main() {
  const night = Schedule(
    id: 'n',
    name: 'Night',
    startMinutes: 22 * 60,
    endMinutes: 7 * 60,
    weekdays: [0],
  );

  Future<List<List<Schedule>>> pumpSection(WidgetTester tester, String code) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final saved = <List<Schedule>>[];
    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: Toast.messengerKey,
      theme: ThemeData(extensions: const [AppColors.light]),
      locale: Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        L10n.update(context.l10n);
        return child!;
      },
      home: Scaffold(
        body: SchedulesSection(title: 'Yours', schedules: const [night], onChanged: saved.add),
      ),
    ));
    return saved;
  }

  for (final code in ['en', 'ar', 'fr']) {
    testWidgets('A new schedule needs its own name ("$code")', (tester) async {
      final saved = await pumpSection(tester, code);
      final l = lookupAppLocalizations(Locale(code));

      await tester.tap(find.widgetWithText(AppButton, l.commonNew));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' night ');
      await tester.tap(find.text(l.scheduleSave));
      await tester.pump();
      expect(find.text(l.scheduleNameTaken), findsOneWidget);
      expect(saved, isEmpty);

      await tester.enterText(find.byType(TextField), 'Homework');
      await tester.tap(find.text(l.scheduleSave));
      await tester.pumpAndSettle();
      expect(saved.single.map((s) => s.name), ['Night', 'Homework']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Days run from Sunday to Saturday', (tester) async {
    final saved = await pumpSection(tester, 'en');
    final days = find.descendant(of: find.byType(WeekdaySelector), matching: find.byType(InkResponse));
    expect(
      tester
          .widgetList<Text>(find.descendant(of: find.byType(WeekdaySelector), matching: find.byType(Text)))
          .map((text) => text.data),
      ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'],
    );
    await tester.tap(days.last);
    expect(saved.single.single.daysLabel, 'Sat – Sun');
  });

  testWidgets('Editing keeps the name; the last day cannot be removed', (tester) async {
    final saved = await pumpSection(tester, 'en');
    final l = lookupAppLocalizations(const Locale('en'));

    await tester.tap(find.descendant(
      of: find.byType(WeekdaySelector),
      matching: find.byType(InkResponse),
    ).first);
    await tester.pump();
    expect(saved, isEmpty);
    expect(find.text(l.scheduleNeedsDay), findsOneWidget);

    await tester.tap(find.text(l.commonEdit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.scheduleSave));
    await tester.pumpAndSettle();
    expect(saved.single.single.name, 'Night');
  });
}
