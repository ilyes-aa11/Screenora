import 'dart:math';

import '../models/child_profile.dart';
import '../repositories/family_repository.dart';
import 'demo_data.dart';
import 'local_store.dart';

/// Keeps child profiles on this device.
///
/// Pairing therefore only works on the same phone (sign out, then link as the
/// child). A backend makes pairing work across devices.
class LocalFamilyRepository implements FamilyRepository {
  LocalFamilyRepository(this._store);

  final LocalStore _store;
  final _random = Random.secure();

  @override
  Future<List<ChildProfile>> fetchChildren(String parentEmail) async {
    return _all().where((child) => child.parentEmail == parentEmail).toList();
  }

  @override
  Future<ChildProfile?> findByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized == DemoData.demoChildCode) return DemoData.demoChild;
    for (final child in _all()) {
      if (child.code == normalized) return child;
    }
    return null;
  }

  @override
  Future<ChildProfile> addChild({
    required String parentEmail,
    required String name,
    bool isSample = false,
  }) async {
    final child = isSample
        ? DemoData.demoChild.copyWith(
            code: _newPairingCode(),
            parentEmail: parentEmail,
            isSample: true,
            linked: true,
          )
        : ChildProfile(
            code: _newPairingCode(),
            name: name,
            parentEmail: parentEmail,
            dailyGoal: DemoData.defaultChildGoal,
          );
    await _save([..._all(), child]);
    return child;
  }

  @override
  Future<void> updateChild(ChildProfile child) async {
    await _save([
      for (final item in _all()) item.code == child.code ? child : item,
    ]);
  }

  @override
  Future<void> removeChild(String code) async {
    await _save(_all().where((child) => child.code != code).toList());
  }

  @override
  Future<ChildProfile> regeneratePairingCode(String code) async {
    final current = _all().firstWhere((child) => child.code == code);
    final updated = current.copyWith(code: _newPairingCode(), linked: false, isSample: false);
    await _save([
      for (final item in _all()) item.code == code ? updated : item,
    ]);
    return updated;
  }

  @override
  Future<ChildProfile?> linkDevice(String code) async {
    final child = await findByCode(code);
    if (child == null) return null;
    if (child.code == DemoData.demoChildCode) return child;
    final linked = child.copyWith(linked: true, isSample: false);
    await updateChild(linked);
    return linked;
  }

  @override
  Future<ChildStatus> fetchStatus(ChildProfile child) async {
    // Without a server there is no live presence, so a linked device is
    // shown as connected but offline.
    return child.linked ? ChildStatus.idle : ChildStatus.disconnected;
  }

  @override
  Future<void> removeAllForParent(String parentEmail) async {
    await _save(_all().where((child) => child.parentEmail != parentEmail).toList());
  }

  List<ChildProfile> _all() {
    return _store.read<List<ChildProfile>>(
          StorageKeys.children,
          (json) => (json! as List<dynamic>)
              .map((e) => ChildProfile.fromJson(e as Map<String, dynamic>))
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
