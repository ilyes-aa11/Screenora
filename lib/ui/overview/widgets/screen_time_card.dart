import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/screen_time_controller.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';
import 'card_title.dart';

/// Today's total as a ring that fills toward the daily goal.
///
/// The ring shifts from green to red as the goal gets closer.
class ScreenTimeCard extends StatelessWidget {
  const ScreenTimeCard({super.key, required this.totalMinutes, required this.dailyGoal});

  final int totalMinutes;

  /// `0` means unlimited.
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final hasGoal = dailyGoal > 0;
    final overGoal = hasGoal && totalMinutes >= dailyGoal;
    final progress = hasGoal ? min<double>(1.0, totalMinutes / dailyGoal) : 1.0;
    final remaining = max<int>(0, dailyGoal - totalMinutes);

    final status = !hasGoal
        ? 'Unlimited'
        : remaining > 0
            ? 'Within goal'
            : totalMinutes > dailyGoal
                ? 'Over goal'
                : 'Goal reached';

    final yesterday = context.select<ScreenTimeController, int?>(
      (s) => s.weeklyActivity?.yesterday(DateTime.now()),
    );
    final change = (yesterday == null || yesterday == 0)
        ? 0
        : ((totalMinutes - yesterday) / yesterday * 100).round();

    return AppCard(
      borderColor: colors.violetLine,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colors.ringBackgroundA, colors.ringBackgroundB],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: CardTitle(icon: AppIcon.clock, title: 'Screen time', tone: Tone.sage),
              ),
              StatusChip(
                label: status,
                foreground: overGoal ? colors.alert : colors.sage,
                background: overGoal ? colors.alertSoft : colors.sageSoft,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 210,
            height: 210,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => CustomPaint(
                painter: _RingPainter(
                  progress: value,
                  trackColor: colors.paper.withAlpha(150),
                  gradient: _ringColors(hasGoal ? progress : null),
                  centerColor: colors.ringCenter,
                ),
                child: child,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('TODAY', style: textTheme.labelSmall),
                    const SizedBox(height: 2),
                    _HoursMinutes(minutes: totalMinutes),
                    const SizedBox(height: 2),
                    Text(
                      hasGoal
                          ? 'of ${Formatters.duration(dailyGoal)} daily goal'
                          : 'No daily limit',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Transform.rotate(
                angle: change > 0 ? -pi / 4 : pi / 4,
                child: SvgIcon(
                  AppIcon.arrow,
                  size: 16,
                  color: change > 0 ? colors.alert : colors.sage,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  change == 0
                      ? 'Same as yesterday'
                      : '${change.abs()}% ${change < 0 ? 'less' : 'more'} than yesterday',
                  style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (hasGoal)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: Formatters.duration(
                          totalMinutes > dailyGoal ? totalMinutes - dailyGoal : remaining,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: totalMinutes > dailyGoal ? ' over' : ' left'),
                    ],
                  ),
                  style: textTheme.bodyMedium,
                )
              else
                Text('Unlimited', style: textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }

  /// Green with lots of room, sliding to red as [progress] reaches 1.
  /// `null` (no goal) uses a calm teal.
  static List<Color> _ringColors(double? progress) {
    final double hue =
        progress == null ? 156 : (148 * ((1 - progress) / 0.82).clamp(0.0, 1.0)).toDouble();
    return [
      HSLColor.fromAHSL(1, hue, 0.83, 0.69).toColor(),
      HSLColor.fromAHSL(1, hue, 0.76, 0.49).toColor(),
    ];
  }
}

class _HoursMinutes extends StatelessWidget {
  const _HoursMinutes({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    final big = AppTheme.display(fontSize: 38, color: ink, letterSpacing: -1.5);
    final small = AppTheme.display(fontSize: 18, color: context.colors.muted);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${minutes ~/ 60}', style: big),
          TextSpan(text: 'h ', style: small),
          TextSpan(text: '${minutes % 60}', style: big),
          TextSpan(text: 'm', style: small),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.gradient,
    required this.centerColor,
  });

  final double progress;
  final Color trackColor;
  final List<Color> gradient;
  final Color centerColor;

  static const _stroke = 16.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - _stroke;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Soft glow in the middle.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [centerColor, centerColor.withAlpha(0)],
        ).createShader(rect),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..color = trackColor,
    );

    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    return old.progress != progress ||
        old.trackColor != trackColor ||
        old.centerColor != centerColor ||
        old.gradient.first != gradient.first;
  }
}
