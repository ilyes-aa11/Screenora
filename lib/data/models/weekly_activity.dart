/// Daily screen-time totals for the current and previous week.
///
/// Each list has 7 entries, Monday first. `null` means no data yet
/// (e.g. days later this week).
class WeeklyActivity {
  const WeeklyActivity({
    required this.weekStart,
    required this.currentWeek,
    required this.previousWeek,
  });

  /// Monday of the current week.
  final DateTime weekStart;
  final List<int?> currentWeek;
  final List<int?> previousWeek;

  /// Returns the current week with today's slot replaced by [todayMinutes].
  List<int?> currentWeekWithToday(int todayMinutes, DateTime today) {
    final index = today.weekday - 1;
    return [
      for (var i = 0; i < 7; i++) i == index ? todayMinutes : currentWeek[i],
    ];
  }

  /// Total for the day before [today], used for the "vs yesterday" trend.
  int? yesterday(DateTime today) {
    final index = today.weekday - 1;
    return index == 0 ? previousWeek[6] : currentWeek[index - 1];
  }

  factory WeeklyActivity.fromJson(Map<String, dynamic> json) {
    List<int?> days(Object? value) =>
        (value as List<dynamic>).map((e) => (e as num?)?.toInt()).toList();
    return WeeklyActivity(
      weekStart: DateTime.parse(json['weekStart'] as String),
      currentWeek: days(json['currentWeek']),
      previousWeek: days(json['previousWeek']),
    );
  }

  Map<String, dynamic> toJson() => {
        'weekStart': weekStart.toIso8601String(),
        'currentWeek': currentWeek,
        'previousWeek': previousWeek,
      };
}
