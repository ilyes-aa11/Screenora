import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/session.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/family_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/screen_time_repository.dart';
import '../../data/services/device_info_service.dart';

part 'session_state.dart';

/// Owns the signed-in session and the sign-in / sign-out flows.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required AuthRepository auth,
    required FamilyRepository family,
    required ScreenTimeRepository screenTime,
    required NotificationRepository notifications,
    DeviceInfoService deviceInfo = const DeviceInfoService(),
  })  : _auth = auth,
        _family = family,
        _screenTime = screenTime,
        _notifications = notifications,
        _deviceInfo = deviceInfo,
        super(const SessionState());

  final AuthRepository _auth;
  final FamilyRepository _family;
  final ScreenTimeRepository _screenTime;
  final NotificationRepository _notifications;
  final DeviceInfoService _deviceInfo;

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

  /// Whether the Google button should be offered (it needs the server).
  bool get supportsGoogleSignIn => _auth.supportsGoogleSignIn;

  Future<void> signInWithGoogle() => _run(_auth.signInWithGoogle);

  /// Links this device as a child. Returns `false` if the code is unknown.
  ///
  /// Throws [AuthException] if the request fails for another reason.
  Future<bool> pairDevice(String code) async {
    final device = await _deviceInfo.current();
    final session = await _auth.pairChildDevice(device, code);
    if (session == null) return false;
    emit(state.copyWith(session: () => session));
    return true;
  }

  /// Throws if the request is rejected (e.g. [oldPassword] is wrong).
  /// [oldPassword] is `null` to set a first password on a Google account.
  Future<void> changePassword(String? oldPassword, String newPassword) async {
    final account = state.personal;
    if (account == null) return;
    final updated = await _auth.changePassword(account, oldPassword, newPassword);
    emit(state.copyWith(session: () => updated));
  }

  /// Turns family mode on or off for the signed-in adult.
  ///
  /// Throws if the request is rejected; the session is then unchanged.
  Future<void> setParentalMode(bool enabled) async {
    final account = state.personal;
    if (account == null || account.parentalModeEnabled == enabled) return;
    final updated = await _auth.setParentalMode(account, enabled);
    emit(state.copyWith(session: () => updated));
  }

  Future<void> signOut() async {
    final session = state.session;
    if (session != null) {
      try {
        // Before the session is forgotten: the request needs its token.
        await _family.unregisterPushToken(session);
      } catch (_) {
        // Offline: the server drops the token once FCM reports it stale.
      }
    }
    await _screenTime.stopBlocking();
    await _auth.signOut();
    emit(const SessionState());
  }

  /// Deletes the adult account together with its child profiles and rules.
  ///
  /// Throws if [password] is wrong or the request is rejected. The account is
  /// deleted first so that nothing on the device is wiped when that happens.
  /// [password] is `null` for an account without one (confirmed with Google).
  Future<void> deleteAccount(String? password) async {
    final account = state.personal;
    if (account == null) return;
    await _auth.deleteAccount(account, password);
    await _family.removeAllForParent(account.email);
    await _screenTime.stopBlocking();
    await _screenTime.clear(account.storageKey);
    await _notifications.clear(account);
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
