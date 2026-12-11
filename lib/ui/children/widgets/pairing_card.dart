import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/toast.dart';
import '../../../data/models/child_profile.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';

/// QR code and pairing code the child uses to link their phone, or a button
/// to create a code when none is valid (with a backend, codes expire).
class PairingCard extends StatelessWidget {
  const PairingCard(
      {super.key, required this.child, required this.onCreateCode});

  final ChildProfile child;
  final VoidCallback onCreateCode;

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    Toast.show(L10n.current.pairingCodeCopied);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final code = child.hasLivePairingCode() ? child.pairingCode : null;
    final expires = child.pairingExpiresAt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.pairingLinkTitle(child.name), style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            l.pairingInstructions,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          if (code == null) ...[
            Text(l.pairingNoCode(child.name), style: textTheme.bodySmall),
            const SizedBox(height: 12),
            AppButton(
              label: l.pairingCreateCode,
              icon: AppIcon.plus,
              onPressed: onCreateCode,
            ),
          ] else ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.line),
                ),
                child: QrImageView(
                  data: code,
                  size: 168,
                  backgroundColor: Colors.white,
                  semanticsLabel: l.pairingQrLabel(child.name),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: colors.surfaceTint,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: colors.violetLine),
                    ),
                    // Codes are Latin letters and digits; keep them left-to-right.
                    child: SelectableText(
                      code,
                      textDirection: TextDirection.ltr,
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
                  label: l.commonCopy,
                  icon: AppIcon.copy,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _copyCode(code),
                ),
              ],
            ),
            if (expires != null) ...[
              const SizedBox(height: 10),
              Text(
                l.pairingExpiresAt(
                    Formatters.clockTime(expires.hour * 60 + expires.minute)),
                style: textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
