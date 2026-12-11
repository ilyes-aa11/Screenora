import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/toast.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/family/family_cubit.dart';
import '../../state/session/session_cubit.dart';
import '../../state/settings/settings_cubit.dart';
import '../account/account_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/feature_icon.dart';
import '../widgets/page_intro.dart';
import '../widgets/svg_icon.dart';
import 'widgets/appearance_card.dart';
import 'widgets/language_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _setFamilyEnabled(BuildContext context, bool enabled) async {
    final session = context.read<SessionCubit>();
    final email = session.state.personal?.email;
    if (email == null) return;
    final family = context.read<FamilyCubit>();
    try {
      // Saved on the account; with a backend this also renews the token.
      await session.setParentalMode(enabled);
      if (enabled) {
        await family.loadForParent(email);
        Toast.show(L10n.current.settingsChildrenEnabled);
      } else {
        family.clear();
      }
    } catch (_) {
      Toast.show(L10n.current.familyModeFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = ActiveProfile.watch(context);
    final settings = context.read<SettingsCubit>();
    final prefs = context.watch<SettingsCubit>().state;
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        PageIntro(
          eyebrow: l.settingsEyebrow,
          title: l.settingsTitle,
          description: l.settingsDescription,
        ),
        const AppearanceCard(),
        const SizedBox(height: 16),
        const LanguageCard(),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: profile.isChild
                    ? l.settingsYourSpace
                    : l.settingsYourPersonalSpace,
              ),
              const SizedBox(height: 4),
              DetailRow(
                leading: Avatar(name: profile.name, size: 40),
                title: profile.name,
                subtitle: profile.isChild
                    ? l.settingsViewChildProfile
                    : l.settingsViewProfile,
                trailing:
                    SvgIcon(AppIcon.chevron, size: 18, color: colors.muted),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const AccountScreen()),
                ),
              ),
              if (profile.canEdit) ...[
                const CardDivider(),
                SwitchRow(
                  icon: AppIcon.bell,
                  title: l.settingsReminders,
                  subtitle: l.settingsRemindersDetail,
                  value: prefs.remindersEnabled,
                  onChanged: settings.setRemindersEnabled,
                ),
                const CardDivider(),
                SwitchRow(
                  icon: AppIcon.child,
                  tone: Tone.sage,
                  title: l.settingsFamily,
                  subtitle: l.settingsFamilyDetail,
                  value: profile.familyEnabled,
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
