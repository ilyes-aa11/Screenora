import 'package:flutter/material.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'app_button.dart';
import 'svg_icon.dart';

/// Asks the user to confirm an action. Resolves to `true` if confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.colors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        AppButton(
          label: cancelLabel ?? context.l10n.commonCancel,
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirmLabel,
          variant:
              destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks for a password before a sensitive action and runs [onSubmit] with it.
///
/// [onSubmit] returns `null` on success, which closes the dialog, or an error
/// message to show under the field (the dialog stays open to retry).
/// Resolves to `true` only if [onSubmit] succeeded.
Future<bool> showPasswordDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required Future<String?> Function(String password) onSubmit,
}) async {
  final done = await showDialog<bool>(
    context: context,
    builder: (context) => _PasswordDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      onSubmit: onSubmit,
    ),
  );
  return done ?? false;
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onSubmit,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Future<String?> Function(String password) onSubmit;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit(_password.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      backgroundColor: context.colors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.message),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                autofocus: true,
                enabled: !_busy,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l.accountPassword,
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? l.accountShowPassword
                        : l.accountHidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: SvgIcon(_obscure ? AppIcon.eye : AppIcon.eyeOff),
                  ),
                ),
                validator: (value) =>
                    (value ?? '').isEmpty ? l.authPasswordEmpty : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                      color: context.colors.alert, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        AppButton(
          label: l.commonCancel,
          variant: AppButtonVariant.secondary,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: widget.confirmLabel,
          variant: AppButtonVariant.danger,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}

/// Opens a scrollable bottom sheet that moves above the keyboard.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      // `useSafeArea` only guards the top and sides; keep content above the
      // system navigation buttons too.
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: builder(context),
        ),
      ),
    ),
  );
}
