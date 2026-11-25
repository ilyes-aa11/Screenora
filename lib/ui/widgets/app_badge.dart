import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/icons/app_icon.dart';
import '../../core/icons/brand_logos.dart';
import '../../core/theme/app_colors.dart';
import 'svg_icon.dart';

/// A tracked app's logo on a tile tinted with the brand colour.
class AppBadge extends StatelessWidget {
  const AppBadge(this.appName, {super.key, this.size = 38});

  final String appName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = context.isDarkMode;
    final logo = brandLogos[appName];

    final background = logo == null
        ? colors.surfaceTint
        : Color.lerp(colors.paper, logo.color, dark ? 0.22 : 0.12)!;
    final foreground =
        logo == null ? colors.ink : Color.lerp(colors.ink, logo.color, dark ? 0.54 : 0.74)!;
    final glyphSize = size * 0.55;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.29),
      ),
      alignment: Alignment.center,
      child: logo == null
          ? SvgIcon(AppIcon.apps, size: glyphSize, color: foreground)
          : SvgPicture.string(
              '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
              '<path d="${logo.path}"/></svg>',
              width: glyphSize,
              height: glyphSize,
              colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
            ),
    );
  }
}
