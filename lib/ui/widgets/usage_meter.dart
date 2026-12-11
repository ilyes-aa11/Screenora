import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/l10n.dart';

/// A thin progress bar showing time used against a limit, plus
/// "20m left", "Limit reached" or "5m over".
///
/// Turns warm at 85% and red when the limit is reached.
class UsageMeter extends StatelessWidget {
  const UsageMeter({super.key, required this.used, required this.limit});

  final int used;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final portion = limit == 0 ? 1.0 : used / limit;
    final ink = portion >= 1
        ? colors.alert
        : portion >= 0.85
            ? colors.warm
            : colors.sage;

    final l = context.l10n;
    final caption = portion > 1
        ? l.usageOver(Formatters.duration(used - limit))
        : portion == 1
            ? l.commonLimitReached
            : l.usageLeft(Formatters.duration(limit - used));

    return Semantics(
      label: l.usageSemantics(
          Formatters.duration(used), Formatters.duration(limit)),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: portion.clamp(0.0, 1.0).toDouble()),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: colors.track,
                  valueColor: AlwaysStoppedAnimation(ink),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            caption,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: ink),
          ),
        ],
      ),
    );
  }
}
