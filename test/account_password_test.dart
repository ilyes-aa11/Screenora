import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/app_dependencies.dart';
import 'package:screenora/core/theme/app_colors.dart';
import 'package:screenora/core/utils/toast.dart';
import 'package:screenora/data/local/local_auth_repository.dart';
import 'package:screenora/data/local/local_family_repository.dart';
import 'package:screenora/data/local/local_notification_repository.dart';
import 'package:screenora/data/local/local_screen_time_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/repositories/auth_repository.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/state/family/family_cubit.dart';
import 'package:screenora/state/navigation/navigation_cubit.dart';
import 'package:screenora/state/notifications/notifications_cubit.dart';
import 'package:screenora/state/screen_time/screen_time_cubit.dart';
import 'package:screenora/state/session/session_cubit.dart';
import 'package:screenora/state/settings/settings_cubit.dart';
import 'package:screenora/ui/account/account_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Signs in a demo adult and opens the account screen.
///
/// [auth] replaces the demo auth repository in the session cubit (e.g. to
/// simulate a backend that rejects the password).
///
/// Uses a plain theme instead of `AppTheme`: with runtime fetching off,
/// google_fonts throws an uncaught error for every font weight it hasn't
/// loaded yet, which would fail these tests for reasons unrelated to the form.
Future<(AppLocalizations, SessionCubit)> openAccountScreen(
  WidgetTester tester,
  String code, {
  AuthRepository Function(LocalStore store, LocalFamilyRepository family)? auth,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'session': '{"role":"personal","name":"Alex Morgan","email":"alex@example.com"}',
  });
  final deps = (await tester.runAsync(AppDependencies.create))!;
  var session = deps.session;
  if (auth != null) {
    final store = (await tester.runAsync(LocalStore.create))!;
    final family = LocalFamilyRepository(store);
    session = SessionCubit(
      auth: auth(store, family),
      family: family,
      screenTime: LocalScreenTimeRepository(store),
      notifications: LocalNotificationRepository(store),
    );
    await tester.runAsync(session.restore);
  }

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>.value(value: session),
        BlocProvider<SettingsCubit>.value(value: deps.settings),
        BlocProvider<ScreenTimeCubit>.value(value: deps.screenTime),
        BlocProvider<FamilyCubit>.value(value: deps.family),
        BlocProvider<NotificationsCubit>.value(value: deps.notifications),
        BlocProvider<NavigationCubit>.value(value: deps.navigation),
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
        home: const AccountScreen(),
      ),
    ),
  );
  await tester.pump();
  return (lookupAppLocalizations(Locale(code)), session);
}

/// Opens the account screen with the change-password form expanded.
Future<AppLocalizations> openPasswordForm(WidgetTester tester, String code) async {
  final (l, _) = await openAccountScreen(tester, code);
  await tester.tap(find.text(l.accountChangePassword));
  await tester.pump();
  return l;
}

Finder inDialog(Finder finder) => find.descendant(of: find.byType(AlertDialog), matching: finder);

/// Taps "Delete account", accepts the warning and lands on the password dialog.
Future<void> openDeletePasswordDialog(WidgetTester tester, AppLocalizations l) async {
  await tester.ensureVisible(find.text(l.accountDelete));
  await tester.tap(find.text(l.accountDelete));
  await tester.pumpAndSettle();
  expect(find.text(l.accountDeleteTitle), findsOneWidget);
  await tester.tap(inDialog(find.text(l.accountDelete)));
  await tester.pumpAndSettle();
  expect(find.text(l.accountDeletePasswordTitle), findsOneWidget);
}

Future<void> submitDelete(WidgetTester tester, AppLocalizations l) async {
  await tester.tap(inDialog(find.text(l.accountDelete)));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

bool isObscured(WidgetTester tester, String label) {
  return tester.widget<EditableText>(find.descendant(of: field(label), matching: find.byType(EditableText))).obscureText;
}

Future<void> save(WidgetTester tester, AppLocalizations l) async {
  await tester.ensureVisible(find.text(l.accountSavePassword));
  await tester.tap(find.text(l.accountSavePassword));
  await tester.pump();
}

void main() {
  testWidgets('Change password asks for the current, new and confirmed password', (tester) async {
    final l = await openPasswordForm(tester, 'en');

    expect(field(l.accountCurrentPassword), findsOneWidget);
    expect(field(l.accountNewPassword), findsOneWidget);
    expect(field(l.accountConfirmNewPassword), findsOneWidget);

    // Nothing entered: every field is required.
    await save(tester, l);
    expect(find.text(l.authPasswordEmpty), findsNWidgets(2));
    expect(find.text(l.authConfirmEmpty), findsOneWidget);

    // The confirmation must match.
    await tester.enterText(field(l.accountCurrentPassword), 'Oldpass1');
    await tester.enterText(field(l.accountNewPassword), 'Newpass1');
    await tester.enterText(field(l.accountConfirmNewPassword), 'Newpass2');
    await save(tester, l);
    expect(find.text(l.authPasswordMismatch), findsOneWidget);

    // The new password must differ from the current one.
    await tester.enterText(field(l.accountNewPassword), 'Oldpass1');
    await tester.enterText(field(l.accountConfirmNewPassword), 'Oldpass1');
    await save(tester, l);
    expect(find.text(l.accountPasswordSameAsOld), findsOneWidget);

    // A valid change closes the form and confirms.
    await tester.enterText(field(l.accountNewPassword), 'Newpass1');
    await tester.enterText(field(l.accountConfirmNewPassword), 'Newpass1');
    await save(tester, l);
    await tester.pump();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(l.accountPasswordChanged), findsOneWidget);
  });

  testWidgets('One toggle shows and hides all three password fields', (tester) async {
    final l = await openPasswordForm(tester, 'en');
    final labels = [l.accountCurrentPassword, l.accountNewPassword, l.accountConfirmNewPassword];

    expect(labels.every((label) => isObscured(tester, label)), isTrue);

    await tester.tap(find.byTooltip(l.accountShowPasswords).first);
    await tester.pump();
    expect(labels.every((label) => !isObscured(tester, label)), isTrue);

    await tester.tap(find.byTooltip(l.accountHidePasswords).last);
    await tester.pump();
    expect(labels.every((label) => isObscured(tester, label)), isTrue);
  });

  for (final code in ['ar', 'fr']) {
    testWidgets('Change-password form fits in "$code"', (tester) async {
      final l = await openPasswordForm(tester, code);
      await save(tester, l); // show the validation messages too
      await tester.tap(find.byTooltip(l.accountShowPasswords).first);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Deleting the account asks to confirm, then for the password', (tester) async {
    final (l, session) = await openAccountScreen(tester, 'en');
    await openDeletePasswordDialog(tester, l);

    // The password is required.
    await submitDelete(tester, l);
    expect(find.text(l.authPasswordEmpty), findsOneWidget);
    expect(session.state.personal, isNotNull);

    await tester.enterText(inDialog(find.byType(TextFormField)), 'Secret1');
    await submitDelete(tester, l);
    expect(find.byType(AlertDialog), findsNothing);
    expect(session.state.session, isNull);
    expect(find.text(l.accountDeleted), findsOneWidget);
  });

  testWidgets('Backing out of the warning keeps the account', (tester) async {
    final (l, session) = await openAccountScreen(tester, 'en');
    await tester.ensureVisible(find.text(l.accountDelete));
    await tester.tap(find.text(l.accountDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.accountKeep));
    await tester.pumpAndSettle();
    expect(find.text(l.accountDeletePasswordTitle), findsNothing);
    expect(session.state.personal, isNotNull);
  });

  testWidgets('A rejected password shows the error and keeps the account', (tester) async {
    final (l, session) = await openAccountScreen(tester, 'en', auth: _RejectingDeleteAuth.new);
    await openDeletePasswordDialog(tester, l);

    await tester.enterText(inDialog(find.byType(TextFormField)), 'wrong');
    await submitDelete(tester, l);
    expect(find.text('Incorrect password'), findsOneWidget);
    expect(find.text(l.accountDeletePasswordTitle), findsOneWidget);
    expect(session.state.personal, isNotNull);
  });

  for (final code in ['ar', 'fr']) {
    testWidgets('Delete-account password dialog fits in "$code"', (tester) async {
      final (l, _) = await openAccountScreen(tester, code, auth: _RejectingDeleteAuth.new);
      await openDeletePasswordDialog(tester, l);
      await submitDelete(tester, l); // validation message
      await tester.enterText(inDialog(find.byType(TextFormField)), 'wrong');
      await submitDelete(tester, l); // server error message
      expect(tester.takeException(), isNull);
    });
  }
}

/// Demo auth whose backend always rejects the delete-account password.
class _RejectingDeleteAuth extends LocalAuthRepository {
  _RejectingDeleteAuth(super.store, super.family);

  @override
  Future<void> deleteAccount(PersonalSession session, String? password) async {
    throw const AuthException('Incorrect password');
  }
}
