import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/child_profile.dart';
import '../../data/repositories/family_repository.dart';

part 'family_state.dart';

/// Child profiles for a parent, or the paired profile on a child device.
class FamilyCubit extends Cubit<FamilyState> {
  FamilyCubit(this._repository) : super(const FamilyState());

  final FamilyRepository _repository;

  /// The parent whose children are loaded (empty on a child device).
  String _parentEmail = '';

  Future<void> loadForParent(String parentEmail) async {
    _parentEmail = parentEmail;
    await _reload();
  }

  /// Returns `false` if the profile no longer exists (e.g. it was removed or
  /// the parent signed this device out).
  Future<bool> loadForChild(String code) async {
    _parentEmail = '';
    final child = await _repository.findByCode(code);
    emit(FamilyState(pairedChild: child));
    return child != null;
  }

  Future<ChildProfile> addChild(String name) async {
    final child = await _repository.addChild(parentEmail: _parentEmail, name: name);
    await _reload();
    return child;
  }

  /// Adds the example profile the first time family mode is turned on.
  Future<void> addSampleChildIfEmpty() async {
    if (state.children.isNotEmpty) return;
    await _repository.addChild(parentEmail: _parentEmail, name: '', isSample: true);
    await _reload();
  }

  Future<void> updateChild(ChildProfile child) async {
    emit(FamilyState(
      children: [for (final c in state.children) c.code == child.code ? child : c],
      statuses: state.statuses,
      pairedChild: state.pairedChild,
    ));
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
    emit(FamilyState(children: children, statuses: statuses));
  }
}
