import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/screen_time_controller.dart';
import '../widgets/page_intro.dart';
import 'widgets/schedules_section.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = ActiveProfile.watch(context);
    final screenTime = context.read<ScreenTimeController>();
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        PageIntro(
          eyebrow: l.schedulesEyebrow,
          title: l.tabSchedules,
          description: profile.isChild ? l.commonParentManages : l.schedulesDescription,
        ),
        SchedulesSection(
          title: l.schedulesYours,
          schedules: profile.schedules,
          apps: profile.ruleApps,
          onChanged: profile.canEdit ? screenTime.saveSchedules : null,
        ),
      ],
    );
  }
}
