import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/session.dart';
import '../../state/family/family_cubit.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../../state/session/session_cubit.dart';

/// Reloads what the signed-in user sees: run by [HomeShell] on resume and
/// when the server pushes a change, and by pull-to-refresh.
abstract final class HomeRefresh {
  /// The refresh in progress, so a pull during a timed refresh waits for it
  /// instead of sending the same requests again.
  static Future<void>? _running;

  /// Usage for everyone. A parent in family mode also picks up child status
  /// and pairing. A child device picks up rule changes from the parent,
  /// checks in, and leaves if the parent signed it out.
  static Future<void> run(BuildContext context) {
    return _running ??= _run(
      context.read<ScreenTimeCubit>(),
      context.read<FamilyCubit>(),
      context.read<SessionCubit>(),
    ).whenComplete(() => _running = null);
  }

  static Future<void> _run(
    ScreenTimeCubit screenTime,
    FamilyCubit family,
    SessionCubit sessionCubit,
  ) async {
    await screenTime.refreshUsage();

    final session = sessionCubit.state.session;
    // Cheap when nothing changed; picks up a new push token.
    if (session != null) await family.registerPushToken(session);
    if (session is PersonalSession && session.parentalModeEnabled) {
      await family.refresh();
      return;
    }
    if (session is! ChildSession) return;
    try {
      if (!await family.loadForChild(session)) {
        await sessionCubit.signOut();
        return;
      }
    } catch (_) {
      // Server unreachable: keep the rules we have and try again next time.
    }
    await family.reportDevice(session, screenTime.state.apps);
  }
}
