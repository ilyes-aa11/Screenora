import 'dart:math';

import '../models/child_profile.dart';
import '../models/schedule.dart';
import '../models/session.dart';
import '../models/tracked_app.dart';
import '../repositories/family_repository.dart';
import 'local_store.dart';

/// Keeps child profiles on this device.
///
/// Pairing therefore only works on the same phone (sign out, then link as the
/// child). A profile's id and pairing code are the same value here, and the
/// code doesn't expire. A backend makes pairing work across devices.
class LocalFamilyRepository implements FamilyRepository {
  LocalFamilyRepository(this._store);

  final LocalStore _store;
  final _random = Random.secure();

  /// Daily screen limit a new profile starts with: 3 hours.
  static const _defaultChildGoal = 180;

  @override
  Future<List<ChildProfile>> fetchChildren(String parentEmail) async {
    return _all().where((child) => child.parentEmail == parentEmail).toList();
  }

  @override
  Future<ChildProfile?> fetchForChild(ChildSession session) async {
    final child = _find(session.profileId);
    // Unlinked when the parent signed the device out.
    return child != null && child.linked ? child : null;
  }

  @override
  Future<List<TrackedApp>?> fetchChildApps(ChildProfile child) async => null;

  /// Local-only: the profile whose pairing code is [code], if any.
  Future<ChildProfile?> findByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    for (final child in _all()) {
      if (child.pairingCode == normalized) return child;
    }
    return null;
  }

  /// Local-only: marks the profile with [code] as linked. Returns `null` if
  /// the code is unknown.
  Future<ChildProfile?> linkDevice(String code) async {
    final child = await findByCode(code);
    if (child == null) return null;
    final linked = child.copyWith(linked: true);
    await _replace(linked);
    return linked;
  }

  @override
  Future<ChildProfile> addChild({required String parentEmail, required String name}) async {
    final code = _newPairingCode();
    final child = ChildProfile(
      id: code,
      pairingCode: code,
      name: name,
      parentEmail: parentEmail,
      dailyGoal: _defaultChildGoal,
    );
    await _save([..._all(), child]);
    return child;
  }

  @override
  Future<void> setDailyGoal(String childId, int minutes) =>
      _update(childId, (child) => child.copyWith(dailyGoal: minutes));

  @override
  Future<void> setAppLimit(String childId, String appId, int? minutes) =>
      _update(childId, (child) => child.withAppLimit(appId, minutes));

  @override
  Future<void> saveSchedules(String childId, List<Schedule> schedules) =>
      _update(childId, (child) => child.copyWith(schedules: schedules));

  @override
  Future<void> setAlertsEnabled(String childId, bool enabled) =>
      _update(childId, (child) => child.copyWith(alertsEnabled: enabled));

  @override
  Future<void> removeChild(String childId) async {
    await _save(_all().where((child) => child.id != childId).toList());
  }

  @override
  Future<void> regeneratePairingCode(String childId) {
    final code = _newPairingCode();
    return _update(childId, (child) => child.copyWith(pairingCode: () => code));
  }

  @override
  Future<void> unlinkDevice(String childId) =>
      _update(childId, (child) => child.copyWith(linked: false));

  @override
  Future<ChildStatus> fetchStatus(ChildProfile child) async {
    // Without a server there is no live presence, so a linked device is
    // shown as connected but offline.
    return child.linked ? ChildStatus.idle : ChildStatus.disconnected;
  }

  @override
  Future<void> reportDevice(ChildSession session, List<TrackedApp> installedApps) async {
    // Nobody to report to: parent and child share this phone.
  }

  @override
  Future<void> removeAllForParent(String parentEmail) async {
    await _save(_all().where((child) => child.parentEmail != parentEmail).toList());
  }

  // Offline there is no server to push anything.
  @override
  Stream<void> get remoteChanges => const Stream.empty();

  @override
  Future<void> registerPushToken(Session session) async {}

  @override
  Future<void> unregisterPushToken(Session session) async {}

  ChildProfile? _find(String childId) {
    for (final child in _all()) {
      if (child.id == childId) return child;
    }
    return null;
  }

  Future<void> _update(String childId, ChildProfile Function(ChildProfile) change) async {
    final child = _find(childId);
    if (child != null) await _replace(change(child));
  }

  Future<void> _replace(ChildProfile child) async {
    await _save([
      for (final item in _all()) item.id == child.id ? child : item,
    ]);
  }

  List<ChildProfile> _all() {
    return _store.read<List<ChildProfile>>(
          StorageKeys.children,
          (json) => (json! as List<dynamic>)
              .cast<Map<String, dynamic>>()
              // Older versions added an example profile; it isn't a real child.
              .where((e) => e['isSample'] != true)
              .map(ChildProfile.fromJson)
              .toList(),
        ) ??
        <ChildProfile>[];
  }

  Future<void> _save(List<ChildProfile> children) {
    return _store.write(
      StorageKeys.children,
      children.map((child) => child.toJson()).toList(),
    );
  }

  /// `SC-1A2B3C4D`
  String _newPairingCode() {
    final hex = List.generate(4, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    return 'SC-${hex.join().toUpperCase()}';
  }
}
