import '../models/child_profile.dart';

/// Child profiles that belong to parent accounts.
abstract interface class FamilyRepository {
  Future<List<ChildProfile>> fetchChildren(String parentEmail);

  /// Looks up a profile by pairing code (used on the child's device).
  Future<ChildProfile?> findByCode(String code);

  Future<ChildProfile> addChild({
    required String parentEmail,
    required String name,
    bool isSample = false,
  });

  Future<void> updateChild(ChildProfile child);

  Future<void> removeChild(String code);

  /// Signs the child's device out by issuing a new pairing code.
  Future<ChildProfile> regeneratePairingCode(String code);

  /// Marks the profile as linked to a device. Returns `null` if the code is unknown.
  Future<ChildProfile?> linkDevice(String code);

  /// Connection status of the child's device.
  Future<ChildStatus> fetchStatus(ChildProfile child);

  Future<void> removeAllForParent(String parentEmail);
}
