import '../icons/app_icon.dart';

/// The tabs of the bottom navigation bar.
enum AppTab {
  overview('Overview', AppIcon.grid),
  appLimits('App limits', AppIcon.apps),
  schedules('Schedules', AppIcon.calendar),
  children('Children', AppIcon.child),
  settings('Settings', AppIcon.settings);

  const AppTab(this.label, this.icon);

  final String label;
  final AppIcon icon;

  static AppTab fromName(String? name) {
    return AppTab.values.firstWhere(
      (tab) => tab.name == name,
      orElse: () => AppTab.overview,
    );
  }
}
