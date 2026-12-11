import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The rounded, bordered surface used for every section.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.gradient,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: gradient == null ? colors.paper : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: borderColor ?? colors.line),
        boxShadow: const [
          BoxShadow(
              color: Color(0x082E2242), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      // A transparent Material lets ripples from rows inside show on top
      // of the card's background.
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
