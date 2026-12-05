import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';

/// Draws one of Screenora's line icons.
///
/// Uses [color] if given, otherwise the surrounding [IconTheme] colour
/// (so icons inside buttons pick up the button's text colour).
///
/// Icons that point "forward" (arrow, chevron) are mirrored in right-to-left
/// languages such as Arabic, unless [mirrorInRtl] is false.
class SvgIcon extends StatelessWidget {
  const SvgIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 1.65,
    this.mirrorInRtl = true,
  });

  final AppIcon icon;
  final double size;
  final Color? color;
  final double strokeWidth;
  final bool mirrorInRtl;

  static const _directional = {AppIcon.arrow, AppIcon.chevron};

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? IconTheme.of(context).color ?? context.colors.ink;
    final picture = SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="#000" stroke-width="$strokeWidth" stroke-linecap="round" '
      'stroke-linejoin="round"><path d="${icon.path}"/></svg>',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolved, BlendMode.srcIn),
    );
    final mirror = mirrorInRtl &&
        _directional.contains(icon) &&
        Directionality.of(context) == TextDirection.rtl;
    return mirror ? Transform.flip(flipX: true, child: picture) : picture;
  }
}
