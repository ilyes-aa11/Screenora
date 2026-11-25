import '../../core/icons/app_icon.dart';
import '../../core/navigation/app_tab.dart';

/// What a notification is about; decides its icon and colour.
enum NotificationKind {
  schedule(AppIcon.moon),
  appLimit(AppIcon.apps),
  report(AppIcon.chart),
  focus(AppIcon.spark),
  family(AppIcon.shield);

  const NotificationKind(this.icon);

  final AppIcon icon;

  static NotificationKind fromName(String? name) {
    return NotificationKind.values.firstWhere(
      (kind) => kind.name == name,
      orElse: () => NotificationKind.report,
    );
  }
}

/// An in-app update shown in the notifications panel.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.timeLabel,
    required this.target,
    this.appName,
    this.read = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String detail;

  /// Human-readable time, e.g. `Today` or `Just now`.
  final String timeLabel;

  /// Tab to open when the notification is tapped.
  final AppTab target;

  /// App to open in the limit editor, for app-limit notifications.
  final String? appName;
  final bool read;

  AppNotification copyWith({String? title, String? detail, bool? read}) {
    return AppNotification(
      id: id,
      kind: kind,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      timeLabel: timeLabel,
      target: target,
      appName: appName,
      read: read ?? this.read,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      kind: NotificationKind.fromName(json['kind'] as String?),
      title: json['title'] as String,
      detail: json['detail'] as String,
      timeLabel: json['timeLabel'] as String? ?? '',
      target: AppTab.fromName(json['target'] as String?),
      appName: json['appName'] as String?,
      read: json['read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'detail': detail,
        'timeLabel': timeLabel,
        'target': target.name,
        'appName': appName,
        'read': read,
      };
}
