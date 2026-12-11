import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/schedule.dart';
import '../../../data/models/tracked_app.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/svg_icon.dart';
import '../../widgets/weekday_selector.dart';

/// Create or edit a schedule: name, start/end time, days and apps.
class ScheduleFormSheet extends StatefulWidget {
  const ScheduleFormSheet({
    super.key,
    required this.apps,
    required this.onSave,
    this.schedule,
    this.onRemove,
  });

  final List<TrackedApp> apps;
  final ValueChanged<Schedule> onSave;

  /// The schedule being edited, or `null` to create a new one.
  final Schedule? schedule;
  final VoidCallback? onRemove;

  static Future<void> show(
    BuildContext context, {
    required List<TrackedApp> apps,
    required ValueChanged<Schedule> onSave,
    Schedule? schedule,
    VoidCallback? onRemove,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => ScheduleFormSheet(
        apps: apps,
        onSave: onSave,
        schedule: schedule,
        onRemove: onRemove,
      ),
    );
  }

  @override
  State<ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<ScheduleFormSheet> {
  late final _name = TextEditingController(text: widget.schedule?.name ?? '');
  late int _start = widget.schedule?.startMinutes ?? 21 * 60;
  late int _end = widget.schedule?.endMinutes ?? 7 * 60;
  late final List<int> _days = [
    ...widget.schedule?.weekdays ?? const [0, 1, 2, 3, 4, 5, 6]
  ];
  late Set<String> _apps = {...widget.schedule?.apps ?? const <String>[]};
  String? _error;

  bool get _isNew => widget.schedule == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      final minutes = picked.hour * 60 + picked.minute;
      if (isStart) {
        _start = minutes;
      } else {
        _end = minutes;
      }
    });
  }

  void _toggleDay(int day) {
    setState(() {
      if (!_days.remove(day)) _days.add(day);
    });
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _start == _end || _days.isEmpty) {
      setState(() => _error = context.l10n.scheduleFormError);
      return;
    }
    final base = widget.schedule;
    final schedule = Schedule(
      id: base?.id ?? Schedule.newId(),
      name: name,
      startMinutes: _start,
      endMinutes: _end,
      weekdays: [..._days]..sort(),
      apps: _apps.toList(),
      enabled: base?.enabled ?? true,
    );
    Navigator.of(context).pop();
    widget.onSave(schedule);
  }

  void _remove() {
    Navigator.of(context).pop();
    widget.onRemove?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_isNew ? l.scheduleNew : l.scheduleEdit,
            style: textTheme.titleLarge),
        const SizedBox(height: 18),
        Text(l.scheduleName, style: textTheme.titleSmall),
        const SizedBox(height: 6),
        TextField(
          controller: _name,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration:
              InputDecoration(hintText: l.scheduleNameHint, counterText: ''),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _TimeTile(
                label: l.scheduleStartsAt,
                minutes: _start,
                onTap: () => _pickTime(isStart: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TimeTile(
                label: l.scheduleEndsAt,
                minutes: _end,
                onTap: () => _pickTime(isStart: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l.scheduleRepeatOn, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: WeekdaySelector(selected: _days, onToggle: _toggleDay),
        ),
        const SizedBox(height: 16),
        Text(l.scheduleApps, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        AppPicker(
          apps: widget.apps,
          selected: _apps,
          onChanged: (apps) => setState(() => _apps = apps),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              style:
                  TextStyle(color: colors.alert, fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 20),
        AppButton(label: l.scheduleSave, expand: true, onPressed: _save),
        const SizedBox(height: 10),
        Row(
          children: [
            if (widget.onRemove != null) ...[
              Expanded(
                child: AppButton(
                  label: l.commonRemove,
                  variant: AppButtonVariant.danger,
                  onPressed: _remove,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AppButton(
                label: l.commonCancel,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile(
      {required this.label, required this.minutes, required this.onTap});

  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    Formatters.clockTime(minutes),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
            ),
            SvgIcon(AppIcon.clock, size: 18, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
