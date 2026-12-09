/// The phone being linked as a child device, sent to the backend on pairing.
///
/// Filled from the native `getDeviceInfo` channel method by `DeviceInfoService`.
class ChildDevice {
  const ChildDevice({required this.androidId, required this.deviceName});

  /// `Settings.Secure.ANDROID_ID`: stable per app signing key, user and device.
  final String androidId;

  /// The user-visible phone name, or "Manufacturer Model".
  final String deviceName;

  /// Body fields for `POST /child/link`, capped to the server's column sizes.
  Map<String, dynamic> toJson() => {
        'androidId': _cap(androidId, 64),
        'deviceName': _cap(deviceName.trim(), 100),
      };

  static String _cap(String value, int max) =>
      value.length > max ? value.substring(0, max) : value;
}
