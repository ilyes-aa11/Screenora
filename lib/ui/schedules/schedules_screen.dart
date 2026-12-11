import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../widgets/page_intro.dart';
import 'widgets/schedules_section.dart';
import '../home/home_refresh.dart';
import '../widgets/refreshable.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = ActiveProfile.watch(context);
    final screenTime = context.read<ScreenTimeCubit>();
    final l = context.l10n;

    return Refreshable(
      onRefresh: () => HomeRefresh.run(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          PageIntro(
            eyebrow: l.schedulesEyebrow,
            title: l.tabSchedules,
            description: profile.isChild
                ? l.commonParentManages
                : l.schedulesDescription,
          ),
          SchedulesSection(
            title: l.schedulesYours,
            schedules: profile.schedules,
            apps: profile.apps,
            onChanged: profile.canEdit ? screenTime.saveSchedules : null,
          ),
        ],
      ),
    );
  }
}
