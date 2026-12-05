import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/toast.dart';
import 'data/services/app_blocker_service.dart';
import 'l10n/l10n.dart';
import 'state/settings_controller.dart';
import 'ui/auth_gate.dart';

class ScreenoraApp extends StatelessWidget {
  const ScreenoraApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    // Controllers live for the whole app, so they are provided with `.value`.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: dependencies.session),
        ChangeNotifierProvider.value(value: dependencies.settings),
        ChangeNotifierProvider.value(value: dependencies.screenTime),
        ChangeNotifierProvider.value(value: dependencies.focusTimer),
        ChangeNotifierProvider.value(value: dependencies.family),
        ChangeNotifierProvider.value(value: dependencies.notifications),
        ChangeNotifierProvider.value(value: dependencies.navigation),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.select<SettingsController, ThemeMode>((s) => s.themeMode);
          final language = context.select<SettingsController, AppLanguage>((s) => s.language);
          return MaterialApp(
            title: 'Screenora',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: Toast.messengerKey,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            // `null` follows the phone; see `resolveAppLocale` for the fallback.
            locale: language.locale,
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
