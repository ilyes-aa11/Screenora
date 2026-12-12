import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../local/local_screen_time_repository.dart';
import '../local/local_store.dart';
import '../models/schedule.dart';
import '../models/session.dart';
import '../models/tracked_app.dart';
import '../models/weekly_activity.dart';
import '../repositories/screen_time_repository.dart';
import 'api_client.dart';

/// Personal screen time with the rules backed up to the Screenora server
/// (`/app_limit/personal`, `/screen_limit/personal`,
/// `/scheduled_window/personal`, `GET /account/rules`).
///
/// Everything about the device (installed apps, usage, permissions, the
/// native blocker, weekly activity) is passed straight to [LocalScreenTimeRepository].
/// The rules are always saved on this phone first, so the blocker keeps
/// working offline, then sent to the server. Changes the server didn't get
/// are marked in [StorageKeys.rulesSync] and sent on the next sync.
///
/// A sync runs once per sign-in: it pushes waiting changes, or else replaces
/// the local rules with the server's. If the server can't be reached, the
/// local rules are used. Child devices never sync here; their rules come from
/// the parent through the family repository.
class SyncedScreenTimeRepository implements ScreenTimeRepository {
  SyncedScreenTimeRepository(this._local, this._api, this._store);

  static const _clean = 'clean';
  static const _dirty = 'dirty';

  final LocalScreenTimeRepository _local;
  final ApiClient _api;
  final LocalStore _store;

  /// The running or finished sync, and the user and token it was for. A new
  /// token (a new sign-in) syncs again.
  Future<void>? _sync;
  String? _syncedFor;

  // --- Device: always local -------------------------------------------------

  @override
  Future<bool> hasUsageAccess() => _local.hasUsageAccess();

  @override
  Future<void> openUsageAccessSettings() => _local.openUsageAccessSettings();

  @override
  Future<bool> hasOverlayAccess() => _local.hasOverlayAccess();

  @override
  Future<void> openOverlaySettings() => _local.openOverlaySettings();

  @override
  Future<void> applyBlockingRules(
    Map<String, int> limits,
    int dailyGoal,
    List<Schedule> schedules,
  ) =>
      _local.applyBlockingRules(limits, dailyGoal, schedules);

  @override
  Future<void> stopBlocking() => _local.stopBlocking();

  @override
  Future<WeeklyActivity> fetchWeeklyActivity(String userId) => _local.fetchWeeklyActivity(userId);

  // --- Rules: local first, synced with the server ---------------------------

  @override
  Future<List<TrackedApp>> fetchApps(String userId) async {
    await _ensureSynced(userId);
    return _local.fetchApps(userId);
  }

  @override
  Future<int> fetchDailyGoal(String userId) async {
    await _ensureSynced(userId);
    return _local.fetchDailyGoal(userId);
  }

  @override
  Future<List<Schedule>> fetchSchedules(String userId) async {
    await _ensureSynced(userId);
    return _local.fetchSchedules(userId);
  }

  @override
  Future<void> saveAppLimit(String userId, String appId, int? limit) async {
    await _local.saveAppLimit(userId, appId, limit);
    final path = '/app_limit/personal/${Uri.encodeComponent(appId)}';
    await _push(userId, () => limit == null ? _api.delete(path) : _api.put(path, {'limit': limit}));
  }

  @override
  Future<void> saveDailyGoal(String userId, int minutes) async {
    await _local.saveDailyGoal(userId, minutes);
    await _push(userId, () => _api.put('/screen_limit/personal', {'limit': minutes}));
  }

  @override
  Future<void> saveSchedules(String userId, List<Schedule> schedules) async {
    await _local.saveSchedules(userId, schedules);
    await _push(userId, () => _putSchedules(schedules));
  }

  @override
  Future<void> clear(String userId) async {
    if (_syncedFor?.startsWith('$userId|') ?? false) _sync = _syncedFor = null;
    await _store.remove(StorageKeys.rulesSync(userId));
    await _local.clear(userId);
  }

  /// Sends one change. If it fails, or this phone hasn't synced yet (so the
  /// server may lack other rules), the rules are marked as waiting and the
  /// next sync sends them all.
  Future<void> _push(String userId, Future<http.Response> Function() send) async {
    if (_tokenFor(userId) == null) return;
    // Don't let a sync that's still pulling overwrite this change.
    await _sync;
    var sent = false;
    try {
      _check(await send());
      sent = true;
    } catch (error) {
      debugPrint('Rule sync failed, will retry: $error');
    }
    if (!sent || _syncState(userId) != _clean) await _setSyncState(userId, _dirty);
  }

  /// Starts the sync for this sign-in, or joins the one already running.
  Future<void> _ensureSynced(String userId) {
    final token = _tokenFor(userId);
    if (token == null) return Future.value();
    final key = '$userId|$token';
    if (_syncedFor != key || _sync == null) {
      _syncedFor = key;
      _sync = _syncNow(userId);
    }
    return _sync!;
  }

  Future<void> _syncNow(String userId) async {
    try {
      final response = await _api.get('/account/rules');
      _check(response);
      final remote = ApiClient.decode(response);
      final remoteGoal = (remote['dailyGoal'] as num? ?? 0).toInt();
      final remoteLimits = {
        for (final entry in (remote['limits'] as Map<String, dynamic>? ?? const {}).entries)
          entry.key: (entry.value as num).toInt(),
      };
      final remoteSchedules = remote['schedules'] as List<dynamic>? ?? const [];

      final state = _syncState(userId);
      final serverEmpty = remoteGoal == 0 && remoteLimits.isEmpty && remoteSchedules.isEmpty;
      // Waiting changes, or a first sync where only this phone has rules
      // (e.g. set before the account was backed up): this phone wins.
      if (state == _dirty || (state == null && serverEmpty)) {
        await _pushAll(userId, remoteGoal, remoteLimits);
      } else {
        await _pullAll(userId, remoteGoal, remoteLimits, remoteSchedules);
      }
      await _setSyncState(userId, _clean);
    } catch (error) {
      // Offline or a server error: keep using the rules on this phone.
      debugPrint('Rule sync failed, using local rules: $error');
      _sync = null; // try again on the next read
    }
  }

  /// Makes the server match this phone, sending only what differs.
  Future<void> _pushAll(String userId, int remoteGoal, Map<String, int> remoteLimits) async {
    final goal = await _local.fetchDailyGoal(userId);
    if (goal != remoteGoal) {
      _check(await _api.put('/screen_limit/personal', {'limit': goal}));
    }
    final limits = await _local.readLimits(userId);
    for (final entry in limits.entries) {
      if (remoteLimits[entry.key] == entry.value) continue;
      _check(await _api.put(
        '/app_limit/personal/${Uri.encodeComponent(entry.key)}',
        {'limit': entry.value},
      ));
    }
    for (final appId in remoteLimits.keys) {
      if (limits.containsKey(appId)) continue;
      _check(await _api.delete('/app_limit/personal/${Uri.encodeComponent(appId)}'));
    }
    _check(await _putSchedules(await _local.fetchSchedules(userId)));
  }

  /// Replaces this phone's rules with the server's.
  Future<void> _pullAll(
    String userId,
    int goal,
    Map<String, int> limits,
    List<dynamic> schedules,
  ) async {
    await _local.saveDailyGoal(userId, goal);
    await _local.writeLimits(userId, limits);
    // The server gives schedules its own ids; keep the local id of the
    // schedule with the same name.
    final localByName = {
      for (final schedule in await _local.fetchSchedules(userId)) schedule.name: schedule,
    };
    await _local.saveSchedules(userId, [
      for (final item in schedules.cast<Map<String, dynamic>>())
        _mergeLocal(Schedule.fromJson(item), localByName[item['name']]),
    ]);
  }

  static Schedule _mergeLocal(Schedule remote, Schedule? local) {
    if (local == null) return remote;
    return Schedule(
      id: local.id,
      name: remote.name,
      startMinutes: remote.startMinutes,
      endMinutes: remote.endMinutes,
      weekdays: remote.weekdays,
      enabled: remote.enabled,
    );
  }

  Future<http.Response> _putSchedules(List<Schedule> schedules) {
    return _api.put('/scheduled_window/personal', {
      'schedules': [
        for (final json in schedules.map((s) => s.toJson()))
          {
            for (final field in const ['name', 'start', 'end', 'weekdays', 'enabled'])
              field: json[field],
          },
      ],
    });
  }

  /// The account token, when [userId] is the adult signed in on this phone.
  String? _tokenFor(String userId) {
    final session = _store.read<Session?>(
      StorageKeys.session,
      (json) => Session.fromJson(json! as Map<String, dynamic>),
    );
    return switch (session) {
      PersonalSession(:final email, :final token) when email == userId => token,
      _ => null,
    };
  }

  String? _syncState(String userId) =>
      _store.read<String>(StorageKeys.rulesSync(userId), (json) => json! as String);

  Future<void> _setSyncState(String userId, String state) =>
      _store.write(StorageKeys.rulesSync(userId), state);

  static void _check(http.Response response) {
    if (response.statusCode != 200) throw ApiClient.errorFrom(response);
  }
}
