import '../models/child_device.dart';
import '../models/session.dart';
import '../repositories/auth_repository.dart';
import 'local_family_repository.dart';
import 'local_store.dart';

/// Offline sign-in used when no server is configured. It accepts any email
/// and password and keeps the session on the device.
///
/// The name given at sign-up is remembered per email (`account_names`).
/// Family mode is remembered per email (`family_owners`), so it survives
/// signing out and back in, like an account setting would.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store, this._family);

  final LocalStore _store;
  final LocalFamilyRepository _family;

  @override
  Future<Session?> restoreSession() async {
    final session = _store.read<Session?>(
      StorageKeys.session,
      (json) => Session.fromJson(json! as Map<String, dynamic>),
    );
    // Sessions saved before the flag lived on the session don't carry it.
    if (session is PersonalSession) {
      return session.copyWith(parentalModeEnabled: _familyOwners().contains(session.email));
    }
    return session;
  }

  @override
  Future<PersonalSession> signIn({required String email, required String password}) {
    final normalized = _normalize(email);
    return _startPersonalSession(normalized, _names()[normalized]);
  }

  @override
  Future<PersonalSession> signUp({required String username, required String email, required String password}) async {
    final normalized = _normalize(email);
    final name = username.trim();
    if (name.isNotEmpty) {
      await _store.write(StorageKeys.accountNames, {..._names(), normalized: name});
    }
    return _startPersonalSession(normalized, name);
  }

  @override
  bool get supportsGoogleSignIn => false;

  @override
  Future<PersonalSession> signInWithGoogle() {
    throw const AuthException('Google sign-in needs the Screenora server.');
  }

  @override
  Future<ChildSession?> pairChildDevice(ChildDevice device, String code) async {
    // There is no server to register [device] with.
    final child = await _family.linkDevice(code);
    if (child == null) return null;
    final session = ChildSession(profileId: child.id, childName: child.name);
    await _store.write(StorageKeys.session, session.toJson());
    return session;
  }

  @override
  Future<PersonalSession> changePassword(PersonalSession session, String? oldPassword, String newPassword) async {
    // Offline: passwords are never stored on the device.
    return session;
  }

  @override
  Future<PersonalSession> setParentalMode(PersonalSession session, bool enabled) async {
    final owners = _familyOwners()..remove(session.email);
    if (enabled) owners.add(session.email);
    await _store.write(StorageKeys.familyOwners, owners.toList());
    final updated = session.copyWith(parentalModeEnabled: enabled);
    await _store.write(StorageKeys.session, updated.toJson());
    return updated;
  }

  @override
  Future<void> signOut() => _store.remove(StorageKeys.session);

  /// Offline: passwords are never stored, so any password is accepted.
  @override
  Future<void> deleteAccount(PersonalSession session, String? password) async {
    await _store.write(
      StorageKeys.familyOwners,
      (_familyOwners()..remove(session.email)).toList(),
    );
    await _store.write(StorageKeys.accountNames, _names()..remove(session.email));
    await signOut();
  }

  Future<PersonalSession> _startPersonalSession(String email, String? name) async {
    final session = PersonalSession(
      // Without a saved name, the part of the email before the @.
      name: (name == null || name.isEmpty) ? email.split('@').first : name,
      email: email,
      parentalModeEnabled: _familyOwners().contains(email),
    );
    await _store.write(StorageKeys.session, session.toJson());
    return session;
  }

  static String _normalize(String email) => email.trim().toLowerCase();

  /// Names given at sign-up, by email.
  Map<String, String> _names() {
    return _store.read<Map<String, String>>(
          StorageKeys.accountNames,
          (json) => (json! as Map<String, dynamic>).cast<String, String>(),
        ) ??
        <String, String>{};
  }

  Set<String> _familyOwners() {
    return _store.read<Set<String>>(
          StorageKeys.familyOwners,
          (json) => (json! as List<dynamic>).cast<String>().toSet(),
        ) ??
        <String>{};
  }
}
