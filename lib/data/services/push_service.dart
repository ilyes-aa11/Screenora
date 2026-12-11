import 'dart:async';

import 'package:flutter/services.dart';

/// A push message from the server, passed on by the native side.
///
/// [type] is `rules_changed` / `unlinked` (child phone), `child_updated`
/// (parent phone) or `token` (this phone's push token changed).
class PushEvent {
  const PushEvent(this.type, [this.data = const {}]);

  final String type;
  final Map<String, String> data;
}

/// Push messages (FCM), received natively by `PushService.kt` (Android only).
///
/// A child phone applies new rules natively, even while Screenora is closed.
/// While the app runs, every message is also forwarded here as a [PushEvent]
/// so the UI can refresh. Off Android nothing ever arrives and every call is a
/// no-op.
class PushService {
  const PushService();

  static const _channel = MethodChannel('screenora/screen_time');
  static const _events = MethodChannel('screenora/push');

  static final _controller = StreamController<PushEvent>.broadcast();
  static bool _listening = false;

  /// Messages received while the app is running.
  Stream<PushEvent> get events {
    if (!_listening) {
      _listening = true;
      _events.setMethodCallHandler((call) async {
        if (call.method != 'onPush') return;
        final data = Map<String, String>.from(call.arguments as Map? ?? const {});
        final type = data['type'];
        if (type != null) _controller.add(PushEvent(type, data));
      });
    }
    return _controller.stream;
  }

  /// This phone's push token, or `null` when push isn't available.
  Future<String?> getToken() async {
    try {
      return await _channel.invokeMethod<String>('getPushToken');
    } on MissingPluginException {
      return null; // not on Android
    } on PlatformException {
      return null;
    }
  }

  /// On a child phone: lets the native side fetch the parent's rules itself
  /// (from [apiUrl], as the device [token]) when a push arrives while
  /// Screenora is closed. Cleared by `AppBlockerService.stop` at sign-out.
  Future<void> setRemoteRulesSource(String apiUrl, String token) async {
    try {
      await _channel.invokeMethod<void>('setRemoteRulesSource', {'apiUrl': apiUrl, 'token': token});
    } on MissingPluginException {
      // not on Android
    }
  }
}
