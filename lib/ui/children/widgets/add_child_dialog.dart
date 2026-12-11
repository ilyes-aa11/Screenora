import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_button.dart';

/// Asks for a child's name. Resolves to the trimmed name, or `null` if cancelled.
Future<String?> showAddChildDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _AddChildDialog(),
  );
}

class _AddChildDialog extends StatefulWidget {
  const _AddChildDialog();

  @override
  State<_AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<_AddChildDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      backgroundColor: context.colors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title:
          Text(l.addChildTitle, style: Theme.of(context).textTheme.titleLarge),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 50,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
            labelText: l.addChildName, hintText: l.addChildNameHint),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        AppButton(
          label: l.commonCancel,
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: l.addChildCreate,
          onPressed: _name.text.trim().isEmpty ? null : _submit,
        ),
      ],
    );
  }
}
