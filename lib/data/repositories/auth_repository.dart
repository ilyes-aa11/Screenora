import '../models/child_device.dart';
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

  /// Whether [signInWithGoogle] can be used (it needs the server).
  bool get supportsGoogleSignIn;

  /// Throws [AuthCancelled] if the user closes the Google account picker.
  Future<PersonalSession> signInWithGoogle();

  /// Links this [device] to the child profile that issued [code].
  ///
  /// Returns `null` if the code is unknown, expired or malformed; throws
  /// [AuthException] for any other failure.
  Future<ChildSession?> pairChildDevice(ChildDevice device, String code);

  /// Returns the updated session. [oldPassword] is `null` when the account
  /// has none yet ([PersonalSession.hasPassword] is `false`): this sets it.
  ///
  /// Throws [AuthException] if [oldPassword] is wrong or the new one is rejected.
  Future<PersonalSession> changePassword(PersonalSession session, String? oldPassword, String newPassword);

  /// Turns family mode on or off for the account and returns the updated
  /// session (with a backend, a new token that carries the mode).
  Future<PersonalSession> setParentalMode(PersonalSession session, bool enabled);

  Future<void> signOut();

  /// Deletes the account and everything stored for it.
  ///
  /// An account without a password ([password] is `null`) is confirmed by
  /// signing in with its Google account again.
  ///
  /// Throws [AuthException] if [password] is wrong or the request is rejected,
  /// or [AuthCancelled] if the user closes the Google picker; the account is
  /// then left untouched.
  Future<void> deleteAccount(PersonalSession session, String? password);
}

/// Thrown by repositories when the backend rejects a request.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The user closed the Google account picker. Not an error to show.
class AuthCancelled extends AuthException {
  const AuthCancelled() : super('Cancelled');
}
