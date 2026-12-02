import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icon.dart';
import '../../../state/screen_time_controller.dart';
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
    final screenTime = context.read<ScreenTimeController>();
    final both = !usageAccessGranted && !overlayAccessGranted;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: AppIcon.shield,
            title: both ? 'Finish setting up Screenora' : 'Allow access',
            tone: Tone.alert,
          ),
          if (!usageAccessGranted) ...[
            const SizedBox(height: 10),
            const Footnote(
              'Usage access lets Screenora measure how long you spend in each app. '
              'Until then, every app shows 0 minutes and no limit can run out.',
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Allow usage access',
              onPressed: screenTime.openUsageAccessSettings,
            ),
          ],
          if (!overlayAccessGranted) ...[
            const SizedBox(height: 14),
            const Footnote(
              '“Display over other apps” lets Screenora cover an app once its limit, '
              'or your daily screen limit, is used up.',
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Allow display over apps',
              variant: usageAccessGranted ? AppButtonVariant.primary : AppButtonVariant.secondary,
              onPressed: screenTime.openOverlaySettings,
            ),
          ],
        ],
      ),
    );
  }
}
