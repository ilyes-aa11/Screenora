import 'package:flutter/services.dart';

import '../models/child_device.dart';

/// Reads this phone's Android ID and name through the native
/// `screenora/screen_time` channel, for linking it as a child device.
class DeviceInfoService {
  const DeviceInfoService();

  static const _channel = MethodChannel('screenora/screen_time');

  /// Used off Android (tests, desktop), where the channel isn't registered.
  static const fallback = ChildDevice(androidId: 'unknown-device', deviceName: 'Unknown device');

  Future<ChildDevice> current() async {
    try {
      final info = await _channel.invokeMapMethod<String, dynamic>('getDeviceInfo');
      final androidId = info?['androidId'] as String?;
      final deviceName = info?['deviceName'] as String?;
      return ChildDevice(
        androidId: (androidId == null || androidId.isEmpty) ? fallback.androidId : androidId,
        deviceName: (deviceName == null || deviceName.trim().isEmpty) ? fallback.deviceName : deviceName,
      );
    } on MissingPluginException {
      return fallback;
    }
  }
}
