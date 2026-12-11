import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// Two small fields for entering a duration: `[02] hr : [30] min`.
///
/// Reports the total in minutes through [onChanged], capped at [maxHours].
class DurationInput extends StatefulWidget {
  const DurationInput({
    super.key,
    required this.minutes,
    required this.onChanged,
    this.maxHours = 12,
  });

  final int minutes;
  final ValueChanged<int> onChanged;
  final int maxHours;

  @override
  State<DurationInput> createState() => _DurationInputState();
}

class _DurationInputState extends State<DurationInput> {
  final _hours = TextEditingController();
  final _minutes = TextEditingController();
  final _hoursFocus = FocusNode();
  final _minutesFocus = FocusNode();

  int get _currentHours => widget.minutes ~/ 60;
  int get _currentMinutes => widget.minutes % 60;

  @override
  void initState() {
    super.initState();
    _syncText();
    _hoursFocus.addListener(() => _onFocusChange(_hoursFocus, _hours));
    _minutesFocus.addListener(() => _onFocusChange(_minutesFocus, _minutes));
  }

  @override
  void didUpdateWidget(DurationInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minutes != widget.minutes) _syncText();
  }

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    _hoursFocus.dispose();
    _minutesFocus.dispose();
    super.dispose();
  }

  /// Shows the value as two padded digits in any field not being typed in.
  void _syncText() {
    if (!_hoursFocus.hasFocus) _hours.text = _pad(_currentHours);
    if (!_minutesFocus.hasFocus) _minutes.text = _pad(_currentMinutes);
  }

  void _onFocusChange(FocusNode node, TextEditingController controller) {
    if (node.hasFocus) {
      controller.selection =
          TextSelection(baseOffset: 0, extentOffset: controller.text.length);
    } else {
      _syncText();
    }
  }

  void _emit({int? hours, int? minutes}) {
    final total = (hours ?? _currentHours) * 60 +
        min<int>(59, minutes ?? _currentMinutes);
    widget.onChanged(min<int>(widget.maxHours * 60, total));
  }

  static String _pad(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _UnitField(
          controller: _hours,
          focusNode: _hoursFocus,
          suffix: l.hoursUnit,
          onChanged: (text) => _emit(hours: int.tryParse(text) ?? 0),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(':',
              style: TextStyle(color: context.colors.muted, fontSize: 18)),
        ),
        _UnitField(
          controller: _minutes,
          focusNode: _minutesFocus,
          suffix: l.minutesUnit,
          onChanged: (text) => _emit(minutes: int.tryParse(text) ?? 0),
        ),
      ],
    );
  }
}

class _UnitField extends StatelessWidget {
  const _UnitField({
    required this.controller,
    required this.focusNode,
    required this.suffix,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String suffix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 54,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          suffix,
          style: TextStyle(
              color: context.colors.muted, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
