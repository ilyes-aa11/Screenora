import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/duration_input.dart';
import '../../widgets/usage_meter.dart';

/// The overall daily screen-time goal, with an on/off switch and editor.
class DailyGoalCard extends StatefulWidget {
  const DailyGoalCard({
    super.key,
    required this.totalMinutes,
    required this.dailyGoal,
    this.onChanged,
  });

  final int totalMinutes;

  /// `0` means unlimited.
  final int dailyGoal;

  /// `null` makes the card read-only.
  final ValueChanged<int>? onChanged;

  @override
  State<DailyGoalCard> createState() => _DailyGoalCardState();
}

class _DailyGoalCardState extends State<DailyGoalCard> {
  /// Goal suggested when it's first switched on: 4 h 30 min.
  static const _defaultGoal = 270;

  /// Value in the editor; also remembered while the goal is switched off.
  late int _draft = widget.dailyGoal;

  @override
  void didUpdateWidget(DailyGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dailyGoal > 0 && widget.dailyGoal != oldWidget.dailyGoal) {
      _draft = widget.dailyGoal;
    }
  }

  void _toggle(bool enabled) {
    widget.onChanged?.call(enabled ? (_draft > 0 ? _draft : _defaultGoal) : 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final hasGoal = widget.dailyGoal > 0;
    final editable = widget.onChanged != null;
    final l = context.l10n;

    final subtitle = hasGoal
        ? '${Formatters.longDuration(widget.dailyGoal)} · '
            '${editable ? l.dailyGoalAcrossApps : l.dailyGoalSetByParent}'
        : l.dailyGoalUnlimited;

    return AppCard(
      borderColor: Color.lerp(colors.line, colors.sage, 0.24),
      gradient: LinearGradient(
        colors: [colors.paper, colors.paper, colors.sageSoft],
        stops: const [0, 0.32, 1],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FeatureIcon(AppIcon.target, tone: Tone.sage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.dailyGoalTitle, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              if (editable) Switch(value: hasGoal, onChanged: _toggle),
            ],
          ),
          if (hasGoal) ...[
            const SizedBox(height: 14),
            UsageMeter(used: widget.totalMinutes, limit: widget.dailyGoal),
          ],
          if (hasGoal && editable) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DurationInput(
                  minutes: _draft,
                  onChanged: (minutes) => setState(() => _draft = minutes),
                ),
                AppButton(
                  label: l.dailyGoalSave,
                  variant: AppButtonVariant.secondary,
                  onPressed:
                      _draft > 0 ? () => widget.onChanged!(_draft) : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
