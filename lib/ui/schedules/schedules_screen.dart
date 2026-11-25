import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        PageIntro(
          eyebrow: 'Time away',
          title: 'Schedules',
          description: profile.isChild
              ? 'Your parent manages these rules. You can see them here.'
              : 'Plan time away from your screen around the rhythm of your day.',
        ),
        SchedulesSection(
          title: 'Your schedules',
          schedules: profile.schedules,
          apps: profile.ruleApps,
          onChanged: profile.canEdit ? screenTime.saveSchedules : null,
        ),
      ],
    );
  }
}
