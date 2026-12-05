import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/toast.dart';
import 'data/services/app_blocker_service.dart';
import 'l10n/l10n.dart';
import 'state/family/family_cubit.dart';
import 'state/navigation/navigation_cubit.dart';
import 'state/notifications/notifications_cubit.dart';
import 'state/screen_time/screen_time_cubit.dart';
import 'state/session/session_cubit.dart';
import 'state/settings/settings_cubit.dart';
import 'ui/auth_gate.dart';

class ScreenoraApp extends StatelessWidget {
  const ScreenoraApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    // The cubits live for the whole app, so they are provided with `.value`
    // (BlocProvider then leaves closing them to the app).
    return MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>.value(value: dependencies.session),
        BlocProvider<SettingsCubit>.value(value: dependencies.settings),
        BlocProvider<ScreenTimeCubit>.value(value: dependencies.screenTime),
        BlocProvider<FamilyCubit>.value(value: dependencies.family),
        BlocProvider<NotificationsCubit>.value(value: dependencies.notifications),
        BlocProvider<NavigationCubit>.value(value: dependencies.navigation),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        // Only the theme and language affect MaterialApp.
        buildWhen: (previous, current) =>
            previous.themeMode != current.themeMode || previous.language != current.language,
        builder: (context, settings) {
          return MaterialApp(
            title: 'Screenora',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: Toast.messengerKey,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            // `null` follows the phone; see `resolveAppLocale` for the fallback.
            locale: settings.language.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeListResolutionCallback: resolveAppLocale,
            builder: (context, child) {
              // Keep translations reachable from code without a context, and
              // tell the native block screen which language to use.
              final l10n = context.l10n;
              L10n.update(l10n);
              AppBlockerService.setLanguage(l10n.localeName);
              return child!;
            },
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
