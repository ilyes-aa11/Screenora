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
/// [code] is the pairing code the child enters (or scans) to link a device.
class ChildProfile {
  const ChildProfile({
    required this.code,
    required this.name,
    required this.parentEmail,
    this.dailyGoal = 180,
    this.limits = const {},
    this.schedules = const [],
    this.alertsEnabled = false,
    this.linked = false,
    this.isSample = false,
  });

  final String code;
  final String name;
  final String parentEmail;

  /// Daily screen-time goal in minutes. `0` means unlimited.
  final int dailyGoal;

  /// App name → limit in minutes (`0` = blocked). Apps not listed have no rule.
  final Map<String, int> limits;
  final List<Schedule> schedules;

  /// Alert the parent when the child's device disconnects.
  final bool alertsEnabled;

  /// Whether a device has been paired with this profile.
  final bool linked;

  /// True for the example profile created when family mode is first enabled.
  final bool isSample;

  ChildProfile copyWith({
    String? code,
    String? name,
    String? parentEmail,
    int? dailyGoal,
    Map<String, int>? limits,
    List<Schedule>? schedules,
    bool? alertsEnabled,
    bool? linked,
    bool? isSample,
  }) {
    return ChildProfile(
      code: code ?? this.code,
      name: name ?? this.name,
      parentEmail: parentEmail ?? this.parentEmail,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      limits: limits ?? this.limits,
      schedules: schedules ?? this.schedules,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      linked: linked ?? this.linked,
      isSample: isSample ?? this.isSample,
    );
  }

  /// Returns a copy with the rule for [appName] set, or removed when null.
  ChildProfile withAppLimit(String appName, int? limit) {
    final next = Map<String, int>.of(limits);
    if (limit == null) {
      next.remove(appName);
    } else {
      next[appName] = limit;
    }
    return copyWith(limits: next);
  }

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      code: json['code'] as String,
      name: json['name'] as String,
      parentEmail: json['parentEmail'] as String,
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 180,
      limits: (json['limits'] as Map<String, dynamic>? ?? const {})
          .map((key, value) => MapEntry(key, (value as num).toInt())),
      schedules: (json['schedules'] as List<dynamic>? ?? const [])
          .map((e) => Schedule.fromJson(e as Map<String, dynamic>))
          .toList(),
      alertsEnabled: json['alertsEnabled'] as bool? ?? false,
      linked: json['linked'] as bool? ?? false,
      isSample: json['isSample'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'parentEmail': parentEmail,
        'dailyGoal': dailyGoal,
        'limits': limits,
        'schedules': schedules.map((s) => s.toJson()).toList(),
        'alertsEnabled': alertsEnabled,
        'linked': linked,
        'isSample': isSample,
      };
}
