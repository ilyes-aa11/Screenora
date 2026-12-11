import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/child_profile.dart';
import '../../data/models/schedule.dart';
import '../../data/models/session.dart';
import '../../data/models/tracked_app.dart';
import '../../data/repositories/family_repository.dart';

part 'family_state.dart';

/// Child profiles for a parent, or the paired profile on a child device.
///
/// Rule changes are shown at once, then saved. If saving fails, the profiles
/// are reloaded from the repository and the error is rethrown for the UI.
class FamilyCubit extends Cubit<FamilyState> {
  FamilyCubit(this._repository) : super(const FamilyState());

  final FamilyRepository _repository;

  /// The parent whose children are loaded (empty on a child device).
  String _parentEmail = '';

  Future<void> loadForParent(String parentEmail) async {
    _parentEmail = parentEmail;
    await _reload();
  }

  /// Reloads the parent's children to pick up changes made elsewhere (a child
  /// phone pairing or checking in). Best effort; does nothing on a child device.
  Future<void> refresh() async {
    if (_parentEmail.isEmpty) return;
    try {
      await _reload();
    } catch (_) {
      // Offline or server error: keep what is shown and try again next time.
    }
  }

  /// Forgets the loaded children (family mode turned off, or never on).
  void clear() {
    _parentEmail = '';
    emit(const FamilyState());
  }

  /// Returns `false` if this device is no longer linked (the parent removed
  /// the child or signed the device out).
  Future<bool> loadForChild(ChildSession session) async {
    _parentEmail = '';
    final child = await _repository.fetchForChild(session);
    emit(FamilyState(pairedChild: child));
    return child != null;
  }

  /// Fires when the server pushes a change for this phone while the app runs.
  /// The UI reacts with a refresh (see `HomeShell`).
  Stream<void> get remoteChanges => _repository.remoteChanges;

  /// Registers this phone for push messages. Best effort.
  Future<void> registerPushToken(Session session) async {
    try {
      await _repository.registerPushToken(session);
    } catch (_) {
      // Offline or server error: the next refresh tries again.
    }
  }

  /// On a child device: heartbeat plus the installed-app list. Best effort.
  Future<void> reportDevice(ChildSession session, List<TrackedApp> installedApps) async {
    try {
      await _repository.reportDevice(session, installedApps);
    } catch (_) {
      // Offline or server error: the next refresh tries again.
    }
  }

  /// Loads the apps on [child]'s phone into [FamilyState.childApps].
  Future<void> loadChildApps(ChildProfile child) async {
    final apps = await _repository.fetchChildApps(child);
    if (isClosed) return;
    emit(state.copyWith(childApps: {...state.childApps, child.id: apps}));
  }

  Future<ChildProfile> addChild(String name) async {
    final child = await _repository.addChild(parentEmail: _parentEmail, name: name);
    await _reload();
    return child;
  }

  Future<void> setDailyGoal(ChildProfile child, int minutes) => _save(
        child.copyWith(dailyGoal: minutes),
        () => _repository.setDailyGoal(child.id, minutes),
      );

  Future<void> setAppLimit(ChildProfile child, String appId, int? minutes) => _save(
        child.withAppLimit(appId, minutes),
        () => _repository.setAppLimit(child.id, appId, minutes),
      );

  Future<void> saveSchedules(ChildProfile child, List<Schedule> schedules) => _save(
        child.copyWith(schedules: schedules),
        () => _repository.saveSchedules(child.id, schedules),
      );

  Future<void> setAlertsEnabled(ChildProfile child, bool enabled) => _save(
        child.copyWith(alertsEnabled: enabled),
        () => _repository.setAlertsEnabled(child.id, enabled),
      );

  Future<void> removeChild(String id) async {
    await _repository.removeChild(id);
    await _reload();
  }

  /// Issues a fresh pairing code (e.g. the last one expired).
  Future<void> regeneratePairingCode(String id) async {
    await _repository.regeneratePairingCode(id);
    await _reload();
  }

  /// Signs the child's device out and issues a new code to link again.
  Future<void> signChildOut(String id) async {
    await _repository.unlinkDevice(id);
    await _repository.regeneratePairingCode(id);
    await _reload();
  }

  Future<void> _save(ChildProfile updated, Future<void> Function() persist) async {
    emit(state.copyWith(
      children: [for (final c in state.children) c.id == updated.id ? updated : c],
    ));
    try {
      await persist();
    } catch (_) {
      // Show what is really saved.
      await _reload().catchError((Object _) {});
      rethrow;
    }
  }

  Future<void> _reload() async {
    final children = await _repository.fetchChildren(_parentEmail);
    final statuses = <String, ChildStatus>{
      for (final child in children) child.id: await _repository.fetchStatus(child),
    };
    if (isClosed) return;
    final ids = {for (final child in children) child.id};
    emit(FamilyState(
      children: children,
      statuses: statuses,
      // Keep app lists only for children that still exist (and this parent's).
      childApps: {
        for (final entry in state.childApps.entries)
          if (ids.contains(entry.key)) entry.key: entry.value,
      },
    ));
  }
}
