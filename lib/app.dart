import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/toast.dart';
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
          return MaterialApp(
            title: 'Screenora',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: Toast.messengerKey,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
