import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../data/models/schedule.dart';
import '../../../l10n/l10n.dart';
import '../../../state/navigation_controller.dart';
import '../../../state/screen_time_controller.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';

/// The featured schedule with a quick on/off switch.
class ScheduleStrip extends StatelessWidget {
  const ScheduleStrip({super.key, required this.schedule, required this.readOnly});

  final Schedule schedule;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
      child: Column(
        children: [
          DetailRow(
            leading: const FeatureIcon(AppIcon.moonStars),
            title: schedule.name,
            subtitle: '${schedule.timeLabel} · ${schedule.daysLabel}',
            trailing: readOnly
                ? null
                : Switch(
                    value: schedule.enabled,
                    onChanged: (_) =>
                        context.read<ScreenTimeController>().toggleSchedule(schedule.id),
                  ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => context.read<NavigationController>().go(AppTab.schedules),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.tabSchedules),
                  const SizedBox(width: 4),
                  const SvgIcon(AppIcon.arrow, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
