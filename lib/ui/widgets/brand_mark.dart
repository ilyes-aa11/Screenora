import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// The Screenora logo: gradient tile with the mark, optionally the wordmark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.showWordmark = true, this.size = 35});

  final bool showWordmark;
  final double size;

  static const _markSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none">'
      '<path d="M15.6 6a10 10 0 1 0 9.6 12.6" stroke="#F1E9FF" stroke-width="2.2" '
      'stroke-linecap="round"/>'
      '<path d="M22 5c.4 4.1 2.4 6.1 6.5 6.5-4.1.4-6.1 2.4-6.5 6.5-.4-4.1-2.4-6.1-6.5-6.5 '
      '4.1-.4 6.1-2.4 6.5-6.5Z" fill="#F1E9FF"/>'
      '<path d="M11 19h5" stroke="#F1E9FF" stroke-width="2" stroke-linecap="round"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.31),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7151CB), Color(0xFF382564)],
        ),
      ),
      child: SvgPicture.string(_markSvg, width: size * 0.8, height: size * 0.8),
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
