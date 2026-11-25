import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/toast.dart';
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        PageIntro(
          eyebrow: 'Digital boundaries',
          title: 'App limits',
          description: profile.isChild
              ? 'Your parent manages these rules. You can see them here.'
              : 'Set a daily goal for each app and see how much time you’ve used.',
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
              ? (appName, limit) {
                  screenTime.setAppLimit(appName, limit);
                  Toast.show(limitSavedMessage(appName, limit));
                }
              : null,
        ),
      ],
    );
  }
}

/// Confirmation text after a limit changes.
String limitSavedMessage(String appName, int? limit) {
  if (limit == null) return '$appName rule removed.';
  if (limit == 0) return '$appName blocked in this demo.';
  return '$appName limit saved.';
}
