import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/tracked_app.dart';
import '../../../l10n/l10n.dart';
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
  /// Stands for "no category filter"; never a real category name.
  static const _allCategories = '';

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

  /// Case-insensitive match on name or category (stored or translated),
  /// word by word. Works for any script, so Arabic names can be searched too.
  List<TrackedApp> _visibleApps() {
    final l = context.l10n;
    final nonWord = RegExp(r'[^\p{L}\p{N}]', unicode: true);
    String clean(String value) => value.toLowerCase().replaceAll(nonWord, '');
    final terms = _search.text.trim().split(RegExp(r'\s+')).map(clean).where((t) => t.isNotEmpty);
    return widget.apps.where((app) {
      final inCategory = _category == _allCategories || app.category == _category;
      final matches = terms.every(
        (term) =>
            clean(app.name).contains(term) ||
            clean(app.category).contains(term) ||
            clean(l.category(app.category)).contains(term),
      );
      return inCategory && matches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.l10n;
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
                  hintText: l.appLimitsSearchHint,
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
                      label: Text(category == _allCategories ? l.categoryAll : l.category(category)),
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
                  title: l.appLimitsNoneFound,
                  message: l.appLimitsTryAnother,
                  action: AppButton(
                    label: l.appLimitsClearFilters,
                    variant: AppButtonVariant.secondary,
                    onPressed: _clearFilters,
                  ),
                )
              else ...[
                _AppGroup(
                  title: l.appLimitsActive,
                  icon: AppIcon.target,
                  apps: limited,
                  focusBlockedApps: widget.focusBlockedApps,
                  onEdit: _editable ? _openEditor : null,
                ),
                _AppGroup(
                  title: l.appLimitsWithout,
                  icon: AppIcon.apps,
                  apps: unlimited,
                  focusBlockedApps: widget.focusBlockedApps,
                  onEdit: _editable ? _openEditor : null,
                ),
              ],
              const SizedBox(height: 8),
              Footnote(l.appLimitsFootnote),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Footnote(context.l10n.appLimitsEmptySection),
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

  String _limitLabel(AppLocalizations l) {
    if (app.isBlocked) return l.commonBlocked;
    if (app.hasLimit) return Formatters.duration(app.limit!);
    return onEdit == null ? l.appLimitsNoLimit : l.appLimitsSetLimit;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final labelColor = app.isBlocked ? colors.alert : colors.ink;
    final l = context.l10n;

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
                        l.appLimitsBlockedByFocus,
                        style: TextStyle(
                          color: colors.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Text(
                      l.appLimitsUsed(
                        l.category(app.category),
                        Formatters.duration(app.minutesUsed),
                      ),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onEdit == null)
                Text(
                  _limitLabel(l),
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
                  label: Text(_limitLabel(l)),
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
