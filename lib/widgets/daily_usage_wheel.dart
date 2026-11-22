import 'dart:math' as math;

import 'package:flutter/material.dart';

// ───────────────────────── 1. Colors ─────────────────────────
class GaugeColors {
  static const cardStart = Color(0xFF1B2C3B);
  static const cardMid = Color(0xFF172034);
  static const cardEnd = Color(0xFF201E47);

  static const track = Color(0xFF222A3D);
  static const quotaPill = Color(0xFF222A3D);
  static const percentPill = Color(0xFF1E3341);

  static const label = Color(0xFFBBCABF);
  static const bigText = Color(0xFFDAE2FD);
  static const mint = Color(0xFF4EDEA3);

  // Arc ramp
  static const safe = Color(0xFF22B684);
  static const safeLight = Color(0xFF39D298);
  static const warn = Color(0xFFF5B93B);
  static const warnLight = Color(0xFFFFD36B);
  static const danger = Color(0xFFF2603B);
  static const dangerLight = Color(0xFFFF8A5B);
  static const warmTint = Color(0xFFFFD36B);

  /// Returns (base, light) arc colors for a 0..1+ progress value.
  static (Color, Color) forProgress(double p) {
    if (p <= 0.80) return (safe, safeLight);
    if (p <= 0.92) {
      final t = (p - 0.80) / 0.12;
      return (Color.lerp(safe, warn, t)!, Color.lerp(safeLight, warnLight, t)!);
    }
    final t = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
    return (
      Color.lerp(warn, danger, t)!,
      Color.lerp(warnLight, dangerLight, t)!,
    );
  }
}

// ───────────────────────── 2. Helpers ─────────────────────────
String formatHours(double hours) {
  final total = (hours * 60).round();
  final h = total ~/ 60;
  final m = total % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

// ───────────────────────── 3. Quota pill ─────────────────────────
class QuotaPill extends StatelessWidget {
  final double? quotaHours;
  const QuotaPill({super.key, required this.quotaHours});

  @override
  Widget build(BuildContext context) {
    final text = (quotaHours == null || quotaHours! <= 0)
        ? 'Quota: unlimited'
        : 'Quota: ${formatHours(quotaHours!)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: GaugeColors.quotaPill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: GaugeColors.label,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ───────────────────────── 4. Percent pill ─────────────────────────
class PercentPill extends StatelessWidget {
  final double percent; // e.g. 0.82
  final double fontSize;
  const PercentPill({super.key, required this.percent, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final over = percent >= 1.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.9,
        vertical: fontSize * 0.35,
      ),
      decoration: BoxDecoration(
        color: GaugeColors.percentPill,
        borderRadius: BorderRadius.circular(fontSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            over ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: fontSize * 1.2,
            color: GaugeColors.mint,
          ),
          SizedBox(width: fontSize * 0.4),
          Text(
            '${(percent * 100).round()}% of quota',
            style: TextStyle(
              color: GaugeColors.mint,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 5. Arc painter ─────────────────────────
class GaugeArcPainter extends CustomPainter {
  final double progress; // animated, 0..1
  final Color base;
  final Color light;
  final double strokeWidth;

  GaugeArcPainter({
    required this.progress,
    required this.base,
    required this.light,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = GaugeColors.track,
    );

    if (progress <= 0) return;

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final start = Color.lerp(base, GaugeColors.warmTint, 0.45)!;

    // Glow
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth
        ..color = light.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Arc
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: sweep,
          colors: [start, base, light],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GaugeArcPainter old) =>
      old.progress != progress ||
      old.base != base ||
      old.light != light ||
      old.strokeWidth != strokeWidth;
}

// ───────────────────────── 6. Gauge (arc + center) ─────────────────────────
class UsageGauge extends StatelessWidget {
  final double usageHours;
  final double? quotaHours;

  const UsageGauge({super.key, required this.usageHours, this.quotaHours});

  bool get _hasQuota => quotaHours != null && quotaHours! > 0;
  double get _ratio => _hasQuota ? usageHours / quotaHours! : 0.0;

  @override
  Widget build(BuildContext context) {
    final (base, light) = GaugeColors.forProgress(_ratio);

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          final d = c.maxWidth;
          return Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _ratio.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => CustomPaint(
                  size: Size.square(d),
                  painter: GaugeArcPainter(
                    progress: value,
                    base: base,
                    light: light,
                    strokeWidth: d * 0.078,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TODAY',
                    style: TextStyle(
                      color: GaugeColors.label,
                      fontSize: d * 0.048,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    formatHours(usageHours),
                    style: TextStyle(
                      color: GaugeColors.bigText,
                      fontSize: d * 0.15,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_hasQuota) ...[
                    SizedBox(height: d * 0.02),
                    PercentPill(percent: _ratio, fontSize: d * 0.045),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────── 7. Final card ─────────────────────────
class ScreenTimeCard extends StatelessWidget {
  /// Current usage in hours (e.g. 3.7 = 3h 42m)
  final double usageHours;

  /// Quota in hours. `null` = unlimited.
  final double? quotaHours;

  /// Optional card width. When omitted, the card uses the available width.
  final double? width;

  /// Optional card height. When omitted, the card sizes itself to its content.
  final double? height;

  const ScreenTimeCard({
    super.key,
    required this.usageHours,
    this.quotaHours,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GaugeColors.cardStart,
            GaugeColors.cardMid,
            GaugeColors.cardEnd,
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compactHeader = constraints.maxWidth < 320;
          final availableGaugeWidth = constraints.maxWidth - 48;
          final availableGaugeHeight = constraints.hasBoundedHeight
              ? constraints.maxHeight - (compactHeader ? 120 : 80)
              : double.infinity;
          final gaugeSize = math
              .max(0, math.min(availableGaugeWidth, availableGaugeHeight))
              .toDouble();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timelapse_rounded,
                        size: 22,
                        color: GaugeColors.mint,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'SCREEN TIME',
                        style: TextStyle(
                          color: GaugeColors.label,
                          fontSize: 16,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  QuotaPill(quotaHours: quotaHours),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: gaugeSize,
                height: gaugeSize,
                child: UsageGauge(
                  usageHours: usageHours,
                  quotaHours: quotaHours,
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }
}
