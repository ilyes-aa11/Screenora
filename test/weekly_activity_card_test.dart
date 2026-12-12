import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screenora/app_dependencies.dart';
import 'package:screenora/core/theme/app_colors.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/state/screen_time/screen_time_cubit.dart';
import 'package:screenora/ui/overview/widgets/weekly_activity_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The chart runs Monday to Sunday, while weekday numbers start on Sunday.
  testWidgets('Each bar is labelled with the day it shows', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final deps = (await tester.runAsync(AppDependencies.create))!;
    await tester.runAsync(() => deps.screenTime.load('alex@example.com'));
    await tester.pumpWidget(BlocProvider<ScreenTimeCubit>.value(
      value: deps.screenTime,
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppColors.light]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WeeklyActivityCard(totalMinutes: 60, dailyGoal: 0)),
      ),
    ));

    const days = {
      'Mon': 'Monday',
      'Tue': 'Tuesday',
      'Wed': 'Wednesday',
      'Thu': 'Thursday',
      'Fri': 'Friday',
      'Sat': 'Saturday',
      'Sun': 'Sunday',
    };
    var previous = 0.0;
    for (final MapEntry(key: label, value: name) in days.entries) {
      final bar = find.text(label);
      expect(tester.getCenter(bar).dx, greaterThan(previous));
      previous = tester.getCenter(bar).dx;
      await tester.tap(bar);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('$name, '), findsOneWidget);
    }
    // google_fonts can't load its font here; nothing else may fail.
    final error = tester.takeException();
    expect(error == null || '$error'.contains('GoogleFonts'), isTrue, reason: '$error');
  });
}
