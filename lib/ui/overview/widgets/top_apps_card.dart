import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/tracked_app.dart';
import '../../../l10n/l10n.dart';
import '../../../state/navigation/navigation_cubit.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_card.dart';
import '../../widgets/feature_icon.dart';
import '../../widgets/svg_icon.dart';
import 'card_title.dart';

/// The four most-used apps today. Tapping one opens its limit.
class TopAppsCard extends StatelessWidget {
  const TopAppsCard({super.key, required this.apps, required this.readOnly});

  final List<TrackedApp> apps;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final navigation = context.read<NavigationCubit>();
    final topApps = [...apps]
      ..sort((a, b) => b.minutesUsed.compareTo(a.minutesUsed));

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CardTitle(
                  icon: AppIcon.apps,
                  title: context.l10n.topAppsTitle,
                  tone: Tone.warm,
                ),
              ),
              TextButton(
                onPressed: () => navigation.go(AppTab.appLimits),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.l10n.topAppsAll),
                    const SizedBox(width: 4),
                    const SvgIcon(AppIcon.arrow, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final app in topApps.take(4))
            _AppRow(
              app: app,
              onTap: () => navigation.go(
                AppTab.appLimits,
                editApp: readOnly ? null : app.name,
              ),
            ),
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({required this.app, required this.onTap});

  final TrackedApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          children: [
            AppBadge(app.appId),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.name, style: textTheme.titleSmall),
                  Text(l.category(app.category), style: textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.duration(app.minutesUsed),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (app.limitReached)
                  Text(
                    app.isBlocked ? l.commonBlocked : l.commonLimitReached,
                    style: TextStyle(
                      color: colors.alert,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 6),
            SvgIcon(AppIcon.chevron, size: 18, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
