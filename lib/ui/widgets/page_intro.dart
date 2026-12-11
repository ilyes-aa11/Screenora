import 'package:flutter/material.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import 'svg_icon.dart';

/// The heading block at the top of each tab: eyebrow, title, description.
class PageIntro extends StatelessWidget {
  const PageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.eyebrowIcon = AppIcon.spark,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String description;
  final AppIcon eyebrowIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgIcon(eyebrowIcon, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  eyebrow,
                  style: TextStyle(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(description,
              style: textTheme.bodyMedium?.copyWith(color: colors.muted)),
        ],
      ),
    );
  }
}
