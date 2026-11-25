import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';

/// Seven day circles (Mo–Su). Tappable when [onToggle] is set,
/// otherwise a read-only summary.
class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({super.key, required this.selected, this.onToggle});

  /// Selected days, 0 = Monday.
  final List<int> selected;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var day = 0; day < 7; day++)
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: Builder(
              builder: (context) {
                final active = selected.contains(day);
                final name = Formatters.weekdayNames[day];
                final circle = AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? colors.accent : colors.surfaceTint,
                    border: Border.all(color: active ? colors.accent : colors.line),
                  ),
                  child: Text(
                    name.substring(0, 2),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: active ? colors.buttonInk : colors.muted,
                    ),
                  ),
                );
                return Semantics(
                  label: '$name, ${active ? 'scheduled' : 'not scheduled'}',
                  button: onToggle != null,
                  child: onToggle == null
                      ? circle
                      : InkResponse(
                          onTap: () => onToggle!(day),
                          radius: 20,
                          child: circle,
                        ),
                );
              },
            ),
          ),
      ],
    );
  }
}
