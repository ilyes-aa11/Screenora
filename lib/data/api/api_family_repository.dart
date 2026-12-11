import 'dart:async';

import 'package:http/http.dart' as http;

import '../local/local_store.dart';
import '../models/child_profile.dart';
import '../models/schedule.dart';
import '../models/session.dart';
import '../models/tracked_app.dart';
import '../repositories/family_repository.dart';
import '../services/push_service.dart';
import 'api_client.dart';

/// Child profiles on the Screenora server (`/child`, `/…/parental`).
///
/// Parent calls need an account token with `mode: parental` (family mode on).
/// A child device uses its device token. Device alerts aren't on the server
/// yet, so that switch stays on this phone.
///
/// Changes reach the other phone as push messages ([PushService]): a child
/// phone applies new rules natively, even while Screenora is closed.
class ApiFamilyRepository implements FamilyRepository {
  ApiFamilyRepository(this._api, this._store, {PushService push = const PushService()}) : _push = push;

  /// A phone that checked in this recently counts as active. A child phone
  /// checks in when the app is used, and natively at most every 15 minutes
  /// while its screen is on.
  static const activeWindow = Duration(minutes: 20);

  final ApiClient _api;
  final LocalStore _store;
  final PushService _push;

  /// Session token and push token last registered, to skip registering again.
  String? _registeredPush;

  /// Last installed-app list sent by this child device, to skip resending it,
  /// and the device token it was sent with. A re-link gets a new device on the
  /// server with no apps, so a new token always resends the list.
  String? _reportedApps;
  String? _reportedFor;

  @override
  Future<List<ChildProfile>> fetchChildren(String parentEmail) async {
    final response = await _api.get('/child/profiles');
    _check(response, 200);
    final alerts = _alerts();
    return [
      for (final item in ApiClient.decode(response)['profiles'] as List<dynamic>)
        _profileFrom(item as Map<String, dynamic>, parentEmail, alerts),
    ];
  }

  @override
  Future<ChildProfile?> fetchForChild(ChildSession session) async {
    try {
      final me = await _api.get('/child/device/me');
      // 401/403: the token was revoked (unlinked or re-linked elsewhere).
      if (me.statusCode == 401 || me.statusCode == 403) {
        _reportedApps = _reportedFor = _registeredPush = null;
        await _store.remove(StorageKeys.pairedChild);
        return null;
      }
      _check(me, 200);
      final rules = await _api.get('/child/device/rules');
      _check(rules, 200);

      final identity = ApiClient.decode(me);
      final child = _profileFrom(
        {
          ...ApiClient.decode(rules),
          'profileId': session.profileId,
          'childName': identity['childName'],
          'linked': true,
        },
        identity['parentEmail'] as String? ?? '',
        const {},
      );
      await _store.write(StorageKeys.pairedChild, child.toJson());
      // Lets the native side fetch new rules itself when a push arrives while
      // the app is closed.
      final token = session.token;
      if (token != null) await _push.setRemoteRulesSource(_api.baseUrl, token);
      return child;
    } on Object catch (error) {
      // Offline: keep enforcing the last rules we got.
      if (!ApiClient.isNetworkError(error)) rethrow;
      final cached = _store.read<ChildProfile?>(
        StorageKeys.pairedChild,
        (json) => ChildProfile.fromJson(json! as Map<String, dynamic>),
      );
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<List<TrackedApp>?> fetchChildApps(ChildProfile child) async {
    if (!child.linked) return const [];
    final response = await _api.get('/child/profile/${child.id}/packages');
    _check(response, 200);
    return [
      for (final item in ApiClient.decode(response)['packages'] as List<dynamic>)
        TrackedApp(
          name: (item as Map<String, dynamic>)['appLabel'] as String,
          appId: item['packageName'] as String,
          category: 'Other',
        ),
    ];
  }

  @override
  Future<ChildProfile> addChild({required String parentEmail, required String name}) async {
    final created = await _api.post('/child/profile', {'childName': name});
    _check(created, 201);
    final id = '${ApiClient.decode(created)['childProfileId']}';
    // Hand the parent a code straight away; it can be renewed from the card.
    await regeneratePairingCode(id);
    return (await fetchChildren(parentEmail)).firstWhere((child) => child.id == id);
  }

  @override
  Future<void> setDailyGoal(String childId, int minutes) async {
    _check(await _api.put('/screen_limit/parental/$childId', {'limit': minutes}), 200);
  }

  @override
  Future<void> setAppLimit(String childId, String appId, int? minutes) async {
    final path = '/app_limit/parental/$childId/${Uri.encodeComponent(appId)}';
    final response = minutes == null ? await _api.delete(path) : await _api.put(path, {'limit': minutes});
    _check(response, 200);
  }

  @override
  Future<void> saveSchedules(String childId, List<Schedule> schedules) async {
    final response = await _api.put('/scheduled_window/parental/$childId', {
      'schedules': [for (final schedule in schedules) schedule.toJson()],
    });
    _check(response, 200);
  }

  @override
  Future<void> setAlertsEnabled(String childId, bool enabled) {
    final alerts = _alerts();
    if (enabled) {
      alerts[childId] = true;
    } else {
      alerts.remove(childId);
    }
    return _store.write(StorageKeys.childAlerts, alerts);
  }

  @override
  Future<void> removeChild(String childId) async {
    _check(await _api.delete('/child/profile/$childId'), 200);
    await setAlertsEnabled(childId, false);
  }

  @override
  Future<void> regeneratePairingCode(String childId) async {
    _check(await _api.post('/child/profile/$childId/pairing-code'), 201);
  }

  @override
  Future<void> unlinkDevice(String childId) async {
    _check(await _api.delete('/child/profile/$childId/device'), 200);
  }

  @override
  Future<ChildStatus> fetchStatus(ChildProfile child) async {
    if (!child.linked) return ChildStatus.disconnected;
    final seen = child.lastSeenAt;
    if (seen != null && DateTime.now().difference(seen) < activeWindow) return ChildStatus.active;
    return ChildStatus.idle;
  }

  @override
  Future<void> reportDevice(ChildSession session, List<TrackedApp> installedApps) async {
    // Heartbeat (the server throttles the write).
    _check(await _api.patch('/child/device'), 200);

    final packages = [
      for (final app in installedApps) {'packageName': app.appId, 'appLabel': app.name},
    ]..sort((a, b) => a['packageName']!.compareTo(b['packageName']!));
    final signature = packages.map((p) => '${p['packageName']}=${p['appLabel']}').join('\n');
    if (packages.isEmpty || (signature == _reportedApps && session.token == _reportedFor)) return;

    _check(await _api.put('/child/device/packages', {'packages': packages}), 200);
    _reportedApps = signature;
    _reportedFor = session.token;
  }

  @override
  Future<void> removeAllForParent(String parentEmail) async {
    // Deleting the account on the server cascades to its child profiles.
    await _store.remove(StorageKeys.childAlerts);
  }

  @override
  Stream<void> get remoteChanges => _push.events.map((_) {});

  @override
  Future<void> registerPushToken(Session session) async {
    final sessionToken = _sessionToken(session);
    if (sessionToken == null) return;
    final pushToken = await _push.getToken();
    if (pushToken == null) return;
    final key = '$sessionToken|$pushToken';
    if (key == _registeredPush) return;

    final path = session is ChildSession ? '/child/device/push-token' : '/account/push-token';
    _check(await _api.put(path, {'token': pushToken}), 200);
    _registeredPush = key;
  }

  @override
  Future<void> unregisterPushToken(Session session) async {
    _registeredPush = null;
    // A child phone stays registered: it can't sign itself out on the server.
    if (session is! PersonalSession || session.token == null) return;
    final pushToken = await _push.getToken();
    if (pushToken == null) return;
    _check(await _api.delete('/account/push-token', {'token': pushToken}), 200);
  }

  static String? _sessionToken(Session session) => switch (session) {
        PersonalSession(:final token) => token,
        ChildSession(:final token) => token,
      };

  /// A server profile (from `/child/profiles`, or a child's own rules) as a [ChildProfile].
  static ChildProfile _profileFrom(
    Map<String, dynamic> json,
    String parentEmail,
    Map<String, bool> alerts,
  ) {
    final id = '${json['profileId']}';
    return ChildProfile.fromJson({
      'id': id,
      'name': json['childName'] as String? ?? '',
      'parentEmail': parentEmail,
      'pairingCode': json['pairingCode'],
      'pairingExpiresAt': json['pairingExpiresAt'],
      'dailyGoal': json['dailyGoal'] ?? 0,
      'limits': json['limits'] ?? const <String, int>{},
      'schedules': json['schedules'] ?? const <Object>[],
      'alertsEnabled': alerts[id] ?? false,
      'linked': json['linked'] ?? false,
      'deviceName': json['deviceName'],
      'lastSeenAt': json['lastSeenAt'],
    });
  }

  Map<String, bool> _alerts() {
    return _store.read<Map<String, bool>>(
          StorageKeys.childAlerts,
          (json) => (json! as Map<String, dynamic>).cast<String, bool>(),
        ) ??
        <String, bool>{};
  }

  static void _check(http.Response response, int expected) {
    if (response.statusCode != expected) throw ApiClient.errorFrom(response);
  }
}
