import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/schedule.dart';
import '../../../data/models/tracked_app.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/weekday_selector.dart';
import 'schedule_form_sheet.dart';

/// A card listing schedules, with add / edit / toggle when [onChanged] is set.
///
/// Used for the parent's schedules and for each child's.
class SchedulesSection extends StatelessWidget {
  const SchedulesSection({
    super.key,
    required this.title,
    required this.schedules,
    required this.apps,
    this.onChanged,
  });

  final String title;
  final List<Schedule> schedules;
  final List<TrackedApp> apps;

  /// Receives the full updated list. `null` makes the section read-only.
  final ValueChanged<List<Schedule>>? onChanged;

  bool get _editable => onChanged != null;

  void _replace(Schedule updated) {
    onChanged
        ?.call([for (final s in schedules) s.id == updated.id ? updated : s]);
  }

  void _add(BuildContext context) {
    ScheduleFormSheet.show(
      context,
      apps: apps,
      onSave: (schedule) => onChanged?.call([...schedules, schedule]),
    );
  }

  void _edit(BuildContext context, Schedule schedule) {
    ScheduleFormSheet.show(
      context,
      apps: apps,
      schedule: schedule,
      onSave: _replace,
      onRemove: () =>
          onChanged?.call(schedules.where((s) => s.id != schedule.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Schedules store app names; look up each one's ID to show its icon.
    final appIds = {for (final app in apps) app.name: app.appId};
    final l = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            trailing: _editable
                ? AppButton(
                    label: l.commonNew,
                    icon: AppIcon.plus,
                    onPressed: () => _add(context),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (schedules.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Footnote(l.schedulesEmpty),
            ),
          for (var i = 0; i < schedules.length; i++) ...[
            if (i > 0) const CardDivider(),
            _ScheduleTile(
              schedule: schedules[i],
              appIds: appIds,
              onToggle: _editable
                  ? () => _replace(
                      schedules[i].copyWith(enabled: !schedules[i].enabled))
                  : null,
              onToggleDay: _editable
                  ? (day) => _replace(schedules[i].toggleDay(day))
                  : null,
              onEdit: _editable ? () => _edit(context, schedules[i]) : null,
            ),
          ],
          const SizedBox(height: 8),
          Footnote(l.schedulesFootnote),
        ],
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.schedule,
    required this.appIds,
    required this.onToggle,
    required this.onToggleDay,
    required this.onEdit,
  });

  final Schedule schedule;

  /// App name → app ID. Names missing here (e.g. uninstalled apps) get a generic icon.
  final Map<String, String> appIds;
  final VoidCallback? onToggle;
  final ValueChanged<int>? onToggleDay;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.l10n;
    return Opacity(
      opacity: schedule.enabled ? 1 : 0.7,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DetailRow(
              leading: const FeatureIcon(AppIcon.calendar),
              title: schedule.name,
              subtitle: '${schedule.timeLabel} · ${schedule.daysLabel}',
              trailing: onToggle == null
                  ? null
                  : Switch(
                      value: schedule.enabled, onChanged: (_) => onToggle!()),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: WeekdaySelector(
                  selected: schedule.weekdays, onToggle: onToggleDay),
            ),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final name in schedule.apps)
                        Tooltip(
                            message: name,
                            child: AppBadge(appIds[name], size: 28)),
                    ],
                  ),
                ),
                if (onEdit != null)
                  TextButton(onPressed: onEdit, child: Text(l.commonEdit))
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      schedule.isActive ? l.scheduleActive : l.schedulePaused,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: schedule.isActive ? colors.sage : colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
