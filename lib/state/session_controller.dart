import 'package:flutter/foundation.dart';

import '../data/models/session.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/family_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/screen_time_repository.dart';
import '../data/repositories/settings_repository.dart';

/// Owns the signed-in session and the sign-in / sign-out flows.
class SessionController extends ChangeNotifier {
  SessionController({
    required AuthRepository auth,
    required FamilyRepository family,
    required ScreenTimeRepository screenTime,
    required SettingsRepository settings,
    required NotificationRepository notifications,
  })  : _auth = auth,
        _family = family,
        _screenTime = screenTime,
        _settings = settings,
        _notifications = notifications;

  final AuthRepository _auth;
  final FamilyRepository _family;
  final ScreenTimeRepository _screenTime;
  final SettingsRepository _settings;
  final NotificationRepository _notifications;

  Session? _session;
  bool _busy = false;

  Session? get session => _session;
  bool get isSignedIn => _session != null;
  bool get isChild => _session is ChildSession;

  /// True while a sign-in request is in flight.
  bool get isBusy => _busy;

  /// The adult account, or `null` on a child device.
  PersonalSession? get personal {
    final current = _session;
    return current is PersonalSession ? current : null;
  }

  Future<void> restore() async {
    _session = await _auth.restoreSession();
    notifyListeners();
  }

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
    _session = session;
    notifyListeners();
    return true;
  }

  Future<void> changePassword(String newPassword) async {
    final account = personal;
    if (account == null) return;
    await _auth.changePassword(account, newPassword);
  }

  Future<void> signOut() async {
    await _screenTime.stopBlocking();
    await _auth.signOut();
    _session = null;
    notifyListeners();
  }

  /// Deletes the adult account together with its child profiles and rules.
  Future<void> deleteAccount() async {
    final account = personal;
    if (account == null) return;
    await _family.removeAllForParent(account.email);
    await _settings.saveFamilyEnabled(account.email, false);
    await _screenTime.stopBlocking();
    await _screenTime.clear(account.storageKey);
    await _notifications.clear(account);
    await _auth.deleteAccount(account);
    _session = null;
    notifyListeners();
  }

  Future<void> _run(Future<Session> Function() request) async {
    _busy = true;
    notifyListeners();
    try {
      _session = await request();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
