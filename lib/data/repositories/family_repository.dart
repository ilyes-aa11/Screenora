import '../models/child_profile.dart';
import '../models/schedule.dart';
import '../models/session.dart';
import '../models/tracked_app.dart';

/// Child profiles that belong to parent accounts, and the child device's view
/// of its own profile. Children are identified by [ChildProfile.id].
abstract interface class FamilyRepository {
  /// The parent's child profiles.
  Future<List<ChildProfile>> fetchChildren(String parentEmail);

  /// On a child device: the profile it is linked to, with the parent's rules.
  /// Returns `null` once the device is no longer linked.
  Future<ChildProfile?> fetchForChild(ChildSession session);

  /// Apps installed on the child's phone (limits are keyed by their ids).
  ///
  /// Returns `null` when this repository can't know them, in which case the
  /// parent picks from this device's apps (offline mode).
  Future<List<TrackedApp>?> fetchChildApps(ChildProfile child);

  /// Creates a profile, ready to be paired.
  Future<ChildProfile> addChild({required String parentEmail, required String name});

  /// `0` means unlimited.
  Future<void> setDailyGoal(String childId, int minutes);

  /// `null` removes the rule, `0` blocks the app.
  Future<void> setAppLimit(String childId, String appId, int? minutes);

  /// Replaces all of the child's schedules.
  Future<void> saveSchedules(String childId, List<Schedule> schedules);

  Future<void> setAlertsEnabled(String childId, bool enabled);

  Future<void> removeChild(String childId);

  /// Issues a new pairing code (replacing any pending one).
  Future<void> regeneratePairingCode(String childId);

  /// Signs the child's device out; its rules are kept on the profile.
  Future<void> unlinkDevice(String childId);

  /// Connection status of the child's device.
  Future<ChildStatus> fetchStatus(ChildProfile child);

  /// On a child device: tells the parent's side this phone is alive and which
  /// apps it has. Best effort; callers may ignore failures.
  Future<void> reportDevice(ChildSession session, List<TrackedApp> installedApps);

  /// Forgets everything stored for the parent (account deletion).
  Future<void> removeAllForParent(String parentEmail);

  /// Fires when the server reports a change for this phone while the app is
  /// running (a push: new rules for a child, a child linking or reporting its
  /// apps for a parent, or a new push token). Never fires offline.
  Stream<void> get remoteChanges;

  /// Registers this phone for those pushes under [session]. Best effort:
  /// does nothing when push isn't available or it is already registered.
  Future<void> registerPushToken(Session session);

  /// Stops pushes to this phone for an adult [session] (sign-out). Best effort.
  Future<void> unregisterPushToken(Session session);
}
