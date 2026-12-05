import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/focus_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../state/focus_timer_controller.dart';
import '../../../state/screen_time_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_picker.dart';
import '../../widgets/common.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/duration_input.dart';

/// Edits the focus length, notification muting and which apps to block.
class FocusSettingsSheet extends StatefulWidget {
  const FocusSettingsSheet({super.key, required this.initial});

  final FocusSettings initial;

  static Future<void> show(BuildContext context) {
    final current = context.read<ScreenTimeController>().focusSettings;
    return showAppSheet<void>(
      context,
      builder: (_) => FocusSettingsSheet(initial: current),
    );
  }

  @override
  State<FocusSettingsSheet> createState() => _FocusSettingsSheetState();
}

class _FocusSettingsSheetState extends State<FocusSettingsSheet> {
  late FocusSettings _draft = widget.initial;

  Future<void> _save() async {
    final screenTime = context.read<ScreenTimeController>();
    final timer = context.read<FocusTimerController>();
    Navigator.of(context).pop();
    timer.setLength(_draft.minutes);
    await screenTime.saveFocusSettings(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final apps = context.read<ScreenTimeController>().apps;
    final l = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.focusSettingsTitle, style: textTheme.titleLarge),
        const SizedBox(height: 18),
        Text(l.focusTimer, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        DurationInput(
          minutes: _draft.minutes,
          maxHours: 3,
          onChanged: (minutes) => setState(() => _draft = _draft.copyWith(minutes: minutes)),
        ),
        const SizedBox(height: 10),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _draft.muteNotifications,
          onChanged: (value) =>
              setState(() => _draft = _draft.copyWith(muteNotifications: value ?? false)),
          title: Text(l.focusHideNotifications),
        ),
        const SizedBox(height: 6),
        Text(l.focusAppsToBlock, style: textTheme.titleSmall),
        const SizedBox(height: 10),
        AppPicker(
          apps: apps,
          selected: _draft.blockedApps.toSet(),
          onChanged: (names) =>
              setState(() => _draft = _draft.copyWith(blockedApps: names.toList())),
        ),
        const SizedBox(height: 14),
        Footnote(l.focusDemoNote),
        const SizedBox(height: 18),
        AppButton(
          label: l.focusSave,
          expand: true,
          onPressed: _draft.minutes > 0 ? _save : null,
        ),
      ],
    );
  }
}
