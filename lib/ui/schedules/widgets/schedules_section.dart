import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/toast.dart';
import '../../../data/models/schedule.dart';
import '../../../l10n/l10n.dart';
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
    this.onChanged,
  });

  final String title;
  final List<Schedule> schedules;

  /// Receives the full updated list. `null` makes the section read-only.
  final ValueChanged<List<Schedule>>? onChanged;

  bool get _editable => onChanged != null;

  void _replace(Schedule updated) {
    onChanged
        ?.call([for (final s in schedules) s.id == updated.id ? updated : s]);
  }

  /// A schedule needs at least one day; pausing it is what the switch is for.
  void _toggleDay(Schedule schedule, int day) {
    final updated = schedule.toggleDay(day);
    if (updated.weekdays.isEmpty) {
      Toast.show(L10n.current.scheduleNeedsDay);
      return;
    }
    _replace(updated);
  }

  Set<String> _namesExcept(Schedule? edited) => {
        for (final s in schedules)
          if (s.id != edited?.id) s.name,
      };

  void _add(BuildContext context) {
    ScheduleFormSheet.show(
      context,
      takenNames: _namesExcept(null),
      onSave: (schedule) => onChanged?.call([...schedules, schedule]),
    );
  }

  void _edit(BuildContext context, Schedule schedule) {
    ScheduleFormSheet.show(
      context,
      takenNames: _namesExcept(schedule),
      schedule: schedule,
      onSave: _replace,
      onRemove: () =>
          onChanged?.call(schedules.where((s) => s.id != schedule.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              onToggle: _editable
                  ? () => _replace(
                      schedules[i].copyWith(enabled: !schedules[i].enabled))
                  : null,
              onToggleDay: _editable
                  ? (day) => _toggleDay(schedules[i], day)
                  : null,
              onEdit: _editable ? () => _edit(context, schedules[i]) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.schedule,
    required this.onToggle,
    required this.onToggleDay,
    required this.onEdit,
  });

  final Schedule schedule;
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
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: onEdit != null
                  ? TextButton(onPressed: onEdit, child: Text(l.commonEdit))
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        schedule.isActive ? l.scheduleActive : l.schedulePaused,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: schedule.isActive ? colors.sage : colors.muted,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
