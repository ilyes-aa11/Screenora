import 'dart:math' as math;
import 'package:flutter/material.dart';

// ───────────────────────── 1. Colors ─────────────────────────
class WeeklyColors {
  static const card = Color(0xFF171F33);
  static const track = Color(0xFF222A3D);
  static const trackFuture = Color(0xFF1C2437);

  static const fill = Color(0xFF41A984);
  static const fillPeak = Color(0xFFFFB95F);
  static const fillToday = Color(0xFF4EDEA3);
  static const fillFuture = Color(0xFF24444A);

  static const title = Color(0xFFDAE2FD);
  static const label = Color(0xFFBBCABF);
  static const labelFuture = Color(0xFF616C72);
  static const peak = Color(0xFFFFB95F);
  static const mint = Color(0xFF4EDEA3);
}

// ───────────────────────── 2. Helpers ─────────────────────────
String formatDuration(double hours) {
  final total = (hours * 60).round();
  final h = total ~/ 60;
  final m = total % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

// ───────────────────────── 3. Header ─────────────────────────
class WeeklyHeader extends StatelessWidget {
  final String averageText;
  const WeeklyHeader({super.key, required this.averageText});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.bar_chart_rounded, size: 26, color: WeeklyColors.mint),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'Weekly Balance',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: WeeklyColors.title,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Spacer(),
        Text(
          'Daily avg: $averageText',
          style: const TextStyle(color: WeeklyColors.label, fontSize: 13),
        ),
      ],
    );
  }
}

// ───────────────────────── 4. Single bar ─────────────────────────
class WeeklyBar extends StatelessWidget {
  final String label;
  final String durationText;
  final double fraction; // 0..1 of track height
  final Color fillColor;
  final Color labelColor;
  final Color trackColor;
  final Color? glowColor; // tint on top of the track for highlighted bars
  final bool isSelected;
  final bool boldLabel;
  final double trackHeight;
  final VoidCallback? onTap;

  const WeeklyBar({
    super.key,
    required this.label,
    required this.durationText,
    required this.fraction,
    required this.fillColor,
    required this.labelColor,
    this.trackColor = WeeklyColors.track,
    this.glowColor,
    this.isSelected = false,
    this.boldLabel = false,
    this.trackHeight = 135,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final durationColor = labelColor.withOpacity(isSelected ? 1 : 0.6);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Exact duration above the bar
          LayoutBuilder(builder: (context, c) {
            final compact = c.maxWidth < 46;
            return SizedBox(
              height: 30,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  compact ? durationText.split(' ').join('\n') : durationText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: durationColor,
                    fontSize: compact ? 11 : 12,
                    height: 1.15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),

          // Track + fill
          SizedBox(
            height: trackHeight,
            width: double.infinity,
            child: LayoutBuilder(builder: (context, c) {
              final r = c.maxWidth / 2;
              return ClipRRect(
                borderRadius: BorderRadius.circular(r),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: glowColor == null ? trackColor : null,
                        gradient: glowColor == null
                            ? null
                            : LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  glowColor!.withOpacity(0.22),
                                  trackColor,
                                ],
                                stops: const [0.0, 0.55],
                              ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0)),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, f, __) => Container(
                          height: trackHeight * f,
                          decoration: BoxDecoration(
                            color: fillColor,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(r),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 10),

          // Day letter
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontSize: 16,
              fontWeight: boldLabel ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 5. Selected-day detail chip ─────────────────────────
class DayDetailChip extends StatelessWidget {
  final String dayName;
  final String durationText;
  final String? deltaText;
  final Color deltaColor;
  final Color dotColor;

  const DayDetailChip({
    super.key,
    required this.dayName,
    required this.durationText,
    required this.dotColor,
    this.deltaText,
    this.deltaColor = WeeklyColors.mint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: WeeklyColors.track,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            dayName,
            style: const TextStyle(
              color: WeeklyColors.label,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            durationText,
            style: const TextStyle(
              color: WeeklyColors.title,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (deltaText != null) ...[
            const SizedBox(width: 10),
            Text(
              deltaText!,
              style: TextStyle(
                color: deltaColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── 6. Final card ─────────────────────────
/// A weekly screen-time bar chart with a daily average, a highlighted peak day,
/// a highlighted "today" bar, and a tap-to-inspect detail chip.
///
/// [usageHours] and [days] are parallel lists: `usageHours[i]` is the usage for
/// `days[i]`. They are drawn left to right in list order.
///
/// ```dart
/// WeeklyBalanceCard(
///   days: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
///   usageHours: [3.2, 4.1, 2.6, 5.2, 4.6, 0, 0],
///   todayIndex: 4, // Friday
/// )
/// ```
class WeeklyBalanceCard extends StatefulWidget {
  /// Screen time for each day, in **decimal hours**.
  ///
  /// Format: `List<double>`, one entry per day, in the same order as [days].
  /// Must be the same length as [days] and contain at least one entry.
  ///
  /// Convert hours and minutes with `hours + minutes / 60`:
  /// - `3.7`   → 3h 42m
  /// - `4.5`   → 4h 30m
  /// - `0.25`  → 15m
  /// - `3 + 56 / 60` → 3h 56m
  ///
  /// If you store minutes, divide by 60 first: `minutes / 60`.
  ///
  /// Behavior:
  /// - Bar heights are relative to the largest value in the list, not to a
  ///   fixed daily limit.
  /// - A value of `0` (or less) shows a `–` label and an empty bar.
  /// - For upcoming days (after [todayIndex]) pass `0`, since there is no data
  ///   yet. Any non-zero value passed for an upcoming day is drawn in the
  ///   dimmed style but is **not** counted in the average or peak.
  /// - Negative values and `NaN` are not supported.
  final List<double> usageHours;

  /// Name of each day, in the same order as [usageHours].
  ///
  /// Format: `List<String>`, same length as [usageHours]. Any naming style
  /// works, for example `['Mon', 'Tue', ...]` or `['Monday', 'Tuesday', ...]`.
  ///
  /// How it is displayed:
  /// - Under each bar: only the **first character, uppercased** (`'Mon'` → `M`).
  /// - In the detail chip below the chart: the **full string** as passed, so
  ///   pass full names (`'Thursday'`) if you want them shown in full there.
  /// - An empty string shows an empty label.
  ///
  /// The list can start on any day (for example Sunday-first or Monday-first).
  /// The widget does not reorder or validate day names, it just displays them.
  final List<String> days;

  /// Zero-based index into [days] / [usageHours] that represents **today**.
  ///
  /// Format: `int?`. For a Monday-first week, Monday is `0` and Sunday is `6`.
  /// Out-of-range values are clamped to the valid range.
  ///
  /// What it controls:
  /// - **Upcoming days:** every index after [todayIndex] is drawn dimmed and
  ///   labelled "Upcoming" in the detail chip.
  /// - **Average:** the "Daily avg" is computed only over indices
  ///   `0..todayIndex`, so upcoming days don't drag it down.
  /// - **Peak day:** the highest day among `0..todayIndex` is highlighted
  ///   amber.
  /// - **Today highlight:** the bar and label at [todayIndex] are mint, unless
  ///   it is also the peak day, in which case amber takes priority.
  /// - **Default selection:** the detail chip initially shows this day.
  ///
  /// If `null` (default), all days are treated as past: nothing is dimmed, the
  /// average covers every day, there is no "today" highlight, and the last day
  /// is selected by default. Use `null` for a completed week.
  final int? todayIndex;

  /// Fixed card width. `null` = take the width the parent gives it.
  final double? width;

  /// Fixed card height. When set, the bars stretch to fill the remaining
  /// space. `null` = height is derived from [barHeight].
  final double? height;

  /// Track height of the bars, only used when [height] is null.
  final double barHeight;

  const WeeklyBalanceCard({
    super.key,
    required this.usageHours,
    required this.days,
    this.todayIndex,
    this.width,
    this.height,
    this.barHeight = 135,
  }) : assert(usageHours.length == days.length),
       assert(usageHours.length > 0);

  @override
  State<WeeklyBalanceCard> createState() => _WeeklyBalanceCardState();
}

class _WeeklyBalanceCardState extends State<WeeklyBalanceCard> {
  int? _selected;

  // Vertical space used by everything in a bar except the track:
  // duration label (30) + gap (6) + gap (10) + day letter (~20)
  static const double _barChrome = 66;
  static const double _minTrack = 40;

  @override
  Widget build(BuildContext context) {
    final hours = widget.usageHours;
    final n = hours.length;
    final last = (widget.todayIndex ?? n - 1).clamp(0, n - 1);

    final elapsed = hours.sublist(0, last + 1);
    final avg = elapsed.reduce((a, b) => a + b) / elapsed.length;
    int peakIdx = 0;
    for (var i = 0; i <= last; i++) {
      if (hours[i] > hours[peakIdx]) peakIdx = i;
    }
    final maxHours = hours.reduce(math.max);
    final sel = (_selected ?? last).clamp(0, n - 1);

    Color fillFor(int i) {
      if (i > last) return WeeklyColors.fillFuture;
      if (i == peakIdx && hours[i] > 0) return WeeklyColors.fillPeak;
      if (widget.todayIndex != null && i == last) return WeeklyColors.fillToday;
      return WeeklyColors.fill;
    }

    Color labelFor(int i) {
      if (i > last) return WeeklyColors.labelFuture;
      if (i == peakIdx && hours[i] > 0) return WeeklyColors.peak;
      if (widget.todayIndex != null && i == last) return WeeklyColors.mint;
      return WeeklyColors.label;
    }

    bool highlighted(int i) =>
        i <= last &&
        ((i == peakIdx && hours[i] > 0) ||
            (widget.todayIndex != null && i == last));

    // Detail chip data
    final selHours = hours[sel];
    String? deltaText;
    Color deltaColor = WeeklyColors.mint;
    if (sel > last) {
      deltaText = 'Upcoming';
      deltaColor = WeeklyColors.labelFuture;
    } else {
      final diffMin = ((selHours - avg) * 60).round();
      if (diffMin == 0) {
        deltaText = 'on average';
      } else {
        final sign = diffMin > 0 ? '+' : '−';
        deltaText = '$sign${formatDuration(diffMin.abs() / 60)} vs avg';
        deltaColor = diffMin > 0 ? WeeklyColors.peak : WeeklyColors.mint;
      }
    }

    Widget buildBars(double trackHeight) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < n; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: WeeklyBar(
                label: widget.days[i].isEmpty
                    ? ''
                    : widget.days[i][0].toUpperCase(),
                durationText: hours[i] <= 0 ? '–' : formatDuration(hours[i]),
                fraction: maxHours <= 0 ? 0 : (hours[i] / maxHours) * 0.95,
                fillColor: fillFor(i),
                labelColor: labelFor(i),
                trackColor:
                    i > last ? WeeklyColors.trackFuture : WeeklyColors.track,
                glowColor: highlighted(i) ? fillFor(i) : null,
                boldLabel: highlighted(i),
                isSelected: i == sel,
                trackHeight: trackHeight,
                onTap: () => setState(() => _selected = i),
              ),
            ),
          ],
        ],
      );
    }

    final hasFixedHeight = widget.height != null;

    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: WeeklyColors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: hasFixedHeight ? MainAxisSize.max : MainAxisSize.min,
        children: [
          WeeklyHeader(averageText: formatDuration(avg)),
          const SizedBox(height: 16),

          // Fixed height → bars fill the leftover space.
          // Otherwise → bars use barHeight.
          if (hasFixedHeight)
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                final track = math.max(_minTrack, c.maxHeight - _barChrome);
                return buildBars(track);
              }),
            )
          else
            buildBars(widget.barHeight),

          const SizedBox(height: 16),
          DayDetailChip(
            dayName: widget.days[sel],
            durationText: selHours <= 0 ? '–' : formatDuration(selHours),
            dotColor: fillFor(sel),
            deltaText: deltaText,
            deltaColor: deltaColor,
          ),
        ],
      ),
    );
  }
}