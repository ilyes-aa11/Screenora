import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/navigation/app_tab.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/session.dart';
import '../../l10n/l10n.dart';
import '../../state/active_profile.dart';
import '../../state/family/family_cubit.dart';
import '../../state/navigation/navigation_cubit.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../../state/session/session_cubit.dart';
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

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  /// How often the numbers on screen are refreshed while Screenora is open.
  /// (Blocking runs natively every few seconds, even when Screenora is closed.)
  static const _refreshInterval = Duration(minutes: 1);

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startRefreshing();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  /// Picks up new usage, new installs, and permissions granted in Settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
      _startRefreshing();
    } else if (state == AppLifecycleState.paused) {
      _refreshTimer?.cancel();
    }
  }

  void _startRefreshing() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => _refresh());
  }

  /// Usage for everyone. A parent in family mode also picks up child status
  /// and pairing. A child device picks up rule changes from the parent,
  /// checks in, and leaves if the parent signed it out.
  Future<void> _refresh() async {
    final screenTime = context.read<ScreenTimeCubit>();
    final family = context.read<FamilyCubit>();
    final sessionCubit = context.read<SessionCubit>();
    await screenTime.refreshUsage();

    final session = sessionCubit.state.session;
    if (session is PersonalSession && session.parentalModeEnabled) {
      await family.refresh();
      return;
    }
    if (session is! ChildSession) return;
    try {
      if (!await family.loadForChild(session)) {
        await sessionCubit.signOut();
        return;
      }
    } catch (_) {
      // Server unreachable: keep the rules we have and try again next time.
    }
    await family.reportDevice(session, screenTime.state.apps);
  }

  /// Sends the rules that apply right now (own or a child's)
  /// to the device's blocker. Unchanged rules aren't resent.
  void _syncBlocking(ActiveProfile profile) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ScreenTimeCubit>().syncBlocking(profile.apps, profile.dailyGoal);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Rebuilds the tab labels when the language changes.
    context.l10n;
    final profile = ActiveProfile.watch(context);
    final navigation = context.read<NavigationCubit>();
    final currentTab = context.select<NavigationCubit, AppTab>((cubit) => cubit.state.current);
    _syncBlocking(profile);

    final tabs = [
      for (final tab in AppTab.values)
        if (tab != AppTab.children || profile.familyEnabled) tab,
    ];
    final current = tabs.contains(currentTab) ? currentTab : AppTab.overview;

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
