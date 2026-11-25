import '../models/session.dart';

/// Signs people in and out.
///
/// The app talks only to this interface. To use your backend, write an
/// `ApiAuthRepository implements AuthRepository` and register it in
/// `lib/app_dependencies.dart`.
abstract interface class AuthRepository {
  /// Returns the session saved on this device, if any.
  Future<Session?> restoreSession();

  Future<PersonalSession> signIn({required String email, required String password});

  Future<PersonalSession> signUp({required String username, required String email, required String password});

  Future<PersonalSession> signInWithGoogle();

  /// Links this device to a child profile. Returns `null` if the code is unknown.
  Future<ChildSession?> pairChildDevice(String code);

  Future<void> changePassword(PersonalSession session, String newPassword);

  Future<void> signOut();

  /// Deletes the account and everything stored for it.
  Future<void> deleteAccount(PersonalSession session);
}

/// Thrown by repositories when the backend rejects a request.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
