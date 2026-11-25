import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/toast.dart';
import '../../state/active_profile.dart';
import '../../state/family_controller.dart';
import '../../state/session_controller.dart';
import '../../state/settings_controller.dart';
import '../account/account_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/feature_icon.dart';
import '../widgets/page_intro.dart';
import '../widgets/svg_icon.dart';
import 'widgets/appearance_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _setFamilyEnabled(BuildContext context, bool enabled) async {
    final email = context.read<SessionController>().personal?.email;
    if (email == null) return;
    final settings = context.read<SettingsController>();
    final family = context.read<FamilyController>();
    await settings.setFamilyEnabled(email, enabled);
    if (enabled) {
      await family.addSampleChildIfEmpty();
      Toast.show('Children is now available in your navigation.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = ActiveProfile.watch(context);
    final settings = context.watch<SettingsController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        const PageIntro(
          eyebrow: 'Your space',
          title: 'Preferences',
          description: 'Make Screenora yours, from its colors to your reminders.',
        ),
        const AppearanceCard(),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: profile.isChild ? 'Your space' : 'Your personal space'),
              const SizedBox(height: 4),
              DetailRow(
                leading: Avatar(name: profile.name, size: 40),
                title: profile.name,
                subtitle: profile.isChild ? 'View child profile' : 'View and manage your profile',
                trailing: SvgIcon(AppIcon.chevron, size: 18, color: colors.muted),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AccountScreen()),
                ),
              ),
              if (profile.canEdit) ...[
                const CardDivider(),
                SwitchRow(
                  icon: AppIcon.bell,
                  title: 'Schedule reminders',
                  subtitle: 'Show upcoming schedules in your notification panel.',
                  value: settings.remindersEnabled,
                  onChanged: settings.setRemindersEnabled,
                ),
                const CardDivider(),
                SwitchRow(
                  icon: AppIcon.child,
                  tone: Tone.sage,
                  title: 'Add children to your account',
                  subtitle: 'Enable the Children tab to manage profiles, limits, and schedules.',
                  value: settings.familyEnabled,
                  onChanged: (enabled) => _setFamilyEnabled(context, enabled),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
