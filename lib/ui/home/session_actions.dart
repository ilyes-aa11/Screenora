import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/focus_timer_controller.dart';
import '../../state/session_controller.dart';

/// Sign-out helpers that also tidy up the UI.
///
/// They stop any running focus session and close pushed screens
/// (e.g. Profile) so the sign-in screen is shown cleanly.
abstract final class SessionActions {
  static Future<void> signOut(BuildContext context) async {
    final session = context.read<SessionController>();
    _resetUi(context);
    await session.signOut();
  }

  static Future<void> deleteAccount(BuildContext context) async {
    final session = context.read<SessionController>();
    _resetUi(context);
    await session.deleteAccount();
  }

  static void _resetUi(BuildContext context) {
    context.read<FocusTimerController>().reset();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
