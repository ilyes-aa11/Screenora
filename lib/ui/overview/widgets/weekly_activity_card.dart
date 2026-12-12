import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/weekly_activity.dart';
import '../../../l10n/l10n.dart';
import '../../../state/screen_time/screen_time_cubit.dart';
import '../../widgets/app_card.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';
import 'card_title.dart';

enum _Period { thisWeek, lastWeek }

/// Bar chart of daily screen time. Tap a bar to see that day's total.
class WeeklyActivityCard extends StatefulWidget {
  const WeeklyActivityCard(
      {super.key, required this.totalMinutes, required this.dailyGoal});

  final int totalMinutes;
  final int dailyGoal;

  @override
  State<WeeklyActivityCard> createState() => _WeeklyActivityCardState();
}

class _WeeklyActivityCardState extends State<WeeklyActivityCard> {
  /// The chart's top value: 5 hours.
  static const _chartMaxMinutes = 300;

  _Period _period = _Period.thisWeek;
  int _selectedDay = DateTime.now().weekday - 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final activity = context.select<ScreenTimeCubit, WeeklyActivity?>(
      (cubit) => cubit.state.weeklyActivity,
    );
    if (activity == null) return const SizedBox.shrink();
    final l = context.l10n;

    final now = DateTime.now();
    final days = _period == _Period.thisWeek
        ? activity.currentWeekWithToday(widget.totalMinutes, now)
        : activity.previousWeek;
    final recorded = days.whereType<int>().toList();
    final average = recorded.isEmpty
        ? 0
        : (recorded.reduce((a, b) => a + b) / recorded.length).round();

    final selectedDate = activity.weekStart.add(
      Duration(days: _selectedDay - (_period == _Period.lastWeek ? 7 : 0)),
    );
    final selectedMinutes = days[_selectedDay];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CardTitle(
                    icon: AppIcon.chart,
                    title: l.weeklyTitle,
                    tone: Tone.accent),
              ),
              _PeriodMenu(
                value: _period,
                onChanged: (period) => setState(() {
                  _period = period;
                  _selectedDay = now.weekday - 1;
                }),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            Formatters.duration(average),
            style: AppTheme.display(
                fontSize: 28, color: colors.ink, letterSpacing: -1),
          ),
          Text(l.weeklyAverage, style: textTheme.bodySmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 170,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Axis(),
                const SizedBox(width: 8),
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _DayBar(
                      // The chart starts on Monday; weekday 0 is Sunday.
                      label: Formatters.weekdayShort((i + 1) % 7),
                      fraction: days[i] == null
                          ? null
                          : (days[i]! / _chartMaxMinutes)
                              .clamp(0.0, 1.0)
                              .toDouble(),
                      selected: i == _selectedDay,
                      overGoal: widget.dailyGoal > 0 &&
                          (days[i] ?? 0) > widget.dailyGoal,
                      onTap: () => setState(() => _selectedDay = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: colors.chartActive, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(Formatters.longDate(selectedDate),
                        style: textTheme.bodyMedium)),
                Text(
                  selectedMinutes == null
                      ? l.weeklyNoActivity
                      : Formatters.duration(selectedMinutes),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodMenu extends StatelessWidget {
  const _PeriodMenu({required this.value, required this.onChanged});

  final _Period value;
  final ValueChanged<_Period> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.l10n;
    return PopupMenuButton<_Period>(
      initialValue: value,
      onSelected: onChanged,
      color: colors.paper,
      itemBuilder: (_) => [
        PopupMenuItem(value: _Period.thisWeek, child: Text(l.weeklyThisWeek)),
        PopupMenuItem(value: _Period.lastWeek, child: Text(l.weeklyLastWeek)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value == _Period.thisWeek ? l.weeklyThisWeek : l.weeklyLastWeek,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
            const SizedBox(width: 4),
            SvgIcon(AppIcon.down, size: 14, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

class _Axis extends StatelessWidget {
  const _Axis();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11);
    final h = context.l10n.hoursUnitShort;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('5$h', style: style),
          Text('2.5$h', style: style),
          Text('0$h', style: style),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.label,
    required this.fraction,
    required this.selected,
    required this.overGoal,
    required this.onTap,
  });

  final String label;

  /// Bar height from 0 to 1, or `null` when there's no data yet.
  final double? fraction;
  final bool selected;
  final bool overGoal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Color color;
    if (fraction == null) {
      color = colors.track;
    } else if (overGoal) {
      color = selected ? colors.chartOverActive : colors.chartOver;
    } else {
      color = selected ? colors.chartActive : colors.chartBar;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: fraction ?? 0.06,
                widthFactor: 0.56,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? colors.ink : colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
