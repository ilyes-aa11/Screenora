import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/child_profile.dart';
import '../../state/family_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/page_intro.dart';
import '../widgets/svg_icon.dart';
import 'child_detail_screen.dart';
import 'widgets/add_child_dialog.dart';

/// The parent's list of child profiles.
class ChildrenScreen extends StatelessWidget {
  const ChildrenScreen({super.key});

  void _openChild(BuildContext context, String code) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChildDetailScreen(code: code)),
    );
  }

  Future<void> _addChild(BuildContext context) async {
    final family = context.read<FamilyController>();
    final name = await showAddChildDialog(context);
    if (name == null || !context.mounted) return;
    final child = await family.addChild(name);
    if (context.mounted) _openChild(context, child.code);
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watch<FamilyController>();
    final children = family.children;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        const PageIntro(
          eyebrow: 'Family space',
          title: 'Children',
          description: 'Set screen-time rules for each child and link their device.',
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Your children',
                count: children.length,
                trailing: AppButton(
                  label: 'Add child',
                  icon: AppIcon.plus,
                  onPressed: () => _addChild(context),
                ),
              ),
              const SizedBox(height: 6),
              if (children.isEmpty)
                const EmptyState(
                  icon: AppIcon.child,
                  title: 'No child profiles yet',
                  message: 'Add a child to set their screen-time rules and get a pairing code.',
                )
              else
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const CardDivider(),
                  _ChildTile(
                    child: children[i],
                    status: family.statusOf(children[i]),
                    onTap: () => _openChild(context, children[i].code),
                  ),
                ],
              const SizedBox(height: 10),
              const Footnote(
                'Until a backend is connected, family rules stay on this phone. '
                'They don’t sync to other devices or block apps.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChildTile extends StatelessWidget {
  const _ChildTile({required this.child, required this.status, required this.onTap});

  final ChildProfile child;
  final ChildStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final goal = child.dailyGoal > 0
        ? '${Formatters.duration(child.dailyGoal)} daily goal'
        : 'Unlimited';
    final (statusInk, statusBackground) = switch (status) {
      ChildStatus.active => (colors.sage, colors.sageSoft),
      ChildStatus.idle => (colors.warm, colors.warmSoft),
      ChildStatus.disconnected => (colors.muted, colors.surfaceTint),
    };

    return DetailRow(
      onTap: onTap,
      leading: Avatar(name: child.name, size: 40),
      title: child.name,
      subtitle: '$goal · ${child.limits.length} app rules',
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
