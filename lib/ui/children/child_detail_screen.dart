import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/icons/app_icon.dart';
import '../../core/utils/toast.dart';
import '../../data/models/child_profile.dart';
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

/// Everything a parent manages for one child: pairing, alerts, limits, schedules.
class ChildDetailScreen extends StatefulWidget {
  const ChildDetailScreen({super.key, required this.code});

  final String code;

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  /// Kept in state because signing the child out issues a new code.
  late String _code = widget.code;

  Future<void> _signChildOut(ChildProfile child) async {
    final l = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l.childSignOutTitle(child.name),
      message: l.childSignOutMessage,
      confirmLabel: l.childSignOut,
    );
    if (!confirmed || !mounted) return;
    final updated = await context.read<FamilyCubit>().signChildOut(child.code);
    if (mounted) setState(() => _code = updated.code);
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
    await family.removeChild(child.code);
  }

  @override
  Widget build(BuildContext context) {
    final family = context.read<FamilyCubit>();
    final child = context.watch<FamilyCubit>().state.findChild(_code);
    final l = context.l10n;

    if (child == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.childNoLongerExists)),
      );
    }

    final usage = context.watch<ScreenTimeCubit>().state.apps;
    final childApps = [for (final app in usage) app.withLimit(child.limits[app.name])];
    final total = usage.fold<int>(0, (sum, app) => sum + app.minutesUsed);

    return Scaffold(
      appBar: AppBar(
        title: Text(child.name, style: Theme.of(context).textTheme.titleLarge),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            PairingCard(child: child),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: l.childDeviceControls),
                  SwitchRow(
                    icon: AppIcon.bell,
                    title: l.childDeviceAlerts,
                    subtitle: l.childDeviceAlertsDetail(child.name),
                    value: child.alertsEnabled,
                    onChanged: (value) => family.updateChild(child.copyWith(alertsEnabled: value)),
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
            ),
            const SizedBox(height: 16),
            AppLimitsView(
              apps: childApps,
              totalMinutes: total,
              dailyGoal: child.dailyGoal,
              onGoalChanged: (goal) => family.updateChild(child.copyWith(dailyGoal: goal)),
              onLimitChanged: (app, limit) {
                family.updateChild(child.withAppLimit(app.name, limit));
                Toast.show(limitSavedMessage(app.name, limit));
              },
            ),
            const SizedBox(height: 16),
            SchedulesSection(
              title: l.childSchedules(child.name),
              schedules: child.schedules,
              apps: usage,
              onChanged: (schedules) => family.updateChild(child.copyWith(schedules: schedules)),
            ),
          ],
        ),
      ),
    );
  }
}
