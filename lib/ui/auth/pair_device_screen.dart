import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/demo_data.dart';
import '../../state/session_controller.dart';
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
      setState(() => _error = 'Enter the pairing code from your parent.');
      return;
    }
    final paired = await context.read<SessionController>().pairDevice(code);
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
      notFoundMessage: 'That code isn’t available here. Ask your parent for their pairing code.',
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

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            const Align(alignment: Alignment.centerLeft, child: FeatureIcon(AppIcon.scan)),
            const SizedBox(height: 14),
            Text('CHILD ACCESS', style: textTheme.labelSmall),
            const SizedBox(height: 6),
            Text('Link your device', style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Scan the QR code your parent shows you, or enter their pairing code below.',
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 20),
            _ScannerWindow(
              cameraOpen: _cameraOpen,
              onDetect: _onDetect,
              onToggle: _toggleCamera,
            ),
            const SizedBox(height: 20),
            const Text('Pairing code', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _code,
              maxLength: 32,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'e.g. ${DemoData.demoChildCode}',
                counterText: '',
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (value) => _pair(
                value,
                notFoundMessage: 'That code wasn’t found. Check it with your parent.',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: colors.alert, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: 'Link device',
              trailingIcon: AppIcon.arrow,
              expand: true,
              onPressed: () => _pair(
                _code.text,
                notFoundMessage: 'That code wasn’t found. Check it with your parent.',
              ),
            ),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(
                style: textTheme.bodySmall,
                children: const [
                  TextSpan(text: 'Try '),
                  TextSpan(
                    text: DemoData.demoChildCode,
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: ' to preview a child account. Until a backend is connected, '
                        'family pairing only works on this device.',
                  ),
                ],
              ),
            ),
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
                label: cameraOpen ? 'Stop camera' : 'Open camera',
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
