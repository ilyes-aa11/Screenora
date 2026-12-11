import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/toast.dart';
import '../../data/models/child_profile.dart';
import '../../l10n/l10n.dart';
import '../../state/family/family_cubit.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/page_intro.dart';
import '../widgets/svg_icon.dart';
import 'child_detail_screen.dart';
import 'widgets/add_child_dialog.dart';
import '../home/home_refresh.dart';
import '../widgets/refreshable.dart';

/// The parent's list of child profiles.
class ChildrenScreen extends StatelessWidget {
  const ChildrenScreen({super.key});

  void _openChild(BuildContext context, String childId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
          builder: (_) => ChildDetailScreen(childId: childId)),
    );
  }

  Future<void> _addChild(BuildContext context) async {
    final family = context.read<FamilyCubit>();
    final name = await showAddChildDialog(context);
    if (name == null || !context.mounted) return;
    try {
      final child = await family.addChild(name);
      if (context.mounted) _openChild(context, child.id);
    } catch (_) {
      Toast.show(L10n.current.familySaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watch<FamilyCubit>().state;
    final children = family.children;
    final l = context.l10n;

    return Refreshable(
      onRefresh: () => HomeRefresh.run(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          PageIntro(
            eyebrow: l.childrenEyebrow,
            title: l.tabChildren,
            description: l.childrenDescription,
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: l.childrenYours,
                  count: children.length,
                  trailing: AppButton(
                    label: l.childrenAdd,
                    icon: AppIcon.plus,
                    onPressed: () => _addChild(context),
                  ),
                ),
                const SizedBox(height: 6),
                if (children.isEmpty)
                  EmptyState(
                    icon: AppIcon.child,
                    title: l.childrenEmptyTitle,
                    message: l.childrenEmptyMessage,
                  )
                else
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const CardDivider(),
                    _ChildTile(
                      child: children[i],
                      status: family.statusOf(children[i]),
                      onTap: () => _openChild(context, children[i].id),
                    ),
                  ],
                const SizedBox(height: 10),
                Footnote(l.childrenFootnote),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildTile extends StatelessWidget {
  const _ChildTile(
      {required this.child, required this.status, required this.onTap});

  final ChildProfile child;
  final ChildStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.l10n;
    final goal = child.dailyGoal > 0
        ? l.childrenDailyGoal(Formatters.duration(child.dailyGoal))
        : l.commonUnlimited;
    final (statusInk, statusBackground) = switch (status) {
      ChildStatus.active => (colors.sage, colors.sageSoft),
      ChildStatus.idle => (colors.warm, colors.warmSoft),
      ChildStatus.disconnected => (colors.muted, colors.surfaceTint),
    };

    return DetailRow(
      onTap: onTap,
      leading: Avatar(name: child.name, size: 40),
      title: child.name,
      subtitle: l.childrenAppRules(goal, child.limits.length),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusChip(
            label: status.label,
            foreground: statusInk,
            background: statusBackground,
          ),
          const SizedBox(width: 4),
          SvgIcon(AppIcon.chevron, size: 18, color: colors.muted),
        ],
      ),
    );
  }
}
