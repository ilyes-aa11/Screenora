import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/session.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/family_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/screen_time_repository.dart';
import '../../data/repositories/settings_repository.dart';

part 'session_state.dart';

/// Owns the signed-in session and the sign-in / sign-out flows.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required AuthRepository auth,
    required FamilyRepository family,
    required ScreenTimeRepository screenTime,
    required SettingsRepository settings,
    required NotificationRepository notifications,
  })  : _auth = auth,
        _family = family,
        _screenTime = screenTime,
        _settings = settings,
        _notifications = notifications,
        super(const SessionState());

  final AuthRepository _auth;
  final FamilyRepository _family;
  final ScreenTimeRepository _screenTime;
  final SettingsRepository _settings;
  final NotificationRepository _notifications;

  /// Restores the session saved on this device, if any.
  Future<void> restore() async {
    final session = await _auth.restoreSession();
    emit(state.copyWith(session: () => session));
  }

  /// Throws if the request is rejected; the session stays signed out.
  Future<void> signIn(String email, String password) {
    return _run(() => _auth.signIn(email: email, password: password));
  }

  Future<void> signUp(String username, String email, String password) {
    return _run(() => _auth.signUp(username: username, email: email, password: password));
  }

  Future<void> signInWithGoogle() => _run(_auth.signInWithGoogle);

  /// Links this device as a child. Returns `false` if the code is unknown.
  Future<bool> pairDevice(String code) async {
    final session = await _auth.pairChildDevice(code);
    if (session == null) return false;
    emit(state.copyWith(session: () => session));
    return true;
  }

  Future<void> changePassword(String newPassword) async {
    final account = state.personal;
    if (account == null) return;
    await _auth.changePassword(account, newPassword);
  }

  Future<void> signOut() async {
    await _screenTime.stopBlocking();
    await _auth.signOut();
    emit(const SessionState());
  }

  /// Deletes the adult account together with its child profiles and rules.
  Future<void> deleteAccount() async {
    final account = state.personal;
    if (account == null) return;
    await _family.removeAllForParent(account.email);
    await _settings.saveFamilyEnabled(account.email, false);
    await _screenTime.stopBlocking();
    await _screenTime.clear(account.storageKey);
    await _notifications.clear(account);
    await _auth.deleteAccount(account);
    emit(const SessionState());
  }

  Future<void> _run(Future<Session> Function() request) async {
    emit(state.copyWith(isBusy: true));
    try {
      final session = await request();
      emit(SessionState(session: session));
    } catch (_) {
      emit(state.copyWith(isBusy: false));
      rethrow;
    }
  }
}
