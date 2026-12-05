part of 'screen_time_cubit.dart';

/// Usage numbers and the personal rules (limits, goal, schedules).
class ScreenTimeState extends Equatable {
  const ScreenTimeState({
    this.apps = const [],
    this.dailyGoal = 0,
    this.schedules = const [],
    this.weeklyActivity,
    this.usageAccessGranted = true,
    this.overlayAccessGranted = true,
  });

  final List<TrackedApp> apps;

  /// Daily screen-time goal in minutes. `0` means unlimited.
  final int dailyGoal;
  final List<Schedule> schedules;
  final WeeklyActivity? weeklyActivity;

  /// False when Android hasn't given Screenora usage access, so minutes show as 0.
  final bool usageAccessGranted;

  /// False when Screenora may not draw over other apps, so limits can't block anything.
  final bool overlayAccessGranted;

  ScreenTimeState copyWith({
    List<TrackedApp>? apps,
    int? dailyGoal,
    List<Schedule>? schedules,
    WeeklyActivity? weeklyActivity,
    bool? usageAccessGranted,
    bool? overlayAccessGranted,
  }) {
    return ScreenTimeState(
      apps: apps ?? this.apps,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      schedules: schedules ?? this.schedules,
      weeklyActivity: weeklyActivity ?? this.weeklyActivity,
      usageAccessGranted: usageAccessGranted ?? this.usageAccessGranted,
      overlayAccessGranted: overlayAccessGranted ?? this.overlayAccessGranted,
    );
  }

  @override
  List<Object?> get props => [
        apps,
        dailyGoal,
        schedules,
        weeklyActivity,
        usageAccessGranted,
        overlayAccessGranted,
      ];
}
