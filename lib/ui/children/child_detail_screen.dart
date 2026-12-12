import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/toast.dart';
import '../../data/models/child_profile.dart';
import '../../data/models/tracked_app.dart';
import '../../l10n/l10n.dart';
import '../../state/family/family_cubit.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../app_limits/app_limits_screen.dart';
import '../app_limits/widgets/app_limits_view.dart';
import '../schedules/widgets/schedules_section.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import 'widgets/pairing_card.dart';
import '../home/home_refresh.dart';
import '../widgets/refreshable.dart';

/// Everything a parent manages for one child, in three tabs that stay in
/// reach: app limits, schedules, and the device (pairing, alerts, sign-out).
class ChildDetailScreen extends StatefulWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final String childId;

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  @override
  void initState() {
    super.initState();
    final family = context.read<FamilyCubit>();
    final child = family.state.findChild(widget.childId);
    if (child != null) _guard(family.loadChildApps(child));
  }

  /// Pull-to-refresh: the child's status and rules, then the apps on their phone.
  Future<void> _refresh(ChildProfile child) async {
    final family = context.read<FamilyCubit>();
    await HomeRefresh.run(context);
    await _guard(
        family.loadChildApps(family.state.findChild(child.id) ?? child));
  }

  /// Runs a save and tells the parent if it didn't go through.
  Future<void> _guard(Future<void> action) async {
    try {
      await action;
    } catch (_) {
      Toast.show(L10n.current.familySaveFailed);
    }
  }

  Future<void> _signChildOut(ChildProfile child) async {
    final l = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l.childSignOutTitle(child.name),
      message: l.childSignOutMessage,
      confirmLabel: l.childSignOut,
    );
    if (!confirmed || !mounted) return;
    final family = context.read<FamilyCubit>();
    await _guard(family.signChildOut(child.id));
    // The phone is gone, so its app list is too.
    final updated = family.state.findChild(child.id);
    if (updated != null) await _guard(family.loadChildApps(updated));
  }

  Future<void> _removeChild(ChildProfile child) async {
    final l = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l.childRemoveTitle(child.name),
      message: l.childRemoveMessage(child.name),
      confirmLabel: l.childRemove,
    );
    if (!confirmed || !mounted) return;
    final family = context.read<FamilyCubit>();
    Navigator.of(context).pop();
    await _guard(family.removeChild(child.id));
  }

  @override
  Widget build(BuildContext context) {
    // The child's phone just paired (picked up by the periodic refresh):
    // fetch the apps it reported so limits can be set.
    return BlocListener<FamilyCubit, FamilyState>(
      listenWhen: (before, after) =>
          before.findChild(widget.childId)?.linked == false &&
          after.findChild(widget.childId)?.linked == true,
      listener: (context, state) {
        final child = state.findChild(widget.childId);
        if (child != null)
          _guard(context.read<FamilyCubit>().loadChildApps(child));
      },
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final family = context.read<FamilyCubit>();
    final familyState = context.watch<FamilyCubit>().state;
    final child = familyState.findChild(widget.childId);
    final l = context.l10n;

    if (child == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.childNoLongerExists)),
      );
    }

    final usage = context.watch<ScreenTimeCubit>().state.apps;
    // Apps on the child's phone when the repository knows them (no usage data);
    // otherwise (offline, same phone) this device's apps.
    final known = familyState.childApps.containsKey(child.id);
    final reported = familyState.childApps[child.id];
    final source = known && reported != null
        ? reported
        : (known ? usage : const <TrackedApp>[]);
    final childApps = [
      for (final app in source) app.withLimit(child.limits[app.appId])
    ];
    final total = childApps.fold<int>(0, (sum, app) => sum + app.minutesUsed);

    final colors = context.colors;
    return DefaultTabController(
      length: 3,
      // Until a phone is linked, pairing it comes first.
      initialIndex: child.linked ? 0 : 2,
      child: Scaffold(
        appBar: AppBar(
          title:
              Text(child.name, style: Theme.of(context).textTheme.titleLarge),
          bottom: TabBar(
            labelColor: colors.accent,
            unselectedLabelColor: colors.muted,
            indicatorColor: colors.accent,
            dividerColor: colors.line,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            tabs: [
              _tab(l.tabAppLimits),
              _tab(l.tabSchedules),
              _tab(l.childTabDevice),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              _TabPage(
                onRefresh: () => _refresh(child),
                children: [
                  if (known && childApps.isEmpty) ...[
                    Footnote(l.childAppsPending(child.name)),
                    const SizedBox(height: 8),
                  ],
                  AppLimitsView(
                    apps: childApps,
                    totalMinutes: total,
                    dailyGoal: child.dailyGoal,
                    onGoalChanged: (goal) =>
                        _guard(family.setDailyGoal(child, goal)),
                    onLimitChanged: (app, limit) async {
                      try {
                        await family.setAppLimit(child, app.appId, limit);
                        Toast.show(limitSavedMessage(app.name, limit));
                      } catch (_) {
                        Toast.show(L10n.current.familySaveFailed);
                      }
                    },
                  ),
                ],
              ),
              _TabPage(
                onRefresh: () => _refresh(child),
                children: [
                  SchedulesSection(
                    title: l.childSchedules(child.name),
                    schedules: child.schedules,
                    onChanged: (schedules) =>
                        _guard(family.saveSchedules(child, schedules)),
                  ),
                ],
              ),
              _TabPage(
                onRefresh: () => _refresh(child),
                children: [
                  if (!child.linked || child.hasLivePairingCode()) ...[
                    PairingCard(
                      child: child,
                      onCreateCode: () =>
                          _guard(family.regeneratePairingCode(child.id)),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _deviceControls(child),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A tab that shrinks its label rather than cutting it off.
  static Widget _tab(String label) =>
      Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)));

  Widget _deviceControls(ChildProfile child) {
    final family = context.read<FamilyCubit>();
    final l = context.l10n;
    final deviceName = child.deviceName;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: l.childDeviceControls),
          if (child.linked && deviceName != null) ...[
            Footnote(l.childLinkedDevice(deviceName)),
            const SizedBox(height: 8),
          ],
          SwitchRow(
            icon: AppIcon.bell,
            title: l.childDeviceAlerts,
            subtitle: l.childDeviceAlertsDetail(child.name),
            value: child.alertsEnabled,
            onChanged: (value) => _guard(family.setAlertsEnabled(child, value)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l.childSignOut,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _signChildOut(child),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: l.childRemove,
                  variant: AppButtonVariant.danger,
                  onPressed: () => _removeChild(child),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One tab: scrolls and refreshes by itself, and keeps its scroll position
/// and search while another tab is shown.
class _TabPage extends StatefulWidget {
  const _TabPage({required this.onRefresh, required this.children});

  final Future<void> Function() onRefresh;
  final List<Widget> children;

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Refreshable(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: widget.children,
      ),
    );
  }
}
