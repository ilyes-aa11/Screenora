import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../state/active_profile.dart';
import '../../../state/navigation/navigation_cubit.dart';
import '../../widgets/common.dart';
import '../../widgets/svg_icon.dart';
import '../session_actions.dart';

/// Small sheet opened from the avatar: who is signed in, preferences, sign out.
class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key, required this.profile});

  final ActiveProfile profile;

  static Future<void> show(BuildContext context, ActiveProfile profile) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) =>
          SafeArea(top: false, child: ProfileSheet(profile: profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Avatar(name: profile.name, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: textTheme.titleLarge),
                    Text(profile.accountLabel, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const CardDivider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SvgIcon(AppIcon.settings, color: colors.accent),
            title: Text(
              l.profileSheetPreferences,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: SvgIcon(AppIcon.chevron, color: colors.muted),
            onTap: () {
              Navigator.of(context).pop();
              context.read<NavigationCubit>().go(AppTab.settings);
            },
          ),
          if (!profile.isChild)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SvgIcon(AppIcon.logout, color: colors.alert),
              title: Text(
                l.commonSignOut,
                style:
                    TextStyle(fontWeight: FontWeight.w700, color: colors.alert),
              ),
              onTap: () => SessionActions.signOut(context),
            ),
        ],
      ),
    );
  }
}
