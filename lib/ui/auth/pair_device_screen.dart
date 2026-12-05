import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/demo_data.dart';
import '../../l10n/l10n.dart';
import '../../state/session/session_cubit.dart';
import '../widgets/app_button.dart';
import '../widgets/feature_icon.dart';
import '../widgets/svg_icon.dart';

/// Links this phone to a child profile by scanning the parent's QR code
/// or typing the pairing code.
class PairDeviceScreen extends StatefulWidget {
  const PairDeviceScreen({super.key});

  @override
  State<PairDeviceScreen> createState() => _PairDeviceScreenState();
}

class _PairDeviceScreenState extends State<PairDeviceScreen> {
  final _code = TextEditingController();
  bool _cameraOpen = false;
  bool _handlingScan = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _pair(String code, {required String notFoundMessage}) async {
    if (code.trim().isEmpty) {
      setState(() => _error = context.l10n.pairEnterCode);
      return;
    }
    final paired = await context.read<SessionCubit>().pairDevice(code);
    if (!mounted) return;
    if (paired) {
      // The app behind this screen now shows the child's home.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() => _error = notFoundMessage);
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null || _handlingScan) return;
    _handlingScan = true;
    setState(() => _cameraOpen = false);
    await _pair(
      value,
      notFoundMessage: context.l10n.pairScanNotFound,
    );
    _handlingScan = false;
  }

  void _toggleCamera() {
    setState(() {
      _error = null;
      _cameraOpen = !_cameraOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: FeatureIcon(AppIcon.scan),
            ),
            const SizedBox(height: 14),
            Text(l.pairEyebrow, style: textTheme.labelSmall),
            const SizedBox(height: 6),
            Text(l.pairTitle, style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              l.pairSubtitle,
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 20),
            _ScannerWindow(
              cameraOpen: _cameraOpen,
              onDetect: _onDetect,
              onToggle: _toggleCamera,
            ),
            const SizedBox(height: 20),
            Text(l.pairCodeLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _code,
              maxLength: 32,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: l.pairCodeHint(DemoData.demoChildCode),
                counterText: '',
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (value) => _pair(
                value,
                notFoundMessage: l.pairCodeNotFound,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: colors.alert, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: l.pairLinkDevice,
              trailingIcon: AppIcon.arrow,
              expand: true,
              onPressed: () => _pair(
                _code.text,
                notFoundMessage: l.pairCodeNotFound,
              ),
            ),
            const SizedBox(height: 16),
            _DemoHint(text: l.pairDemoHint(DemoData.demoChildCode)),
          ],
        ),
      ),
    );
  }
}

class _ScannerWindow extends StatelessWidget {
  const _ScannerWindow({
    required this.cameraOpen,
    required this.onDetect,
    required this.onToggle,
  });

  final bool cameraOpen;
  final void Function(BarcodeCapture capture) onDetect;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(21),
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          color: colors.surfaceTint,
          border: Border.all(color: colors.violetLine),
          borderRadius: BorderRadius.circular(21),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (cameraOpen)
              MobileScanner(onDetect: onDetect)
            else
              Center(child: SvgIcon(AppIcon.qr, size: 72, color: colors.violetLine)),
            // Viewfinder frame.
            Center(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withAlpha(cameraOpen ? 220 : 0), width: 2),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: AppButton(
                label: cameraOpen ? context.l10n.pairStopCamera : context.l10n.pairOpenCamera,
                icon: AppIcon.camera,
                variant: AppButtonVariant.secondary,
                onPressed: onToggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The demo hint with the demo code in bold, wherever the translation puts it.
class _DemoHint extends StatelessWidget {
  const _DemoHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const code = DemoData.demoChildCode;
    final start = text.indexOf(code);
    final style = Theme.of(context).textTheme.bodySmall;
    if (start < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, start)),
          const TextSpan(text: code, style: TextStyle(fontWeight: FontWeight.w800)),
          TextSpan(text: text.substring(start + code.length)),
        ],
      ),
    );
  }
}
