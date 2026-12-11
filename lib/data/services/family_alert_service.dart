import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../models/child_profile.dart';
import '../models/session.dart';

/// Configures Android's background heartbeat or parent notification checks.
abstract final class FamilyAlertService {
  static const _channel = MethodChannel('screenora/screen_time');

  static Future<void> configure(Session session, List<ChildProfile> children) async {
    if (!backendConfigured) return;
    final (role, token) = switch (session) {
      PersonalSession(parentalModeEnabled: true, :final token) => ('parent', token),
      ChildSession(:final token) => ('child', token),
      _ => (null, null),
    };
    try {
      await _channel.invokeMethod<void>('configureFamilyAlerts', {
        'url': apiBaseUrl,
        'role': role,
        'token': token,
        'disconnectIds': [for (final child in children) if (child.alertsEnabled) child.id],
      });
    } on MissingPluginException {
      // The background worker is Android-only.
    } on PlatformException catch (error) {
      debugPrint('Family alert setup failed: ${error.code}');
    }
  }
}
