import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screenora/data/api/api_auth_repository.dart';
import 'package:screenora/data/api/api_client.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/repositories/auth_repository.dart';
import 'package:screenora/data/services/google_sign_in_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the Google account picker.
class _FakeGoogle extends GoogleSignInService {
  /// What the picker returns; `null` = the user closed it.
  String? token = 'google-id-token';
  bool unavailable = false;
  int signOuts = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<String?> idToken() async {
    if (unavailable) throw const GoogleSignInUnavailable('test');
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

void main() {
  late LocalStore store;
  late List<http.Request> requests;
  late _FakeGoogle google;

  ApiAuthRepository repository(Future<http.Response> Function(http.Request request) handler) {
    final client = MockClient((request) {
      requests.add(request);
      return handler(request);
    });
    return ApiAuthRepository(
      ApiClient(store, httpClient: client, baseUrl: 'http://server'),
      store,
      google: google,
    );
  }

  http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

  PersonalSession? saved() => store.read<Session?>(
        StorageKeys.session,
        (json) => Session.fromJson(json! as Map<String, dynamic>),
      ) as PersonalSession?;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.create();
    requests = [];
    google = _FakeGoogle();
  });

  test('Google sign-in sends the ID token and saves the session', () async {
    final repo = repository((_) async => json({
          'token': 'jwt',
          'mode': true,
          'name': 'Amina',
          'email': 'amina@gmail.com',
          'hasPassword': false,
        }));

    final session = await repo.signInWithGoogle();

    expect(requests.single.url.path, '/account/google');
    expect(jsonDecode(requests.single.body), {'idToken': 'google-id-token'});
    expect(session.email, 'amina@gmail.com');
    expect(session.name, 'Amina');
    expect(session.parentalModeEnabled, isTrue);
    expect(session.hasPassword, isFalse);
    expect(saved()?.token, 'jwt');
    expect(saved()?.hasPassword, isFalse);
  });

  test('closing the Google picker throws AuthCancelled without a request', () async {
    google.token = null;
    final repo = repository((_) async => json({}));

    await expectLater(repo.signInWithGoogle(), throwsA(isA<AuthCancelled>()));
    expect(requests, isEmpty);
  });

  test('a Google failure or server rejection becomes an AuthException', () async {
    google.unavailable = true;
    final repo = repository((_) async => json({'message': 'Google sign-in failed, please try again'}, 401));
    await expectLater(repo.signInWithGoogle(), throwsA(isA<AuthException>()));
    expect(requests, isEmpty);

    google.unavailable = false;
    await expectLater(
      repo.signInWithGoogle(),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', contains('Google sign-in failed'))),
    );
    // Rejected: forget the picked account so another can be chosen.
    expect(google.signOuts, 1);
    expect(saved(), isNull);
  });

  test('a Google account sets its first password without the old one', () async {
    const session = PersonalSession(
      name: 'A',
      email: 'a@gmail.com',
      parentalModeEnabled: false,
      token: 'jwt',
      hasPassword: false,
    );
    final repo = repository((_) async => json({'message': 'ok'}));

    final updated = await repo.changePassword(session, null, 'new-password');

    expect(jsonDecode(requests.single.body), {'newPassword': 'new-password'});
    expect(updated.hasPassword, isTrue);
    expect(saved()?.hasPassword, isTrue);
  });

  test('deleting a password-less account is confirmed with Google', () async {
    const session = PersonalSession(
      name: 'A',
      email: 'a@gmail.com',
      parentalModeEnabled: false,
      token: 'jwt',
      hasPassword: false,
    );
    final repo = repository((_) async => json({'message': 'ok'}));

    await repo.deleteAccount(session, null);

    expect(requests.single.method, 'DELETE');
    expect(jsonDecode(requests.single.body), {'idToken': 'google-id-token'});
    expect(google.signOuts, 1); // deleteAccount signs out
  });

  test('sessions saved before hasPassword existed have a password', () {
    final session = Session.fromJson({
      'role': 'personal',
      'name': 'A',
      'email': 'a@example.com',
      'parentalModeEnabled': false,
      'token': 'jwt',
    });
    expect((session! as PersonalSession).hasPassword, isTrue);
  });
}
