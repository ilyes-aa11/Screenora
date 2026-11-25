import 'package:flutter/foundation.dart';

import '../data/models/child_profile.dart';
import '../data/repositories/family_repository.dart';

/// Child profiles for a parent, or the paired profile on a child device.
class FamilyController extends ChangeNotifier {
  FamilyController(this._repository);

  final FamilyRepository _repository;

  String _parentEmail = '';
  List<ChildProfile> _children = const [];
  Map<String, ChildStatus> _statuses = const {};
  ChildProfile? _pairedChild;

  List<ChildProfile> get children => _children;

  /// On a child device: the profile this device is linked to.
  ChildProfile? get pairedChild => _pairedChild;

  ChildStatus statusOf(ChildProfile child) => _statuses[child.code] ?? ChildStatus.disconnected;

  ChildProfile? findChild(String code) {
    for (final child in _children) {
      if (child.code == code) return child;
    }
    return null;
  }

  Future<void> loadForParent(String parentEmail) async {
    _parentEmail = parentEmail;
    _pairedChild = null;
    await _reload();
  }

  /// Returns `false` if the profile no longer exists (e.g. it was removed or
  /// the parent signed this device out).
  Future<bool> loadForChild(String code) async {
    _parentEmail = '';
    _children = const [];
    _statuses = const {};
    _pairedChild = await _repository.findByCode(code);
    notifyListeners();
    return _pairedChild != null;
  }

  Future<ChildProfile> addChild(String name) async {
    final child = await _repository.addChild(parentEmail: _parentEmail, name: name);
    await _reload();
    return child;
  }

  /// Adds the example profile the first time family mode is turned on.
  Future<void> addSampleChildIfEmpty() async {
    if (_children.isNotEmpty) return;
    await _repository.addChild(parentEmail: _parentEmail, name: '', isSample: true);
    await _reload();
  }

  Future<void> updateChild(ChildProfile child) async {
    _children = [for (final c in _children) c.code == child.code ? child : c];
    notifyListeners();
    await _repository.updateChild(child);
  }

  Future<void> removeChild(String code) async {
    await _repository.removeChild(code);
    await _reload();
  }

  /// Signs the child's device out. Returns the profile with its new code.
  Future<ChildProfile> signChildOut(String code) async {
    final updated = await _repository.regeneratePairingCode(code);
    await _reload();
    return updated;
  }

  Future<void> _reload() async {
    final children = await _repository.fetchChildren(_parentEmail);
    final statuses = <String, ChildStatus>{
      for (final child in children) child.code: await _repository.fetchStatus(child),
    };
    _children = children;
    _statuses = statuses;
    notifyListeners();
  }
}
