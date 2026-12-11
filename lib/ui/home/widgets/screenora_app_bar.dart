import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../state/active_profile.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/common.dart';
import '../../widgets/svg_icon.dart';
import '../visible_notifications.dart';
import 'notifications_sheet.dart';
import 'profile_sheet.dart';

/// Top bar: logo, account type, notifications bell and profile button.
class ScreenoraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ScreenoraAppBar({super.key, required this.profile});

  final ActiveProfile profile;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final unread =
        watchVisibleNotifications(context).where((n) => !n.read).length;
    final showAccountChip = MediaQuery.sizeOf(context).width >= 400;

    return AppBar(
      toolbarHeight: 68,
      titleSpacing: 20,
      shape: Border(bottom: BorderSide(color: colors.line)),
      title: Row(
        children: [
          const BrandMark(size: 32),
          if (showAccountChip) ...[
            const Spacer(),
            StatusChip(
              label: profile.accountLabel,
              icon: profile.isChild || profile.familyEnabled
                  ? AppIcon.shield
                  : AppIcon.user,
              foreground: colors.ink,
              background: colors.paper,
            ),
          ],
        ],
      ),
      actions: [
        IconButton(
          tooltip: context.l10n.notificationsTitle,
          onPressed: () => NotificationsSheet.show(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            smallSize: 8,
            backgroundColor: const Color(0xFF815DE2),
            child: SvgIcon(AppIcon.bell, color: colors.ink),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 14),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => ProfileSheet.show(context, profile),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Avatar(name: profile.name, size: 34),
                  const SizedBox(width: 2),
                  SvgIcon(AppIcon.down, size: 16, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
