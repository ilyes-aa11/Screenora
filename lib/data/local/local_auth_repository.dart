import '../models/session.dart';
import '../repositories/auth_repository.dart';
import '../repositories/family_repository.dart';
import 'demo_data.dart';
import 'local_store.dart';

/// Demo sign-in that accepts any email and password and keeps the session
/// on the device. Replace with a real implementation for production.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store, this._family);

  final LocalStore _store;
  final FamilyRepository _family;

  @override
  Future<Session?> restoreSession() async {
    return _store.read<Session?>(
      StorageKeys.session,
      (json) => Session.fromJson(json! as Map<String, dynamic>),
    );
  }

  @override
  Future<PersonalSession> signIn({required String email, required String password}) {
    return _startPersonalSession(email);
  }

  @override
  Future<PersonalSession> signUp({required String username, required String email, required String password}) {
    return _startPersonalSession(email);
  }

  @override
  Future<PersonalSession> signInWithGoogle() {
    return _startPersonalSession(DemoData.defaultEmail);
  }

  @override
  Future<ChildSession?> pairChildDevice(String code) async {
    final normalized = code.trim().toUpperCase();
    final child = await _family.linkDevice(normalized);
    if (child == null) return null;
    final session = ChildSession(code: child.code);
    await _store.write(StorageKeys.session, session.toJson());
    return session;
  }

  @override
  Future<void> changePassword(PersonalSession session, String newPassword) async {
    // Demo only: passwords are never stored on the device.
  }

  @override
  Future<void> signOut() => _store.remove(StorageKeys.session);

  @override
  Future<void> deleteAccount(PersonalSession session) => signOut();

  Future<PersonalSession> _startPersonalSession(String email) async {
    final session = PersonalSession(
      name: DemoData.defaultUserName,
      email: email.trim().isEmpty ? DemoData.defaultEmail : email.trim().toLowerCase(),
    );
    await _store.write(StorageKeys.session, session.toJson());
    return session;
  }
}
