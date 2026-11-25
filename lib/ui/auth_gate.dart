import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/session.dart';
import '../state/session_controller.dart';
import 'auth/auth_screen.dart';
import 'home/home_loader.dart';

/// Shows the sign-in flow or the app, depending on the session.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.select<SessionController, Session?>((c) => c.session);
    if (session == null) return const AuthScreen();
    // A new key per session reloads all data when the user changes.
    return HomeLoader(key: ObjectKey(session), session: session);
  }
}
