import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

typedef Json = Map<String, dynamic>;

final class ApiError implements Exception {
  const ApiError(this.message, [this.status]);
  final String message;
  final int? status;
}

class Api {
  static const url = String.fromEnvironment(
    'SCREENORA_API',
    defaultValue: 'http://10.0.2.2:3000',
  );
  static const device = MethodChannel('screenora/device');
  late final _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8);
  String? token;

  Future<void> configure(String? value) async {
    await device.invokeMethod<void>('configure', {'url': url, 'token': value});
    token = value;
  }

  Future<Json> request(String method, String path, [Json? body]) async {
    try {
      return await _request(
        method,
        path,
        body,
      ).timeout(const Duration(seconds: 12));
    } on SocketException {
      throw const ApiError('Could not reach the Screenora server.');
    } on TimeoutException {
      throw const ApiError('The Screenora server took too long to respond.');
    } on HandshakeException {
      throw const ApiError('Could not establish a secure server connection.');
    }
  }

  Future<Json> _request(String method, String path, Json? body) async {
    final request = await _client.openUrl(method, Uri.parse('$url$path'));
    request.followRedirects = false;
    if (token case final value?) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $value');
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await utf8.decoder.bind(response).join();
    Json result;
    try {
      result = jsonDecode(text) as Json;
    } on Object {
      throw const ApiError('The server returned an invalid response.');
    }
    if (response.statusCode >= 400) {
      throw ApiError(result['error'] as String, response.statusCode);
    }
    return result;
  }

  Future<void> cache(Json state) =>
      device.invokeMethod<void>('policy', jsonEncode(state['policy']));

  Future<Json> sync() async {
    final report = await device.invokeMethod<String>('report');
    final state = await request('PUT', '/report', jsonDecode(report!) as Json);
    await cache(state);
    return state;
  }
}

String errorText(Object error) => switch (error) {
  ApiError(:final message) => message,
  PlatformException() => 'Android device settings could not be read.',
  _ => 'Something went wrong. Try again.',
};

List<Json> objects(Object? value) => (value as List? ?? []).cast<Json>();
List<int> numbers(Object? value) => (value as List? ?? []).cast<int>();
String span(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return h == 0 ? '${m}m' : '${h}h ${m.toString().padLeft(2, '0')}m';
}

String devicePath(Json device, String part) => '/devices/${device['id']}/$part';
