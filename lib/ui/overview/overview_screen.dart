import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../widgets/common.dart';
import '../widgets/page_intro.dart';
import 'widgets/schedule_strip.dart';
import 'widgets/screen_time_card.dart';
import 'widgets/top_apps_card.dart';
import 'widgets/permissions_card.dart';
import 'widgets/weekly_activity_card.dart';
import '../home/home_refresh.dart';
import '../widgets/refreshable.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.l10n;
    final profile = ActiveProfile.watch(context);
    final now = DateTime.now();
    final firstName = profile.name.split(' ').first;
    final schedule = profile.featuredSchedule;
    final usageAccessGranted = context.select<ScreenTimeCubit, bool>(
        (cubit) => cubit.state.usageAccessGranted);
    final overlayAccessGranted = context.select<ScreenTimeCubit, bool>(
        (cubit) => cubit.state.overlayAccessGranted);

    return Refreshable(
      onRefresh: () => HomeRefresh.run(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          PageIntro(
            eyebrowIcon: AppIcon.sun,
            eyebrow: profile.isChild
                ? l.overviewHello(profile.name)
                : l.overviewGreeting(Formatters.greeting(now), firstName),
            title: l.overviewTitle,
            description: l.overviewDescription,
            trailing: StatusChip(
              label: Formatters.longDate(now),
              icon: AppIcon.calendar,
              foreground: colors.muted,
              background: colors.paper,
            ),
          ),
          if (!usageAccessGranted || !overlayAccessGranted) ...[
            PermissionsCard(
              usageAccessGranted: usageAccessGranted,
              overlayAccessGranted: overlayAccessGranted,
            ),
            const SizedBox(height: 16),
          ],
          ScreenTimeCard(
              totalMinutes: profile.totalMinutes, dailyGoal: profile.dailyGoal),
          const SizedBox(height: 16),
          WeeklyActivityCard(
              totalMinutes: profile.totalMinutes, dailyGoal: profile.dailyGoal),
          const SizedBox(height: 16),
          TopAppsCard(apps: profile.apps, readOnly: profile.isChild),
          if (schedule != null) ...[
            const SizedBox(height: 16),
            ScheduleStrip(schedule: schedule, readOnly: profile.isChild),
          ],
        ],
      ),
    );
  }
}
