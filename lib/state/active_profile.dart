import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/local/demo_data.dart';
import '../data/models/child_profile.dart';
import '../data/models/schedule.dart';
import '../data/models/tracked_app.dart';
import '../l10n/l10n.dart';
import 'family_controller.dart';
import 'focus_timer_controller.dart';
import 'screen_time_controller.dart';
import 'session_controller.dart';
import 'settings_controller.dart';

/// What the current user should see, combined from several controllers.
///
/// A parent sees and edits their own rules. A child device sees the rules
/// its parent set, read-only. Screens call [ActiveProfile.watch] instead of
/// repeating this logic.
class ActiveProfile {
  const ActiveProfile({
    required this.name,
    required this.isChild,
    required this.familyEnabled,
    required this.ruleApps,
    required this.apps,
    required this.schedules,
    required this.dailyGoal,
    required this.focusBlockedApps,
    this.pairedChild,
  });

  final String name;

  /// True on a child device: everything is read-only.
  final bool isChild;
  final bool familyEnabled;

  /// Apps with their saved limits.
  final List<TrackedApp> ruleApps;

  /// Apps as they apply right now (focus-blocked apps show as blocked).
  final List<TrackedApp> apps;
  final List<Schedule> schedules;
  final int dailyGoal;

  /// Apps blocked by the running focus session (empty when none is running).
  final List<String> focusBlockedApps;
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
    final session = context.watch<SessionController>();
    final screenTime = context.watch<ScreenTimeController>();
    final family = context.watch<FamilyController>();
    final settings = context.watch<SettingsController>();
    final focusRunning = context.select<FocusTimerController, bool>((t) => t.isRunning);

    final child = session.isChild ? family.pairedChild : null;
    if (child != null) {
      final ruleApps = [
        for (final app in screenTime.apps) app.withLimit(child.limits[app.name]),
      ];
      return ActiveProfile(
        name: child.name,
        isChild: true,
        familyEnabled: false,
        ruleApps: ruleApps,
        apps: ruleApps,
        schedules: child.schedules,
        dailyGoal: child.dailyGoal,
        focusBlockedApps: const [],
        pairedChild: child,
      );
    }

    final blocked = focusRunning ? screenTime.focusSettings.blockedApps : const <String>[];
    return ActiveProfile(
      name: session.personal?.name ?? DemoData.defaultUserName,
      isChild: false,
      familyEnabled: settings.familyEnabled,
      ruleApps: screenTime.apps,
      apps: [
        for (final app in screenTime.apps) blocked.contains(app.name) ? app.withLimit(0) : app,
      ],
      schedules: screenTime.schedules,
      dailyGoal: screenTime.dailyGoal,
      focusBlockedApps: blocked,
    );
  }
}
