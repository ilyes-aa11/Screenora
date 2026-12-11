import 'package:flutter/material.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import 'svg_icon.dart';

enum AppButtonVariant { primary, secondary, danger }

/// Screenora's standard button.
///
/// ```dart
/// AppButton(label: 'Save', onPressed: save)
/// AppButton(label: 'Remove', variant: AppButtonVariant.danger, onPressed: remove)
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.expand = false,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppIcon? icon;
  final AppIcon? trailingIcon;

  /// Stretch to the full available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          SvgIcon(icon!, size: 18),
          const SizedBox(width: 8)
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          SvgIcon(trailingIcon!, size: 18)
        ],
      ],
    );

    final button = switch (variant) {
      AppButtonVariant.primary =>
        FilledButton(onPressed: onPressed, child: content),
      AppButtonVariant.secondary =>
        OutlinedButton(onPressed: onPressed, child: content),
      AppButtonVariant.danger => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: context.colors.alert,
            backgroundColor: context.colors.alertSoft,
            side: BorderSide(color: context.colors.alert.withAlpha(90)),
          ),
          child: content,
        ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
