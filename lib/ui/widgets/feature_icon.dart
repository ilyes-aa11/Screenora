import 'package:flutter/material.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import 'svg_icon.dart';

/// Colour families used for icon tiles.
enum Tone { accent, sage, warm, alert }

extension ToneColors on Tone {
  Color foreground(AppColors c) => switch (this) {
        Tone.accent => c.accentDark,
        Tone.sage => c.sage,
        Tone.warm => c.warm,
        Tone.alert => c.alert,
      };

  Color background(AppColors c) => switch (this) {
        Tone.accent => c.accentSoft,
        Tone.sage => c.sageSoft,
        Tone.warm => c.warmSoft,
        Tone.alert => c.alertSoft,
      };
}

/// An icon on a soft, rounded tile (used in rows and card headers).
class FeatureIcon extends StatelessWidget {
  const FeatureIcon(
    this.icon, {
    super.key,
    this.tone = Tone.accent,
    this.size = 40,
  });

  final AppIcon icon;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.background(colors),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: SvgIcon(icon, size: size * 0.5, color: tone.foreground(colors)),
    );
  }
}
