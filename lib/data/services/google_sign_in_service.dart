import 'dart:async';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// OAuth *Web* client ID from Google Cloud (the same value as the server's
/// `GOOGLE_CLIENT_ID`). Google issues ID tokens for it, which the server checks.
///
/// Set it at build time: `--dart-define=GOOGLE_SERVER_CLIENT_ID=….apps.googleusercontent.com`.
const String googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

/// Thrown when Google sign-in can't run (not configured, no Google Play
/// services, misconfigured OAuth client, …). Not thrown when the user cancels.
class GoogleSignInUnavailable implements Exception {
  const GoogleSignInUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'GoogleSignInUnavailable: $reason';
}

/// The Google account picker (Android Credential Manager), returning an ID
/// token for the server to verify.
class GoogleSignInService {
  const GoogleSignInService();

  static Future<void>? _initialized;

  bool get isConfigured => googleServerClientId.isNotEmpty;

  /// Lets the user pick a Google account and returns its ID token, or `null`
  /// if they close the picker.
  ///
  /// Throws [GoogleSignInUnavailable] for any other failure.
  Future<String?> idToken() async {
    if (!isConfigured) throw const GoogleSignInUnavailable('GOOGLE_SERVER_CLIENT_ID is not set');
    try {
      await _initialize();
      final account = await GoogleSignIn.instance.authenticate(scopeHint: const ['email']);
      final token = account.authentication.idToken;
      if (token == null) throw const GoogleSignInUnavailable('Google returned no ID token');
      return token;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw GoogleSignInUnavailable('${error.code.name}: ${error.description}');
    } on MissingPluginException {
      throw const GoogleSignInUnavailable('Not supported on this platform');
    } on PlatformException catch (error) {
      throw GoogleSignInUnavailable('${error.code}: ${error.message}');
    }
  }

  /// Forgets the chosen Google account, so the next sign-in shows the picker
  /// again. Best effort.
  Future<void> signOut() async {
    if (_initialized == null) return;
    try {
      await _initialized;
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Nothing to undo if Google sign-in never worked on this device.
    }
  }

  static Future<void> _initialize() {
    return _initialized ??= GoogleSignIn.instance
        .initialize(serverClientId: googleServerClientId)
        .catchError((Object error) {
      _initialized = null; // Try again next time.
      throw error;
    });
  }
}
