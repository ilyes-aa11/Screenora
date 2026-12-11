import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../state/settings/settings_cubit.dart';
import '../../widgets/app_card.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';

/// Light / dark theme picker with small previews.
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final settings = context.read<SettingsCubit>();
    final themeMode = context
        .select<SettingsCubit, ThemeMode>((cubit) => cubit.state.themeMode);
    final l = context.l10n;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FeatureIcon(AppIcon.palette, tone: Tone.warm),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.appearanceTitle, style: textTheme.titleMedium),
                    Text(l.appearanceSubtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ThemeOption(
                  mode: ThemeMode.light,
                  selected: themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ThemeOption(
                  mode: ThemeMode.dark,
                  selected: themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption(
      {required this.mode, required this.selected, required this.onTap});

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLight = mode == ThemeMode.light;
    final preview = isLight ? AppColors.light : AppColors.dark;
    final l = context.l10n;

    return Semantics(
      selected: selected,
      button: true,
      label: isLight ? l.appearanceLightTheme : l.appearanceDarkTheme,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.accent : colors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Preview(
                  palette: preview,
                  icon: isLight ? AppIcon.daylight : AppIcon.moonStars),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLight ? l.appearanceLight : l.appearanceDark,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          isLight
                              ? l.appearanceLightDetail
                              : l.appearanceDarkDetail,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: selected ? 1 : 0,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: colors.accent,
                      child: SvgIcon(AppIcon.check,
                          size: 14, color: colors.buttonInk),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tiny mock of the app in the given palette.
class _Preview extends StatelessWidget {
  const _Preview({required this.palette, required this.icon});

  final AppColors palette;
  final AppIcon icon;

  @override
  Widget build(BuildContext context) {
    Widget block(double flex) => Expanded(
          flex: (flex * 10).round(),
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              color: palette.paper,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: palette.line),
            ),
          ),
        );

    return Container(
      height: 86,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.canvas, palette.ringBackgroundA],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIcon(icon, size: 15, color: palette.accent),
          ),
          const Spacer(),
          Row(children: [block(1.4), const SizedBox(width: 5), block(1)]),
          const SizedBox(height: 5),
          Row(children: [block(1), const SizedBox(width: 5), block(1.4)]),
        ],
      ),
    );
  }
}
