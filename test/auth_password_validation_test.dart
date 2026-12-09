import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/app_dependencies.dart';
import 'package:screenora/core/theme/app_colors.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/state/session/session_cubit.dart';
import 'package:screenora/ui/auth/auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppLocalizations> _openAuthScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final deps = (await tester.runAsync(AppDependencies.create))!;
  await tester.pumpWidget(
    BlocProvider<SessionCubit>.value(
      value: deps.session,
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppColors.light]),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AuthScreen(),
      ),
    ),
  );
  await tester.pump();
  return lookupAppLocalizations(const Locale('en'));
}

/// The screen opens in sign-up mode; the link at the bottom switches modes.
Future<void> _switchMode(WidgetTester tester, String label) async {
  final link = find.widgetWithText(TextButton, label);
  await tester.scrollUntilVisible(link, 200, scrollable: find.byType(Scrollable).first);
  await tester.tap(link);
  await tester.pump();
}

Future<void> _validateWithPassword(
  WidgetTester tester,
  AppLocalizations l,
  String password,
) async {
  final field = find.widgetWithText(TextFormField, l.authPasswordHint);
  await tester.scrollUntilVisible(field, -200, scrollable: find.byType(Scrollable).first);
  await tester.enterText(field, password);
  tester.state<FormState>(find.byType(Form)).validate();
  await tester.pump();
}

void main() {
  testWidgets('Sign-in does not reveal the password policy', (tester) async {
    final l = await _openAuthScreen(tester);
    await _switchMode(tester, l.authSignIn);

    await _validateWithPassword(tester, l, 'abc');
    expect(find.text(l.authPasswordShort), findsNothing);
    expect(find.text(l.authPasswordWeak), findsNothing);

    await _validateWithPassword(tester, l, '');
    expect(find.text(l.authPasswordEmpty), findsOneWidget);
  });

  testWidgets('Sign-up still enforces the password policy', (tester) async {
    final l = await _openAuthScreen(tester);

    await _validateWithPassword(tester, l, 'abc');
    expect(find.text(l.authPasswordShort), findsOneWidget);
  });
}
