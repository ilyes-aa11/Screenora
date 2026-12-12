import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// The Screenora logo (light or dark to match the theme), optionally with the
/// wordmark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.showWordmark = true, this.size = 35});

  final bool showWordmark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tile = Image.asset(
      context.isDarkMode
          ? 'assets/images/logo_dark.png'
          : 'assets/images/logo_light.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );

    if (!showWordmark) return tile;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        const SizedBox(width: 10),
        Text(
          'screenora',
          style: AppTheme.display(
            fontSize: size * 0.58,
            color: context.colors.ink,
            letterSpacing: -1.3,
          ),
        ),
      ],
    );
  }
}
