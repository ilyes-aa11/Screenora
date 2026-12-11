import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/tracked_app.dart';
import 'app_badge.dart';

/// Multi-select list of apps shown as tappable chips with logos.
class AppPicker extends StatelessWidget {
  const AppPicker({
    super.key,
    required this.apps,
    required this.selected,
    required this.onChanged,
  });

  final List<TrackedApp> apps;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  void _toggle(String name) {
    final next = {...selected};
    if (!next.remove(name)) next.add(name);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final app in apps)
          Builder(
            builder: (context) {
              final isSelected = selected.contains(app.name);
              return Material(
                color: isSelected ? colors.accentSoft : colors.paper,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                      color: isSelected ? colors.accent : colors.line),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _toggle(app.name),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 12, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppBadge(app.appId, size: 26),
                        const SizedBox(width: 8),
                        Text(
                          app.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isSelected ? colors.accentDark : colors.ink,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.check_rounded,
                              size: 16, color: colors.accentDark),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
