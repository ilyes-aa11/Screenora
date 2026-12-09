import '../../l10n/l10n.dart';
import 'schedule.dart';

/// Connection state of a child's device, as seen by the parent.
enum ChildStatus {
  active,
  idle,
  disconnected;

  /// The status in the current language.
  String get label {
    final l = L10n.current;
    return switch (this) {
      ChildStatus.active => l.childStatusActive,
      ChildStatus.idle => l.childStatusIdle,
      ChildStatus.disconnected => l.childStatusDisconnected,
    };
  }
}

/// A child profile managed by a parent account.
///
/// [id] identifies the child for good (the server's profile id). The
/// [pairingCode] is only how a device gets linked: with a backend it is
/// single-use and expires at [pairingExpiresAt]; offline it never
/// expires and equals [id].
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.parentEmail,
    this.pairingCode,
    this.pairingExpiresAt,
    this.dailyGoal = 180,
    this.limits = const {},
    this.schedules = const [],
    this.alertsEnabled = false,
    this.linked = false,
    this.deviceName,
    this.lastSeenAt,
  });

  final String id;
  final String name;
  final String parentEmail;

  /// The code the child enters (or scans) to link a device; `null` when none is pending.
  final String? pairingCode;

  /// When [pairingCode] stops working; `null` means it doesn't expire.
  final DateTime? pairingExpiresAt;

  /// Daily screen-time goal in minutes. `0` means unlimited.
  final int dailyGoal;

  /// App package id → limit in minutes (`0` = blocked). Apps not listed have no rule.
  final Map<String, int> limits;
  final List<Schedule> schedules;

  /// Alert the parent when the child's device disconnects.
  final bool alertsEnabled;

  /// Whether a device has been paired with this profile.
  final bool linked;

  /// Name of the linked phone, when the server knows it.
  final String? deviceName;

  /// Last time the linked phone checked in, when the server knows it.
  final DateTime? lastSeenAt;

  /// Whether [pairingCode] can still be used to link a device.
  bool hasLivePairingCode([DateTime? now]) {
    final expires = pairingExpiresAt;
    return pairingCode != null && (expires == null || expires.isAfter(now ?? DateTime.now()));
  }

  /// Nullable fields take a function so they can be cleared: `pairingCode: () => null`.
  ChildProfile copyWith({
    String? name,
    String? parentEmail,
    String? Function()? pairingCode,
    DateTime? Function()? pairingExpiresAt,
    int? dailyGoal,
    Map<String, int>? limits,
    List<Schedule>? schedules,
    bool? alertsEnabled,
    bool? linked,
    String? Function()? deviceName,
    DateTime? Function()? lastSeenAt,
  }) {
    return ChildProfile(
      id: id,
      name: name ?? this.name,
      parentEmail: parentEmail ?? this.parentEmail,
      pairingCode: pairingCode != null ? pairingCode() : this.pairingCode,
      pairingExpiresAt: pairingExpiresAt != null ? pairingExpiresAt() : this.pairingExpiresAt,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      limits: limits ?? this.limits,
      schedules: schedules ?? this.schedules,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      linked: linked ?? this.linked,
      deviceName: deviceName != null ? deviceName() : this.deviceName,
      lastSeenAt: lastSeenAt != null ? lastSeenAt() : this.lastSeenAt,
    );
  }

  /// Returns a copy with the rule for [appId] set, or removed when null.
  ChildProfile withAppLimit(String appId, int? limit) {
    final next = Map<String, int>.of(limits);
    if (limit == null) {
      next.remove(appId);
    } else {
      next[appId] = limit;
    }
    return copyWith(limits: next);
  }

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    // Profiles saved before ids existed only have `code`, used as both.
    final legacyCode = json['code'] as String?;
    return ChildProfile(
      id: json['id'] as String? ?? legacyCode!,
      name: json['name'] as String,
      parentEmail: json['parentEmail'] as String,
      pairingCode: json.containsKey('pairingCode') ? json['pairingCode'] as String? : legacyCode,
      pairingExpiresAt: _date(json['pairingExpiresAt']),
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 180,
      limits: (json['limits'] as Map<String, dynamic>? ?? const {})
          .map((key, value) => MapEntry(key, (value as num).toInt())),
      schedules: (json['schedules'] as List<dynamic>? ?? const [])
          .map((e) => Schedule.fromJson(e as Map<String, dynamic>))
          .toList(),
      alertsEnabled: json['alertsEnabled'] as bool? ?? false,
      linked: json['linked'] as bool? ?? false,
      deviceName: json['deviceName'] as String?,
      lastSeenAt: _date(json['lastSeenAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parentEmail': parentEmail,
        'pairingCode': pairingCode,
        'pairingExpiresAt': pairingExpiresAt?.toUtc().toIso8601String(),
        'dailyGoal': dailyGoal,
        'limits': limits,
        'schedules': schedules.map((s) => s.toJson()).toList(),
        'alertsEnabled': alertsEnabled,
        'linked': linked,
        'deviceName': deviceName,
        'lastSeenAt': lastSeenAt?.toUtc().toIso8601String(),
      };

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}
