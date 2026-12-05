import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/focus_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../state/focus_timer_controller.dart';
import '../../../state/screen_time_controller.dart';
import '../../widgets/svg_icon.dart';
import 'focus_settings_sheet.dart';

/// Dark card with the focus timer. The orbit artwork spins while it runs.
class FocusCard extends StatefulWidget {
  const FocusCard({super.key});

  @override
  State<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends State<FocusCard> with SingleTickerProviderStateMixin {
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 38),
  );

  late final FocusTimerController _timer;

  @override
  void initState() {
    super.initState();
    _timer = context.read<FocusTimerController>()..addListener(_syncOrbit);
    _syncOrbit();
  }

  @override
  void dispose() {
    _timer.removeListener(_syncOrbit);
    _orbit.dispose();
    super.dispose();
  }

  /// Spins the artwork only while a session is running.
  void _syncOrbit() {
    if (_timer.isRunning && !_orbit.isAnimating) _orbit.repeat();
    if (!_timer.isRunning && _orbit.isAnimating) _orbit.stop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final timer = context.watch<FocusTimerController>();
    final settings = context.select<ScreenTimeController, FocusSettings>(
      (s) => s.focusSettings,
    );
    final l = context.l10n;
    final statusParts = [
      if (settings.muteNotifications) l.focusAlertsHidden,
      if (settings.blockedApps.isNotEmpty) l.focusAppsBlocked(settings.blockedApps.length),
    ];

    const lavender = Color(0xFFD9C6FF);
    const soft = Color(0xFFE6DCFA);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.focusGradient,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -70,
            top: -10,
            width: 280,
            height: 300,
            child: AnimatedBuilder(
              animation: _orbit,
              builder: (context, _) => CustomPaint(
                painter: _OrbitPainter(
                  rotation: _orbit.value * 2 * pi,
                  glow: colors.focusGlow,
                  star: colors.focusStar,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SvgIcon(AppIcon.spark, size: 16, color: lavender),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        l.focusEyebrow,
                        style: const TextStyle(
                          color: lavender,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l.focusTitle,
                  style: AppTheme.display(fontSize: 22, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  l.focusBody,
                  style: const TextStyle(color: soft, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      Formatters.countdown(timer.remainingSeconds),
                      style: AppTheme.display(
                        fontSize: 44,
                        color: Colors.white,
                        letterSpacing: -1.5,
                      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                    if (timer.canReset) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: l.focusReset,
                        onPressed: timer.reset,
                        style: IconButton.styleFrom(backgroundColor: Colors.white.withAlpha(30)),
                        icon: const SvgIcon(AppIcon.reset, size: 18, color: Colors.white),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: timer.toggle,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF6F1FF),
                        foregroundColor: const Color(0xFF2B2146),
                      ),
                      icon: SvgIcon(
                        timer.isRunning ? AppIcon.pause : AppIcon.play,
                        size: 18,
                        color: const Color(0xFF2B2146),
                      ),
                      label: Text(
                        timer.isRunning
                            ? l.focusPause
                            : timer.isPaused
                                ? l.focusResume
                                : l.focusStart,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: timer.isRunning ? null : () => FocusSettingsSheet.show(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white.withAlpha(20),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white54,
                        side: BorderSide(color: Colors.white.withAlpha(60)),
                      ),
                      icon: SvgIcon(
                        AppIcon.sliders,
                        size: 18,
                        color: timer.isRunning ? Colors.white54 : Colors.white,
                      ),
                      label: Text(l.focusCustomize),
                    ),
                  ],
                ),
                if (timer.isRunning && statusParts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    statusParts.join(' · '),
                    style: const TextStyle(color: soft, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rotated ellipses and a four-point star, echoing the original artwork.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.rotation, required this.glow, required this.star});

  final double rotation;
  final Color glow;
  final Color star;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.55, size.height * 0.5);

    canvas.drawCircle(
      center,
      132,
      Paint()
        ..shader = RadialGradient(colors: [glow.withAlpha(107), glow.withAlpha(0)])
            .createShader(Rect.fromCircle(center: center, radius: 132)),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    for (var i = 0; i < 10; i++) {
      canvas.save();
      canvas.rotate(i * 16 * pi / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: (42 + i * 4) * 2.0, height: (94 + i * 2) * 2.0),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFA795E6).withAlpha(((0.29 + i * 0.037) * 255).round()),
      );
      canvas.restore();
    }
    canvas.restore();

    // Four-point star in the middle.
    final path = Path()
      ..moveTo(center.dx, center.dy - 22)
      ..quadraticBezierTo(center.dx + 3, center.dy - 3, center.dx + 22, center.dy)
      ..quadraticBezierTo(center.dx + 3, center.dy + 3, center.dx, center.dy + 22)
      ..quadraticBezierTo(center.dx - 3, center.dy + 3, center.dx - 22, center.dy)
      ..quadraticBezierTo(center.dx - 3, center.dy - 3, center.dx, center.dy - 22)
      ..close();
    canvas.drawPath(path, Paint()..color = star);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.rotation != rotation || old.glow != glow || old.star != star;
}
