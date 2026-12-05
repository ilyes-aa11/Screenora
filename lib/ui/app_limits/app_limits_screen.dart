import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/toast.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/navigation_controller.dart';
import '../../state/screen_time_controller.dart';
import '../widgets/page_intro.dart';
import 'widgets/app_limits_view.dart';

class AppLimitsScreen extends StatelessWidget {
  const AppLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = ActiveProfile.watch(context);
    final navigation = context.watch<NavigationController>();
    final screenTime = context.read<ScreenTimeController>();
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        PageIntro(
          eyebrow: l.appLimitsEyebrow,
          title: l.tabAppLimits,
          description: profile.isChild ? l.commonParentManages : l.appLimitsDescription,
        ),
        AppLimitsView(
          // A new edit request (e.g. from a notification) rebuilds the view
          // so it opens that app's editor.
          key: ValueKey(navigation.editRequest),
          apps: profile.ruleApps,
          totalMinutes: profile.totalMinutes,
          dailyGoal: profile.dailyGoal,
          focusBlockedApps: profile.focusBlockedApps,
          initialEditApp: profile.canEdit ? navigation.appToEdit : null,
          onGoalChanged: profile.canEdit ? screenTime.setDailyGoal : null,
          onLimitChanged: profile.canEdit
              ? (app, limit) {
                  screenTime.setAppLimit(app, limit);
                  Toast.show(limitSavedMessage(app.name, limit));
                }
              : null,
        ),
      ],
    );
  }
}

/// Confirmation text after a limit changes.
String limitSavedMessage(String appName, int? limit) {
  final l = L10n.current;
  if (limit == null) return l.limitRuleRemoved(appName);
  if (limit == 0) return l.limitBlocked(appName);
  return l.limitSaved(appName);
}
