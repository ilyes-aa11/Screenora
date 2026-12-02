import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/toast.dart';
import '../../state/active_profile.dart';
import '../../state/session_controller.dart';
import '../home/session_actions.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';

/// Profile details and account actions (password, sign out, delete).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _newPassword = TextEditingController();
  bool _changingPassword = false;

  @override
  void dispose() {
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_newPassword.text.isEmpty) return;
    await context.read<SessionController>().changePassword(_newPassword.text);
    _newPassword.clear();
    if (mounted) setState(() => _changingPassword = false);
    Toast.show('Demo password change complete. No password was stored.');
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete account?',
      message: 'Delete this demo profile and its child profiles from this device?',
      cancelLabel: 'Keep account',
      confirmLabel: 'Delete account',
    );
    if (confirmed && mounted) await SessionActions.deleteAccount(context);
  }

  Future<void> _confirmUnlink() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Unlink this device?',
      message: 'You’ll need your parent’s pairing code to link it again.',
      confirmLabel: 'Unlink device',
    );
    if (confirmed && mounted) await SessionActions.signOut(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ActiveProfile.watch(context);
    final account = context.watch<SessionController>().personal;
    final child = profile.pairedChild;

    return Scaffold(
      appBar: AppBar(title: Text('Profile', style: textTheme.titleLarge)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: child != null ? 'Your child profile' : 'Account details'),
                  const SizedBox(height: 8),
                  _DetailLine(label: 'Name', value: profile.name),
                  if (child != null)
                    _DetailLine(label: 'Parent’s email', value: child.parentEmail)
                  else if (account != null) ...[
                    _DetailLine(label: 'Email', value: account.email),
                    _DetailLine(
                      label: 'Password',
                      value: '••••••••',
                      action: TextButton(
                        onPressed: () => setState(() => _changingPassword = !_changingPassword),
                        child: Text(_changingPassword ? 'Cancel' : 'Change password'),
                      ),
                    ),
                  ],
                  if (_changingPassword) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _newPassword,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New demo password',
                        hintText: 'Use a placeholder password',
                      ),
                      onSubmitted: (_) => _savePassword(),
                    ),
                    const SizedBox(height: 12),
                    AppButton(label: 'Save demo password', onPressed: _savePassword),
                  ],
                  if (child != null) ...[
                    const SizedBox(height: 8),
                    const Footnote('Your parent manages your profile and screen-time settings.'),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Account actions'),
                  const SizedBox(height: 12),
                  if (account != null)
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Sign out',
                            variant: AppButtonVariant.secondary,
                            onPressed: () => SessionActions.signOut(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            label: 'Delete account',
                            variant: AppButtonVariant.danger,
                            onPressed: _confirmDelete,
                          ),
                        ),
                      ],
                    )
                  else
                    AppButton(
                      label: 'Unlink this device',
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      onPressed: _confirmUnlink,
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

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value, this.action});

  final String label;
  final String value;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: colors.muted, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
