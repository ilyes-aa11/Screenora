import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/icons/app_icon.dart';
import '../../../l10n/l10n.dart';
import '../../../state/screen_time/screen_time_cubit.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/feature_icon.dart';
import 'card_title.dart';

/// Asks for the Android permissions Screenora is still missing:
/// usage access (to measure screen time) and "Display over other apps"
/// (to cover apps whose limit is used up).
///
/// Both are rechecked when the user comes back from Settings (see `HomeShell`).
class PermissionsCard extends StatelessWidget {
  const PermissionsCard({
    super.key,
    required this.usageAccessGranted,
    required this.overlayAccessGranted,
  });

  final bool usageAccessGranted;
  final bool overlayAccessGranted;

  @override
  Widget build(BuildContext context) {
    final screenTime = context.read<ScreenTimeCubit>();
    final both = !usageAccessGranted && !overlayAccessGranted;
    final l = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: AppIcon.shield,
            title: both ? l.permissionsFinishSetup : l.permissionsAllowAccess,
            tone: Tone.alert,
          ),
          if (!usageAccessGranted) ...[
            const SizedBox(height: 10),
            Footnote(l.permissionsUsageBody),
            const SizedBox(height: 12),
            AppButton(
              label: l.permissionsAllowUsage,
              onPressed: screenTime.openUsageAccessSettings,
            ),
          ],
          if (!overlayAccessGranted) ...[
            const SizedBox(height: 14),
            Footnote(l.permissionsOverlayBody),
            const SizedBox(height: 12),
            AppButton(
              label: l.permissionsAllowOverlay,
              variant: usageAccessGranted
                  ? AppButtonVariant.primary
                  : AppButtonVariant.secondary,
              onPressed: screenTime.openOverlaySettings,
            ),
          ],
        ],
      ),
    );
  }
}
