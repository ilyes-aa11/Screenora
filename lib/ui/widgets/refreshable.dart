import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Pull-to-refresh around a scrollable [child]. Give the scrollable
/// `AlwaysScrollableScrollPhysics` so a short page can still be pulled.
class Refreshable extends StatelessWidget {
  const Refreshable({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: colors.accent,
      backgroundColor: colors.paper,
      child: child,
    );
  }
}
