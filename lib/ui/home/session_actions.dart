import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../state/session/session_cubit.dart';

/// Sign-out helpers that also tidy up the UI.
///
/// They close pushed screens (e.g. Profile) so the sign-in screen is shown cleanly.
abstract final class SessionActions {
  static Future<void> signOut(BuildContext context) async {
    final session = context.read<SessionCubit>();
    resetUi(context);
    await session.signOut();
  }

  /// Deletes the account. Throws (leaving the UI as it is) if [password] is
  /// wrong or the request fails; call [resetUi] afterwards on success.
  static Future<void> deleteAccount(BuildContext context, String? password) {
    return context.read<SessionCubit>().deleteAccount(password);
  }

  /// Closes pushed screens and dialogs so the sign-in screen shows cleanly.
  static void resetUi(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
