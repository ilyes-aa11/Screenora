import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/tracked_app.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_button.dart';
import '../../widgets/common.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/duration_input.dart';

/// Set a daily allowance for one app, block it, or remove its rule.
class LimitEditorSheet extends StatefulWidget {
  const LimitEditorSheet(
      {super.key, required this.app, required this.onChanged});

  final TrackedApp app;

  /// Minutes for a time limit, `0` to block, `null` to remove the rule.
  final ValueChanged<int?> onChanged;

  static Future<void> show(
    BuildContext context, {
    required TrackedApp app,
    required ValueChanged<int?> onChanged,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => LimitEditorSheet(app: app, onChanged: onChanged),
    );
  }

  @override
  State<LimitEditorSheet> createState() => _LimitEditorSheetState();
}

class _LimitEditorSheetState extends State<LimitEditorSheet> {
  static const _maxMinutes = 12 * 60;

  late int _minutes = widget.app.hasTimeLimit ? widget.app.limit! : 30;

  void _finish(int? limit) {
    Navigator.of(context).pop();
    widget.onChanged(limit);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final textTheme = Theme.of(context).textTheme;
    final canSave = _minutes > 0 && _minutes <= _maxMinutes;
    final l = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppBadge(app.appId, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.limitEditorTitle(app.name),
                      style: textTheme.titleLarge),
                  Text(
                    l.limitEditorUsedToday(
                      l.category(app.category),
                      Formatters.duration(app.minutesUsed),
                    ),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l.limitEditorAllowance, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        DurationInput(
          minutes: _minutes,
          onChanged: (minutes) => setState(() => _minutes = minutes),
        ),
        const SizedBox(height: 10),
        Footnote(l.limitEditorNote),
        const SizedBox(height: 20),
        AppButton(
          label: l.limitEditorSave,
          expand: true,
          onPressed: canSave ? () => _finish(_minutes) : null,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (!app.isBlocked)
              Expanded(
                child: AppButton(
                  label: l.limitEditorBlock,
                  variant: AppButtonVariant.danger,
                  onPressed: () => _finish(0),
                ),
              ),
            if (!app.isBlocked && app.hasLimit) const SizedBox(width: 10),
            if (app.hasLimit)
              Expanded(
                child: AppButton(
                  label: app.isBlocked
                      ? l.limitEditorUnblock
                      : l.limitEditorRemove,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _finish(null),
                ),
              ),
          ],
        ),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.commonCancel),
          ),
        ),
      ],
    );
  }
}
