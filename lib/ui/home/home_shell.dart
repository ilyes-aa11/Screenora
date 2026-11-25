import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_tab.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/toast.dart';
import '../../data/models/app_notification.dart';
import '../../state/active_profile.dart';
import '../../state/focus_timer_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/notification_controller.dart';
import '../../state/screen_time_controller.dart';
import '../app_limits/app_limits_screen.dart';
import '../children/children_screen.dart';
import '../overview/overview_screen.dart';
import '../schedules/schedules_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/svg_icon.dart';
import 'widgets/screenora_app_bar.dart';

/// The signed-in layout: top bar, the open tab, and bottom navigation.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final FocusTimerController _timer;

  @override
  void initState() {
    super.initState();
    _timer = context.read<FocusTimerController>();
    _timer.onCompleted = _onFocusCompleted;
  }

  @override
  void dispose() {
    _timer.onCompleted = null;
    super.dispose();
  }

  void _onFocusCompleted() {
    final minutes = context.read<ScreenTimeController>().focusSettings.minutes;
    context.read<NotificationController>().push(
          AppNotification(
            id: 'focus-${DateTime.now().millisecondsSinceEpoch}',
            kind: NotificationKind.focus,
            title: 'Focus session complete',
            detail: 'You made time for ${Formatters.duration(minutes)} of focus.',
            timeLabel: 'Just now',
            target: AppTab.overview,
          ),
        );
    Toast.show('Focus session complete. Take a moment to stretch.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = ActiveProfile.watch(context);
    final navigation = context.watch<NavigationController>();

    final tabs = [
      for (final tab in AppTab.values)
        if (tab != AppTab.children || profile.familyEnabled) tab,
    ];
    final current = tabs.contains(navigation.current) ? navigation.current : AppTab.overview;

    return PopScope(
      // Android back goes to Overview first, then leaves the app.
      canPop: current == AppTab.overview,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigation.go(AppTab.overview);
      },
      child: Scaffold(
        appBar: ScreenoraAppBar(profile: profile),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(current),
            child: switch (current) {
              AppTab.overview => const OverviewScreen(),
              AppTab.appLimits => const AppLimitsScreen(),
              AppTab.schedules => const SchedulesScreen(),
              AppTab.children => const ChildrenScreen(),
              AppTab.settings => const SettingsScreen(),
            },
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabs.indexOf(current),
          onDestinationSelected: (index) => navigation.go(tabs[index]),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                icon: SvgIcon(tab.icon, color: colors.muted),
                selectedIcon: SvgIcon(tab.icon, color: colors.accentDark),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
