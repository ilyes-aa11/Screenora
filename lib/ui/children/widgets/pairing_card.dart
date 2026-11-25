import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/toast.dart';
import '../../../data/models/child_profile.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';

/// QR code and pairing code the child uses to link their phone.
class PairingCard extends StatelessWidget {
  const PairingCard({super.key, required this.child});

  final ChildProfile child;

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: child.code));
    Toast.show('Code copied.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Link ${child.name}’s device', style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'On the child’s phone, open Screenora, tap “Link a child device”, '
            'then scan this QR code or enter the pairing code.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.line),
              ),
              child: QrImageView(
                data: child.code,
                size: 168,
                backgroundColor: Colors.white,
                semanticsLabel: 'Pairing QR code for ${child.name}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: colors.surfaceTint,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: colors.violetLine),
                  ),
                  child: SelectableText(
                    child.code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: 'Copy',
                icon: AppIcon.copy,
                variant: AppButtonVariant.secondary,
                onPressed: _copyCode,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
