import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/toast.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/navigation/navigation_cubit.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../widgets/page_intro.dart';
import 'widgets/app_limits_view.dart';
import '../home/home_refresh.dart';
import '../widgets/refreshable.dart';

class AppLimitsScreen extends StatelessWidget {
  const AppLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = ActiveProfile.watch(context);
    final navigation = context.watch<NavigationCubit>().state;
    final screenTime = context.read<ScreenTimeCubit>();
    final l = context.l10n;

    return Refreshable(
      onRefresh: () => HomeRefresh.run(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          PageIntro(
            eyebrow: l.appLimitsEyebrow,
            title: l.tabAppLimits,
            description: profile.isChild
                ? l.commonParentManages
                : l.appLimitsDescription,
          ),
          AppLimitsView(
            // A new edit request (e.g. from a notification) rebuilds the view
            // so it opens that app's editor.
            key: ValueKey(navigation.editRequest),
            apps: profile.apps,
            totalMinutes: profile.totalMinutes,
            dailyGoal: profile.dailyGoal,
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
      ),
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
