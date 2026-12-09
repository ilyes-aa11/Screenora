import 'package:http/http.dart' as http;

import '../../l10n/l10n.dart';
import '../local/local_store.dart';
import '../models/child_device.dart';
import '../models/session.dart';
import '../repositories/auth_repository.dart';
import '../services/google_sign_in_service.dart';
import 'api_client.dart';

/// Accounts and child-device pairing on the Screenora server (`/account`, `/child/link`).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._store, {GoogleSignInService google = const GoogleSignInService()})
      : _google = google;

  final ApiClient _api;
  final LocalStore _store;
  final GoogleSignInService _google;

  @override
  Future<Session?> restoreSession() async {
    return _store.read<Session?>(
      StorageKeys.session,
      (json) => Session.fromJson(json! as Map<String, dynamic>),
    );
  }

  @override
  Future<PersonalSession> signIn({required String email, required String password}) async {
    final response = await _api.post('/account/login', {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = ApiClient.decode(response);
      final session = PersonalSession(
        name: data['name'] as String? ?? email,
        email: email,
        parentalModeEnabled: data['mode'] as bool? ?? false,
        token: data['token'] as String?,
      );
      await _save(session);
      return session;
    }
    throw _authError(response);
  }

  @override
  Future<PersonalSession> signUp({required String username, required String email, required String password}) async {
    final response = await _api.post('/account/register', {
      'username': username,
      'email': email,
      'password': password,
    });

    if (response.statusCode == 201) {
      final data = ApiClient.decode(response);
      final session = PersonalSession(
        name: username,
        email: email,
        parentalModeEnabled: false,
        token: data['token'] as String?,
      );
      await _save(session);
      return session;
    }
    throw _authError(response);
  }

  @override
  Future<void> signOut() async {
    await _store.remove(StorageKeys.session);
    await _google.signOut();
  }

  @override
  Future<PersonalSession> changePassword(PersonalSession session, String? oldPassword, String newPassword) async {
    if (session.token == null) throw const AuthException('You are not signed in');

    final response = await _api.put('/account/update-password', {
      if (oldPassword != null) 'oldPassword': oldPassword,
      'newPassword': newPassword,
    });

    if (response.statusCode != 200) throw _authError(response);
    if (session.hasPassword) return session;
    final updated = session.copyWith(hasPassword: true);
    await _save(updated);
    return updated;
  }

  @override
  Future<PersonalSession> setParentalMode(PersonalSession session, bool enabled) async {
    if (session.token == null) throw const AuthException('You are not signed in');

    final response = await _api.put('/account/update-mode', {
      'mode': enabled ? 'parental' : 'personal',
    });

    if (response.statusCode != 200) throw _authError(response);
    // The mode is inside the token, so the server issues a new one.
    final updated = session.copyWith(
      parentalModeEnabled: enabled,
      token: ApiClient.decode(response)['token'] as String,
    );
    await _save(updated);
    return updated;
  }

  @override
  bool get supportsGoogleSignIn => true;

  @override
  Future<PersonalSession> signInWithGoogle() async {
    final idToken = await _googleIdToken();
    final response = await _api.post('/account/google', {'idToken': idToken});

    if (response.statusCode != 200) {
      // Let the user pick another account next time.
      await _google.signOut();
      throw _authError(response);
    }
    final data = ApiClient.decode(response);
    final email = data['email'] as String;
    final session = PersonalSession(
      name: data['name'] as String? ?? email,
      email: email,
      parentalModeEnabled: data['mode'] as bool? ?? false,
      token: data['token'] as String?,
      hasPassword: data['hasPassword'] as bool? ?? true,
    );
    await _save(session);
    return session;
  }

  /// A Google ID token for the account the user picks.
  Future<String> _googleIdToken() async {
    if (!_google.isConfigured) throw AuthException(L10n.current.authGoogleNotConfigured);
    final String? token;
    try {
      token = await _google.idToken();
    } on GoogleSignInUnavailable {
      throw AuthException(L10n.current.authGoogleFailed);
    }
    if (token == null) throw const AuthCancelled();
    return token;
  }

  @override
  Future<ChildSession?> pairChildDevice(ChildDevice device, String code) async {
    final normalized = code.trim().toUpperCase();
    // The server only issues 8-character codes; don't spend a request on typos.
    if (!RegExp(r'^[A-Z0-9]{8}$').hasMatch(normalized)) return null;

    final response = await _api.post('/child/link', {
      'pairingCode': normalized,
      ...device.toJson(),
    });

    if (response.statusCode == 201) {
      final data = ApiClient.decode(response);
      final session = ChildSession(
        profileId: '${data['profileId']}',
        childName: data['childName'] as String,
        token: data['deviceToken'] as String,
      );
      await _save(session);
      return session;
    }
    // 404: unknown or expired code. 400: a code the server rejects as malformed.
    if (response.statusCode == 404 || response.statusCode == 400) return null;
    throw _authError(response);
  }

  @override
  Future<void> deleteAccount(PersonalSession session, String? password) async {
    if (session.token == null) throw const AuthException('You are not signed in');

    // Without a password, a fresh Google sign-in proves it's the owner.
    final proof = password != null ? {'password': password} : {'idToken': await _googleIdToken()};
    final response = await _api.delete('/account/delete', proof);

    if (response.statusCode != 200) throw _authError(response);
    await signOut();
  }

  Future<void> _save(Session session) => _store.write(StorageKeys.session, session.toJson());

  static AuthException _authError(http.Response response) =>
      AuthException(ApiClient.errorFrom(response).message);
}
