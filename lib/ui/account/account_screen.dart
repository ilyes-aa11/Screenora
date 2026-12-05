import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/toast.dart';
import '../../data/models/session.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/session/session_cubit.dart';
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
    await context.read<SessionCubit>().changePassword(_newPassword.text);
    _newPassword.clear();
    if (mounted) setState(() => _changingPassword = false);
    Toast.show(L10n.current.accountPasswordChanged);
  }

  Future<void> _confirmDelete() async {
    final l = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l.accountDeleteTitle,
      message: l.accountDeleteMessage,
      cancelLabel: l.accountKeep,
      confirmLabel: l.accountDelete,
    );
    if (confirmed && mounted) await SessionActions.deleteAccount(context);
  }

  Future<void> _confirmUnlink() async {
    final l = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l.accountUnlinkTitle,
      message: l.accountUnlinkMessage,
      confirmLabel: l.accountUnlinkConfirm,
    );
    if (confirmed && mounted) await SessionActions.signOut(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ActiveProfile.watch(context);
    final account = context.select<SessionCubit, PersonalSession?>(
      (cubit) => cubit.state.personal,
    );
    final child = profile.pairedChild;
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.accountProfile, style: textTheme.titleLarge)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: child != null ? l.accountChildProfile : l.accountDetails),
                  const SizedBox(height: 8),
                  _DetailLine(label: l.accountName, value: profile.name),
                  if (child != null)
                    _DetailLine(label: l.accountParentEmail, value: child.parentEmail)
                  else if (account != null) ...[
                    _DetailLine(label: l.accountEmail, value: account.email),
                    _DetailLine(
                      label: l.accountPassword,
                      value: '••••••••',
                      action: TextButton(
                        onPressed: () => setState(() => _changingPassword = !_changingPassword),
                        child: Text(_changingPassword ? l.commonCancel : l.accountChangePassword),
                      ),
                    ),
                  ],
                  if (_changingPassword) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _newPassword,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l.accountNewPassword,
                        hintText: l.accountNewPasswordHint,
                      ),
                      onSubmitted: (_) => _savePassword(),
                    ),
                    const SizedBox(height: 12),
                    AppButton(label: l.accountSavePassword, onPressed: _savePassword),
                  ],
                  if (child != null) ...[
                    const SizedBox(height: 8),
                    Footnote(l.accountParentManages),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: l.accountActions),
                  const SizedBox(height: 12),
                  if (account != null)
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l.commonSignOut,
                            variant: AppButtonVariant.secondary,
                            onPressed: () => SessionActions.signOut(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            label: l.accountDelete,
                            variant: AppButtonVariant.danger,
                            onPressed: _confirmDelete,
                          ),
                        ),
                      ],
                    )
                  else
                    AppButton(
                      label: l.accountUnlinkDevice,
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
