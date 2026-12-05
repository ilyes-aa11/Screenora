import '../../l10n/l10n.dart';
import '../icons/app_icon.dart';

/// The tabs of the bottom navigation bar.
enum AppTab {
  overview(AppIcon.grid),
  appLimits(AppIcon.apps),
  schedules(AppIcon.calendar),
  children(AppIcon.child),
  settings(AppIcon.settings);

  const AppTab(this.icon);

  final AppIcon icon;

  /// The tab's name in the current language.
  String get label {
    final l = L10n.current;
    return switch (this) {
      AppTab.overview => l.tabOverview,
      AppTab.appLimits => l.tabAppLimits,
      AppTab.schedules => l.tabSchedules,
      AppTab.children => l.tabChildren,
      AppTab.settings => l.tabSettings,
    };
  }

  static AppTab fromName(String? name) {
    return AppTab.values.firstWhere(
      (tab) => tab.name == name,
      orElse: () => AppTab.overview,
    );
  }
}
