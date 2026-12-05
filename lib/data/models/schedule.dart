import '../../core/utils/formatters.dart';
import '../../l10n/l10n.dart';

/// A recurring block of time away from the screen (e.g. "Evening wind-down").
///
/// Times are stored as minutes since midnight. [weekdays] uses
/// 0 = Monday … 6 = Sunday. A schedule may run past midnight
/// (start 22:00, end 07:00).
class Schedule {
  const Schedule({
    required this.id,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
    this.apps = const [],
    this.enabled = true,
  });

  final String id;
  final String name;
  final int startMinutes;
  final int endMinutes;
  final List<int> weekdays;
  final List<String> apps;
  final bool enabled;

  /// `10:00 PM – 7:00 AM`
  String get timeLabel =>
      '${Formatters.clockTime(startMinutes)} – ${Formatters.clockTime(endMinutes)}';

  /// `Every day`, `Mon – Fri`, `Sat – Sun` or `Mon, Wed, Fri`.
  String get daysLabel {
    final sorted = [...weekdays]..sort();
    final l = L10n.current;
    if (sorted.isEmpty) return l.daysNone;
    if (sorted.length == 7) return l.daysEveryDay;
    if (_sameDays(sorted, const [0, 1, 2, 3, 4])) return l.daysWeekdays;
    if (_sameDays(sorted, const [5, 6])) return l.daysWeekend;
    // Arabic uses its own comma.
    final separator = l.localeName == 'ar' ? '، ' : ', ';
    return sorted.map(Formatters.weekdayShort).join(separator);
  }

  bool get isActive => enabled && weekdays.isNotEmpty;

  Schedule copyWith({
    String? name,
    int? startMinutes,
    int? endMinutes,
    List<int>? weekdays,
    List<String>? apps,
    bool? enabled,
  }) {
    return Schedule(
      id: id,
      name: name ?? this.name,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      weekdays: weekdays ?? this.weekdays,
      apps: apps ?? this.apps,
      enabled: enabled ?? this.enabled,
    );
  }

  /// Returns a copy with [day] switched on or off.
  Schedule toggleDay(int day) {
    final next = weekdays.contains(day)
        ? weekdays.where((d) => d != day).toList()
        : [...weekdays, day];
    return copyWith(weekdays: next..sort());
  }

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as String,
      name: json['name'] as String,
      startMinutes: _parseTime(json['start'] as String),
      endMinutes: _parseTime(json['end'] as String),
      weekdays: (json['weekdays'] as List<dynamic>).map((e) => (e as num).toInt()).toList(),
      apps: (json['apps'] as List<dynamic>? ?? const []).cast<String>(),
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'start': _formatTime(startMinutes),
        'end': _formatTime(endMinutes),
        'weekdays': weekdays,
        'apps': apps,
        'enabled': enabled,
      };

  /// Creates a reasonably unique id for a new schedule.
  static String newId() => 'sch_${DateTime.now().microsecondsSinceEpoch}';

  static bool _sameDays(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// `"22:30"` → `1350`.
  static int _parseTime(String value) {
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// `1350` → `"22:30"`.
  static String _formatTime(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
