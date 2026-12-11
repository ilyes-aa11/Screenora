import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../state/settings/settings_cubit.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';

/// Picks the app language: the phone's language, English, Arabic or French.
class LanguageCard extends StatelessWidget {
  const LanguageCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final settings = context.read<SettingsCubit>();
    final selected = context
        .select<SettingsCubit, AppLanguage>((cubit) => cubit.state.language);

    // What "Phone language" resolves to right now (English if the phone's
    // language isn't supported).
    final deviceLocales = View.of(context).platformDispatcher.locales;
    final deviceLanguage = AppLanguage.fromCode(
      resolveAppLocale(deviceLocales, AppLocalizations.supportedLocales)
          .languageCode,
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FeatureIcon(AppIcon.globe, tone: Tone.sage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.languageSectionTitle, style: textTheme.titleMedium),
                    Text(l.languageSectionSubtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final language in AppLanguage.values) ...[
            if (language != AppLanguage.values.first) const CardDivider(),
            _LanguageOption(
              title: l.languageName(language),
              subtitle: language == AppLanguage.system
                  ? l.languageSystemDetail(l.languageName(deviceLanguage))
                  : null,
              selected: selected == language,
              onTap: () => settings.setLanguage(language),
            ),
          ],
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall),
                    if (subtitle != null)
                      Text(subtitle!, style: textTheme.bodySmall),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colors.accent : Colors.transparent,
                  border: Border.all(
                      color: selected ? colors.accent : colors.line,
                      width: 1.5),
                ),
                child: selected
                    ? SvgIcon(AppIcon.check, size: 14, color: colors.buttonInk)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
