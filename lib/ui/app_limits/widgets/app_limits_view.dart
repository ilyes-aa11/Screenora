import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/tracked_app.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_button.dart';
import '../../widgets/common.dart';
import '../../widgets/svg_icon.dart';
import '../../widgets/usage_meter.dart';
import 'daily_goal_card.dart';
import 'limit_editor_sheet.dart';

/// Daily goal plus a searchable list of apps and their limits.
///
/// Used for the parent's own rules (App limits tab) and for each child
/// (child detail screen). Leave the callbacks `null` for a read-only view.
class AppLimitsView extends StatefulWidget {
  const AppLimitsView({
    super.key,
    required this.apps,
    required this.totalMinutes,
    required this.dailyGoal,
    this.onGoalChanged,
    this.onLimitChanged,
    this.focusBlockedApps = const [],
    this.initialEditApp,
  });

  final List<TrackedApp> apps;
  final int totalMinutes;
  final int dailyGoal;
  final ValueChanged<int>? onGoalChanged;

  /// Called with `null` to remove a rule and `0` to block the app.
  final void Function(TrackedApp app, int? limit)? onLimitChanged;
  final List<String> focusBlockedApps;

  /// Opens this app's editor as soon as the view appears.
  final String? initialEditApp;

  @override
  State<AppLimitsView> createState() => _AppLimitsViewState();
}

class _AppLimitsViewState extends State<AppLimitsView> {
  static const _allCategories = 'All apps';

  final _search = TextEditingController();
  String _category = _allCategories;

  bool get _editable => widget.onLimitChanged != null;

  @override
  void initState() {
    super.initState();
    final appName = widget.initialEditApp;
    if (appName != null && _editable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final app = widget.apps.where((a) => a.name == appName).firstOrNull;
        if (mounted && app != null) _openEditor(app);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openEditor(TrackedApp app) {
    LimitEditorSheet.show(
      context,
      app: app,
      onChanged: (limit) => widget.onLimitChanged?.call(app, limit),
    );
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _category = _allCategories);
  }

  /// Case- and accent-insensitive match on name or category, word by word.
  List<TrackedApp> _visibleApps() {
    String clean(String value) => value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    final terms = _search.text.trim().split(RegExp(r'\s+')).map(clean).where((t) => t.isNotEmpty);
    return widget.apps.where((app) {
      final inCategory = _category == _allCategories || app.category == _category;
      final matches = terms.every(
        (term) => clean(app.name).contains(term) || clean(app.category).contains(term),
      );
      return inCategory && matches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categories = [_allCategories, ...{for (final app in widget.apps) app.category}];
    final visible = _visibleApps();
    final limited = visible.where((app) => app.hasLimit).toList();
    final unlimited = visible.where((app) => !app.hasLimit).toList();

    return Column(
      children: [
        DailyGoalCard(
          totalMinutes: widget.totalMinutes,
          dailyGoal: widget.dailyGoal,
          onChanged: widget.onGoalChanged,
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Find an app…',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SvgIcon(AppIcon.search, size: 18, color: colors.muted),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = category),
                      selectedColor: colors.accentSoft,
                      backgroundColor: colors.paper,
                      side: BorderSide(color: colors.line),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: _category == category ? colors.accentDark : colors.muted,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              if (visible.isEmpty)
                EmptyState(
                  icon: AppIcon.search,
                  title: 'No apps found',
                  message: 'Try another name or category.',
                  action: AppButton(
                    label: 'Clear filters',
                    variant: AppButtonVariant.secondary,
                    onPressed: _clearFilters,
                  ),
                )
              else ...[
                _AppGroup(
                  title: 'Active limits',
                  icon: AppIcon.target,
                  apps: limited,
                  focusBlockedApps: widget.focusBlockedApps,
                  onEdit: _editable ? _openEditor : null,
                ),
                _AppGroup(
                  title: 'Apps without limits',
                  icon: AppIcon.apps,
                  apps: unlimited,
                  focusBlockedApps: widget.focusBlockedApps,
                  onEdit: _editable ? _openEditor : null,
                ),
              ],
              const SizedBox(height: 8),
              const Footnote(
                'When an app’s limit or your daily limit is used up, Screenora covers the app '
                'until tomorrow. This needs usage access and “Display over other apps”.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppGroup extends StatelessWidget {
  const _AppGroup({
    required this.title,
    required this.icon,
    required this.apps,
    required this.focusBlockedApps,
    required this.onEdit,
  });

  final String title;
  final AppIcon icon;
  final List<TrackedApp> apps;
  final List<String> focusBlockedApps;
  final ValueChanged<TrackedApp>? onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title, icon: icon, count: apps.length),
          if (apps.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Footnote('No apps in this section.'),
            ),
          for (var i = 0; i < apps.length; i++) ...[
            if (i > 0) const CardDivider(),
            _AppLimitRow(
              app: apps[i],
              blockedByFocus: focusBlockedApps.contains(apps[i].name),
              onEdit: onEdit == null ? null : () => onEdit!(apps[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppLimitRow extends StatelessWidget {
  const _AppLimitRow({required this.app, required this.blockedByFocus, required this.onEdit});

  final TrackedApp app;
  final bool blockedByFocus;
  final VoidCallback? onEdit;

  String get _limitLabel {
    if (app.isBlocked) return 'Blocked';
    if (app.hasLimit) return Formatters.duration(app.limit!);
    return onEdit == null ? 'No limit' : 'Set limit';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final labelColor = app.isBlocked ? colors.alert : colors.ink;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              AppBadge(app.appId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.name, style: textTheme.titleSmall),
                    if (blockedByFocus)
                      Text(
                        'Blocked during focus',
                        style: TextStyle(
                          color: colors.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Text(
                      '${app.category} · ${Formatters.duration(app.minutesUsed)} used',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onEdit == null)
                Text(
                  _limitLabel,
                  style: TextStyle(fontWeight: FontWeight.w800, color: labelColor),
                )
              else
                OutlinedButton.icon(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    foregroundColor: labelColor,
                  ),
                  icon: SvgIcon(
                    app.hasLimit ? AppIcon.sliders : AppIcon.plus,
                    size: 16,
                    color: labelColor,
                  ),
                  label: Text(_limitLabel),
                ),
            ],
          ),
          if (app.hasTimeLimit) ...[
            const SizedBox(height: 10),
            UsageMeter(used: app.minutesUsed, limit: app.limit!),
          ],
        ],
      ),
    );
  }
}
