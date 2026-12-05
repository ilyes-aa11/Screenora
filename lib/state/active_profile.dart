import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local/demo_data.dart';
import '../data/models/child_profile.dart';
import '../data/models/schedule.dart';
import '../data/models/tracked_app.dart';
import '../l10n/l10n.dart';
import 'family/family_cubit.dart';
import 'screen_time/screen_time_cubit.dart';
import 'session/session_cubit.dart';
import 'settings/settings_cubit.dart';

/// What the current user should see, combined from several cubits.
///
/// A parent sees and edits their own rules. A child device sees the rules
/// its parent set, read-only. Screens call [ActiveProfile.watch] instead of
/// repeating this logic.
class ActiveProfile {
  const ActiveProfile({
    required this.name,
    required this.isChild,
    required this.familyEnabled,
    required this.apps,
    required this.schedules,
    required this.dailyGoal,
    this.pairedChild,
  });

  final String name;

  /// True on a child device: everything is read-only.
  final bool isChild;
  final bool familyEnabled;

  /// Apps with the limits that apply to this user (a child's parent-set limits).
  final List<TrackedApp> apps;
  final List<Schedule> schedules;
  final int dailyGoal;

  final ChildProfile? pairedChild;

  bool get canEdit => !isChild;

  int get totalMinutes => apps.fold<int>(0, (sum, app) => sum + app.minutesUsed);

  /// The schedule featured on the overview and in reminders.
  Schedule? get featuredSchedule => schedules.isEmpty ? null : schedules.first;

  String get accountLabel {
    final l = L10n.current;
    if (isChild) return l.accountChild;
    return familyEnabled ? l.accountFamily : l.accountPersonal;
  }

  static ActiveProfile watch(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final screenTime = context.watch<ScreenTimeCubit>().state;
    final family = context.watch<FamilyCubit>().state;
    final settings = context.watch<SettingsCubit>().state;

    final child = session.isChild ? family.pairedChild : null;
    if (child != null) {
      return ActiveProfile(
        name: child.name,
        isChild: true,
        familyEnabled: false,
        apps: [for (final app in screenTime.apps) app.withLimit(child.limits[app.name])],
        schedules: child.schedules,
        dailyGoal: child.dailyGoal,
        pairedChild: child,
      );
    }

    return ActiveProfile(
      name: session.personal?.name ?? DemoData.defaultUserName,
      isChild: false,
      familyEnabled: settings.familyEnabled,
      apps: screenTime.apps,
      schedules: screenTime.schedules,
      dailyGoal: screenTime.dailyGoal,
    );
  }
}
