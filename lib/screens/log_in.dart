import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../api.dart';
import '../colors.dart';
import '../widgets/ui.dart';

const modes = ['Personal', 'Parent', 'Child'];
const modeIcons = [
  Icons.person_outline,
  Icons.shield_outlined,
  Icons.auto_awesome,
];

class AuthScreen extends StatefulWidget {
  const AuthScreen(this.api, this.onSignIn, {super.key});
  final Api api;
  final Future<void> Function(Json data) onSignIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final code = TextEditingController();
  int mode = 0;
  bool create = false;
  bool busy = false;
  bool hidden = true;
  String? error;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final child = mode == 2;
      final data = await widget.api.request(
        'POST',
        child ? '/join' : (create ? '/signup' : '/login'),
        child
            ? {'code': code.text.trim().toUpperCase()}
            : {
                'role': modes[mode].toLowerCase(),
                'email': email.text.trim(),
                'password': password.text,
                if (create) 'name': name.text.trim(),
              },
      );
      if (mounted) await widget.onSignIn(data);
    } catch (failure) {
      if (mounted) setState(() => error = errorText(failure));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> scan() async {
    var accepted = false;
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Scan Parent Pairing QR Code')),
          body: MobileScanner(
            onDetect: (capture) {
              for (final barcode in capture.barcodes) {
                final value = barcode.rawValue;
                if (!accepted &&
                    value != null &&
                    RegExp(r'^SCREENORA:[0-9A-F]{8}$').hasMatch(value)) {
                  accepted = true;
                  Navigator.pop(context, value.substring(10));
                  break;
                }
              }
            },
          ),
        ),
      ),
    );
    if (mounted && result != null) {
      code.text = result;
      await submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = mode == 2;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.spa_outlined, color: mint),
            SizedBox(width: 8),
            Text('Screenora'),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 17),
            child: Text(
              'TAKE CONTROL\nOF YOUR SCREENTIME',
              style: TextStyle(fontSize: 9, color: muted, letterSpacing: .6),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: PageList([
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(
                  child: CircleAvatar(
                    radius: 39,
                    backgroundColor: raised,
                    foregroundColor: mint,
                    child: Icon(Icons.spa_rounded, size: 41),
                  ),
                ),
              ),
              Center(
                child: Text(
                  child
                      ? 'Join your family'
                      : (create ? 'Begin your journey' : 'Welcome back'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              Text(
                child
                    ? 'Enter the pairing code shown on your parent’s device.'
                    : 'Choose your account mode to manage your screen time.',
                style: const TextStyle(color: muted),
                textAlign: TextAlign.center,
              ),
              ModePicker(
                labels: modes,
                icons: modeIcons,
                value: mode,
                onChanged: (value) {
                  if (!busy) {
                    setState(() {
                      mode = value;
                      error = null;
                    });
                  }
                },
              ),
              if (child) ...[
                const Text(
                  'Linking shares this device’s installed apps and screen time with the parent account.',
                  style: TextStyle(color: muted),
                ),
                TextField(
                  controller: code,
                  maxLength: 8,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Family Link Code',
                    hintText: 'E.g. C8D42F1A',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan Parent Pairing QR Code'),
                ),
              ] else ...[
                if (create)
                  TextField(
                    controller: name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.alternate_email),
                  ),
                ),
                TextField(
                  controller: password,
                  obscureText: hidden,
                  autofillHints: [
                    create ? AutofillHints.newPassword : AutofillHints.password,
                  ],
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    labelText: 'Master Password',
                    helperText: create
                        ? 'At least 8 characters with letters and numbers'
                        : null,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: hidden ? 'Show password' : 'Hide password',
                      onPressed: () => setState(() => hidden = !hidden),
                      icon: Icon(
                        hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ],
              if (error case final message?)
                Text(message, style: const TextStyle(color: coral)),
              FilledButton.icon(
                onPressed: busy ? null : submit,
                icon: const Icon(Icons.login),
                label: Text(
                  busy
                      ? 'Connecting…'
                      : child
                      ? 'Link This Device'
                      : create
                      ? 'Create Screenora Account'
                      : 'Sign In to Screenora',
                ),
              ),
              if (!child)
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          create = !create;
                          error = null;
                        }),
                  child: Text(
                    create
                        ? 'Already have an account? Log in'
                        : 'Create an account',
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
