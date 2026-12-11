import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/password_validation.dart';
import '../../core/utils/toast.dart';
import '../../data/models/session.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/session/session_cubit.dart';
import '../home/session_actions.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/svg_icon.dart';

/// Profile details and account actions (password, sign out, delete).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _passwordForm = GlobalKey<FormState>();
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _changingPassword = false;
  bool _savingPassword = false;
  bool _obscurePasswords = true;
  String? _passwordError;

  @override
  void dispose() {
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  /// Opens or closes the change-password form, always starting it empty.
  void _togglePasswordForm() {
    _oldPassword.clear();
    _newPassword.clear();
    _confirmPassword.clear();
    setState(() {
      _changingPassword = !_changingPassword;
      _obscurePasswords = true;
      _passwordError = null;
    });
  }

  Future<void> _savePassword() async {
    if (_savingPassword || !(_passwordForm.currentState?.validate() ?? false))
      return;
    final l = context.l10n;
    setState(() {
      _savingPassword = true;
      _passwordError = null;
    });
    final session = context.read<SessionCubit>();
    // A Google account without a password sets its first one.
    final hasPassword = session.state.personal?.hasPassword ?? true;
    try {
      await session.changePassword(
          hasPassword ? _oldPassword.text : null, _newPassword.text);
    } on AuthException catch (error) {
      if (mounted) setState(() => _passwordError = error.message);
      return;
    } catch (_) {
      // Network failures and other unexpected errors.
      if (mounted)
        setState(() => _passwordError = l.accountPasswordChangeFailed);
      return;
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
    if (!mounted) return;
    _togglePasswordForm();
    Toast.show(hasPassword ? l.accountPasswordChanged : l.accountPasswordSet);
  }

  String? _validateNewPassword(String? value) {
    final l = context.l10n;
    final error = PasswordValidation.newPassword(l, value);
    if (error != null) return error;
    final hasPassword =
        context.read<SessionCubit>().state.personal?.hasPassword ?? true;
    return hasPassword && value == _oldPassword.text
        ? l.accountPasswordSameAsOld
        : null;
  }

  /// Show/hide toggle placed in each password field; it reveals all three together.
  Widget _visibilityToggle(AppLocalizations l) {
    return IconButton(
      tooltip:
          _obscurePasswords ? l.accountShowPasswords : l.accountHidePasswords,
      onPressed: () => setState(() => _obscurePasswords = !_obscurePasswords),
      icon: SvgIcon(_obscurePasswords ? AppIcon.eye : AppIcon.eyeOff),
    );
  }

  Future<void> _confirmDelete() async {
    final l = context.l10n;
    final hasPassword =
        context.read<SessionCubit>().state.personal?.hasPassword ?? true;
    final confirmed = await showConfirmDialog(
      context,
      title: l.accountDeleteTitle,
      message: hasPassword
          ? l.accountDeleteMessage
          : '${l.accountDeleteMessage}\n\n${l.accountDeleteGoogleNote}',
      cancelLabel: l.accountKeep,
      confirmLabel: l.accountDelete,
    );
    if (!confirmed || !mounted) return;
    if (!hasPassword) return _deleteWithGoogle();

    final deleted = await showPasswordDialog(
      context,
      title: l.accountDeletePasswordTitle,
      message: l.accountDeletePasswordMessage,
      confirmLabel: l.accountDelete,
      onSubmit: (password) async {
        try {
          await SessionActions.deleteAccount(context, password);
          return null;
        } on AuthException catch (error) {
          return error.message;
        } catch (_) {
          // Network failures and other unexpected errors.
          return l.accountDeleteFailed;
        }
      },
    );
    if (!deleted || !mounted) return;
    SessionActions.resetUi(context);
    Toast.show(l.accountDeleted);
  }

  /// An account created with Google (no password) is confirmed by picking
  /// its Google account again.
  Future<void> _deleteWithGoogle() async {
    final l = context.l10n;
    try {
      await SessionActions.deleteAccount(context, null);
    } on AuthCancelled {
      return;
    } on AuthException catch (error) {
      Toast.show(error.message);
      return;
    } catch (_) {
      Toast.show(l.accountDeleteFailed);
      return;
    }
    if (!mounted) return;
    SessionActions.resetUi(context);
    Toast.show(l.accountDeleted);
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
      appBar:
          AppBar(title: Text(l.accountProfile, style: textTheme.titleLarge)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                      title: child != null
                          ? l.accountChildProfile
                          : l.accountDetails),
                  const SizedBox(height: 8),
                  _DetailLine(label: l.accountName, value: profile.name),
                  if (child != null)
                    _DetailLine(
                        label: l.accountParentEmail, value: child.parentEmail)
                  else if (account != null) ...[
                    _DetailLine(label: l.accountEmail, value: account.email),
                    _DetailLine(
                      label: l.accountPassword,
                      value: account.hasPassword
                          ? '••••••••'
                          : l.accountNoPassword,
                      action: TextButton(
                        onPressed: _togglePasswordForm,
                        child: Text(
                          _changingPassword
                              ? l.commonCancel
                              : (account.hasPassword
                                  ? l.accountChangePassword
                                  : l.accountSetPassword),
                        ),
                      ),
                    ),
                  ],
                  if (_changingPassword) ...[
                    const SizedBox(height: 8),
                    Form(
                      key: _passwordForm,
                      child: Column(
                        children: [
                          if (account?.hasPassword ?? true) ...[
                            TextFormField(
                              controller: _oldPassword,
                              obscureText: _obscurePasswords,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l.accountCurrentPassword,
                                hintText: l.accountCurrentPasswordHint,
                                suffixIcon: _visibilityToggle(l),
                              ),
                              validator: (value) => (value ?? '').isEmpty
                                  ? l.authPasswordEmpty
                                  : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _newPassword,
                            obscureText: _obscurePasswords,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: l.accountNewPassword,
                              hintText: l.accountNewPasswordHint,
                              suffixIcon: _visibilityToggle(l),
                            ),
                            validator: _validateNewPassword,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmPassword,
                            obscureText: _obscurePasswords,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: l.accountConfirmNewPassword,
                              hintText: l.accountConfirmNewPasswordHint,
                              suffixIcon: _visibilityToggle(l),
                            ),
                            validator: (value) =>
                                PasswordValidation.confirmation(
                                    l, value, _newPassword.text),
                            onFieldSubmitted: (_) => _savePassword(),
                          ),
                        ],
                      ),
                    ),
                    if (_passwordError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _passwordError!,
                        style: TextStyle(
                            color: context.colors.alert,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(height: 12),
                    AppButton(
                      label: l.accountSavePassword,
                      onPressed: _savingPassword ? null : _savePassword,
                    ),
                  ],
                  if (child != null) ...[
                    const SizedBox(height: 8),
                    Footnote(l.accountParentManages),
                  ],
                ],
              ),
            ),
            // A paired child can't unlink or sign out: only the parent can.
            if (account != null) ...[
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: l.accountActions),
                    const SizedBox(height: 12),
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
                    ),
                  ],
                ),
              ),
            ],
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
      decoration:
          BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(
                    color: colors.muted, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          // Flexible so a long label (e.g. French) wraps instead of overflowing.
          if (action != null) Flexible(child: action!),
        ],
      ),
    );
  }
}
