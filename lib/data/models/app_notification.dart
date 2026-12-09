import '../../core/icons/app_icon.dart';
import '../../core/navigation/app_tab.dart';
import 'schedule.dart';
import 'tracked_app.dart';

/// What a notification is about; decides its icon and colour.
enum NotificationKind {
  schedule(AppIcon.moon),
  appLimit(AppIcon.apps);

  const NotificationKind(this.icon);

  final AppIcon icon;
}

/// An in-app update shown in the notifications panel, built from the user's
/// live data (see `NotificationsCubit.visible`). The panel writes its text in
/// the current language from [schedule] or [app].
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.target,
    this.schedule,
    this.app,
    this.read = false,
  });

  /// Stable id used to remember that it was read or deleted.
  final String id;
  final NotificationKind kind;

  /// Tab to open when the notification is tapped.
  final AppTab target;

  /// The schedule a reminder is about.
  final Schedule? schedule;

  /// The app an app-limit notification is about.
  final TrackedApp? app;
  final bool read;

  /// App to open in the limit editor, for app-limit notifications.
  String? get appName => app?.name;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      kind: kind,
      target: target,
      schedule: schedule,
      app: app,
      read: read ?? this.read,
    );
  }
}
