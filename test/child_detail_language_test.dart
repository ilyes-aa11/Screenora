import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/app_dependencies.dart';
import 'package:screenora/core/theme/app_colors.dart';
import 'package:screenora/core/utils/toast.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/state/family/family_cubit.dart';
import 'package:screenora/state/screen_time/screen_time_cubit.dart';
import 'package:screenora/state/session/session_cubit.dart';
import 'package:screenora/ui/app_limits/widgets/app_limits_view.dart';
import 'package:screenora/ui/children/child_detail_screen.dart';
import 'package:screenora/ui/schedules/widgets/schedules_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The child detail screen in the longest (fr) and RTL (ar) languages, for
/// the three pairing states: no code, a code that expires, and a linked phone.
///
/// Uses a plain theme, like `account_password_test.dart`, so google_fonts
/// (runtime fetching off) doesn't fail the test.
void main() {
  Map<String, Object?> child(String id, String name, {String? code, DateTime? expires, bool linked = false}) => {
        'id': id,
        'name': name,
        'parentEmail': 'alex@example.com',
        'pairingCode': code,
        'pairingExpiresAt': expires?.toUtc().toIso8601String(),
        'linked': linked,
        'deviceName': linked ? 'Samsung Galaxy A54 de la famille Martin' : null,
      };

  for (final code in ['ar', 'fr']) {
    for (final id in ['none', 'expiring', 'linked']) {
      testWidgets('Child detail ($id) renders in "$code" without layout errors', (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({
          'session': '{"role":"personal","name":"Alex Morgan","email":"alex@example.com"}',
          'family_owners': '["alex@example.com"]',
          'children': jsonEncode([
            child('none', 'Maximilien-Alexandre'),
            child('expiring', 'Joséphine', code: 'ABCD2345', expires: DateTime.now().add(const Duration(minutes: 15))),
            child('linked', 'Léonard', linked: true),
          ]),
        });
        final deps = (await tester.runAsync(AppDependencies.create))!;
        await tester.runAsync(() => deps.family.loadForParent('alex@example.com'));
        await tester.runAsync(() => deps.screenTime.load('alex@example.com'));

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<SessionCubit>.value(value: deps.session),
              BlocProvider<ScreenTimeCubit>.value(value: deps.screenTime),
              BlocProvider<FamilyCubit>.value(value: deps.family),
            ],
            child: MaterialApp(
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
              home: ChildDetailScreen(childId: id),
            ),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 300));

        final l = lookupAppLocalizations(Locale(code));
        // A linked child opens on the limits, one without a phone on pairing.
        if (id == 'linked') {
          expect(find.byType(AppLimitsView), findsOneWidget);
          await tester.tap(find.text(l.childTabDevice));
          await tester.pumpAndSettle();
        }
        switch (id) {
          case 'none':
            expect(find.text(l.pairingCreateCode), findsOneWidget);
          case 'expiring':
            expect(find.text('ABCD2345'), findsOneWidget);
          case 'linked':
            expect(find.text(l.pairingCreateCode), findsNothing);
            expect(find.textContaining('Samsung'), findsOneWidget);
        }

        // Scroll through each tab so every card gets laid out.
        for (final tab in [l.childTabDevice, l.tabAppLimits, l.tabSchedules]) {
          await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text(tab)));
          await tester.pumpAndSettle();
          // One tap, with no scrolling, is enough to reach the schedules.
          if (tab == l.tabSchedules) {
            expect(find.byType(SchedulesSection).hitTestable(), findsOneWidget);
          }
          for (var i = 0; i < 3; i++) {
            await tester.dragFrom(const Offset(196, 420), const Offset(0, -600));
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
