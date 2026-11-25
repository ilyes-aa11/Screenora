import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/session_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/brand_mark.dart';
import '../widgets/feature_icon.dart';
import 'pair_device_screen.dart';

enum _AuthMode { signUp, signIn }

/// Create an account or sign in. Also the entry point for linking a child device.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirm = TextEditingController();
  _AuthMode _mode = _AuthMode.signUp;
  String? _error;

  bool get _isSignUp => _mode == _AuthMode.signUp;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _passwordConfirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final session = context.read<SessionController>();
    await _attempt(
      () => _isSignUp
          ? session.signUp(_username.text, _email.text, _password.text)
          : session.signIn(_email.text, _password.text),
    );
  }

  Future<void> _signInWithGoogle() {
    return _attempt(context.read<SessionController>().signInWithGoogle);
  }

  Future<void> _attempt(Future<void> Function() request) async {
    setState(() => _error = null);
    try {
      await request();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  void _toggleMode() {
    setState(() {
      _mode = _isSignUp ? _AuthMode.signIn : _AuthMode.signUp;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final busy = context.select<SessionController, bool>((s) => s.isBusy);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BrandMark()),
            const SizedBox(height: 20),
            const _StoryBanner(),
            const SizedBox(height: 28),
            const Align(alignment: Alignment.centerLeft, child: FeatureIcon(AppIcon.spark)),
            const SizedBox(height: 14),
            Text('PERSONAL ACCOUNT', style: textTheme.labelSmall),
            const SizedBox(height: 6),
            Text(
              _isSignUp ? 'Create your account' : 'Welcome back',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              _isSignUp
                  ? 'A little more balance starts here.'
                  : 'Sign in to your Screenora workspace.',
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isSignUp) ...[
                    const _FieldLabel('Username'),
                    TextFormField(
                      controller: _username,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: const InputDecoration(hintText: 'Your name'),
                      validator: _validateUsername,
                    ),
                    const SizedBox(height: 14),
                  ],
                  const _FieldLabel('Email'),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'you@example.com'),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 14),
                  // password textField
                  const _FieldLabel('Password'),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    textInputAction: _isSignUp ? TextInputAction.next : TextInputAction.done,
                    onFieldSubmitted: _isSignUp ? null : (_) => _submit(),
                    decoration: const InputDecoration(hintText: 'Enter any demo password'),
                    validator: _validatePassword
                  ),
                  if (_isSignUp) ...[
                    const SizedBox(height: 14),
                    const _FieldLabel('Confirm password'),
                    TextFormField(
                      controller: _passwordConfirm,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(hintText: 'Re-enter your password'),
                      validator: _validatePasswordConfirm
                    ),
                  ],
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colors.alert, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            AppButton(
              label: _isSignUp ? 'Create account' : 'Sign in',
              trailingIcon: AppIcon.arrow,
              expand: true,
              onPressed: busy ? null : _submit,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Divider(color: colors.line)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: textTheme.bodySmall),
                ),
                Expanded(child: Divider(color: colors.line)),
              ],
            ),
            const SizedBox(height: 16),
            _GoogleButton(
              label: _isSignUp ? 'Sign up with Google' : 'Sign in with Google',
              onPressed: busy ? null : _signInWithGoogle,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isSignUp ? 'Already have an account?' : 'New to Screenora?',
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
                TextButton(
                  onPressed: _toggleMode,
                  child: Text(_isSignUp ? 'Sign in' : 'Sign up'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(color: colors.line),
            const SizedBox(height: 16),
            AppButton(
              label: 'Link a child device',
              icon: AppIcon.shield,
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PairDeviceScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _validateUsername(String? value) {
    final username = value ?? '';
    if (username.isEmpty) return 'Enter a username';
    if (username.length < 4) return 'Username must be at least 4 characters';
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(username)) {
      return 'Username can only contain letters, numbers, underscores, or hyphens';
    }
    return null;
  }

  static String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!email.contains('@')) return 'Enter a valid email';
    return null;
  }

  static String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter a password';
    if (password.length < 6) return 'Password must be at least 6 characters';
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password)) {
      return 'Password must contain at least one uppercase letter, one lowercase letter, and one number';
    }
    return null;
  }

  String? _validatePasswordConfirm(String? value) {
    final passwordConfirm = value ?? '';
    if (passwordConfirm.isEmpty) return 'Confirm your password';
    if (passwordConfirm != _password.text) return 'Passwords do not match';
    return null;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
    );
  }
}

/// The purple "More life. Less screen." banner.
class _StoryBanner extends StatelessWidget {
  const _StoryBanner();

  @override
  Widget build(BuildContext context) {
    final gradient = context.colors.focusGradient;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'A DIGITAL WELLBEING SPACE',
            style: TextStyle(
              color: Color(0xFFD9C6FF),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'More life.\nLess screen.',
            style: AppTheme.display(fontSize: 30, color: Colors.white, letterSpacing: -1.2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Build a little more balance into your day, one habit at a time.',
            style: TextStyle(color: Color(0xFFE6DCFA), height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  static const _logo = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
      '<path fill="#4285f4" d="M43.6 24.5c0-1.4-.1-2.8-.4-4.1H24v7.8h11a9.4 9.4 0 0 1-4.1 6.2v5h6.6c3.9-3.6 6.1-8.8 6.1-14.9Z"/>'
      '<path fill="#34a853" d="M24 44c5.5 0 10.1-1.8 13.5-4.6l-6.6-5c-1.8 1.2-4.1 1.9-6.9 1.9-5.3 0-9.8-3.6-11.4-8.4H5.8v5.2A20 20 0 0 0 24 44Z"/>'
      '<path fill="#fbbc05" d="M12.6 27.9a12 12 0 0 1 0-7.8v-5.2H5.8a20 20 0 0 0 0 18.2l6.8-5.2Z"/>'
      '<path fill="#ea4335" d="M24 11.7a11 11 0 0 1 7.7 3l5.8-5.8A19.3 19.3 0 0 0 24 4 20 20 0 0 0 5.8 14.9l6.8 5.2c1.6-4.8 6.1-8.4 11.4-8.4Z"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.string(_logo, width: 18, height: 18),
            const SizedBox(width: 10),
            Text(label),
          ],
        ),
      ),
    );
  }
}
