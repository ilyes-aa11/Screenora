import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../local/local_store.dart';
import '../models/session.dart';

/// Base URL of the Screenora server, e.g. `http://192.168.1.20:3000`.
///
/// Set it at build time: `flutter run --dart-define=API_URL=http://…`.
/// When it is empty, the app runs on the local (offline) repositories.
const String apiBaseUrl = String.fromEnvironment('API_URL');

/// Whether the app was built to talk to a server.
bool get backendConfigured => apiBaseUrl.isNotEmpty;

/// A non-2xx answer from the server, carrying its `message` when it sent one.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

/// Small JSON-over-HTTP helper shared by the `Api…Repository` classes.
///
/// Requests carry the token of the session saved on this device (an adult's
/// account token or a child's device token), so repositories never pass
/// tokens around. Responses are returned as-is; use [decode] and [errorFrom].
class ApiClient {
  ApiClient(this._store, {http.Client? httpClient, String baseUrl = apiBaseUrl})
      : _http = httpClient ?? http.Client(),
        _baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  static const _timeout = Duration(seconds: 15);

  final LocalStore _store;
  final http.Client _http;
  final String _baseUrl;

  /// The server's address, without a trailing slash.
  String get baseUrl => _baseUrl;

  Future<http.Response> get(String path) => _send('GET', path);

  Future<http.Response> post(String path, [Object? body]) => _send('POST', path, body);

  Future<http.Response> put(String path, [Object? body]) => _send('PUT', path, body);

  Future<http.Response> patch(String path, [Object? body]) => _send('PATCH', path, body);

  Future<http.Response> delete(String path, [Object? body]) => _send('DELETE', path, body);

  Future<http.Response> _send(String method, String path, [Object? body]) {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers['Content-Type'] = 'application/json; charset=UTF-8';
    final token = _token();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    return _http.send(request).then(http.Response.fromStream).timeout(_timeout);
  }

  String? _token() {
    final session = _store.read<Session?>(
      StorageKeys.session,
      (json) => Session.fromJson(json! as Map<String, dynamic>),
    );
    return switch (session) {
      PersonalSession(:final token) => token,
      ChildSession(:final token) => token,
      null => null,
    };
  }

  /// Whether [error] means the server couldn't be reached (offline, timeout),
  /// as opposed to an answer from it.
  static bool isNetworkError(Object error) =>
      error is SocketException || error is http.ClientException || error is TimeoutException;

  /// The JSON body of [response] as a map.
  static Map<String, dynamic> decode(http.Response response) =>
      jsonDecode(response.body) as Map<String, dynamic>;

  /// An [ApiException] with the server's `message` when the body is JSON
  /// (it may not be, e.g. a proxy error page).
  static ApiException errorFrom(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic> && data['message'] is String) {
        return ApiException(response.statusCode, data['message'] as String);
      }
    } on FormatException {
      // Not JSON: fall through to the generic message.
    }
    return ApiException(response.statusCode, 'Request failed (${response.statusCode})');
  }
}
