import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/session.dart';
import '../state/session/session_cubit.dart';
import 'auth/auth_screen.dart';
import 'home/home_loader.dart';

/// Shows the sign-in flow or the app, depending on the session.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session =
        context.select<SessionCubit, Session?>((cubit) => cubit.state.session);
    if (session == null) return const AuthScreen();
    // A new key per user reloads all their data. Keyed by user, not by the
    // session object, so a refreshed token (e.g. family mode) doesn't reload.
    return HomeLoader(
      key: ValueKey('${session.runtimeType}:${session.storageKey}'),
      session: session,
    );
  }
}
