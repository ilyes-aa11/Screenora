import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../data/models/app_notification.dart';
import '../../state/active_profile.dart';
import '../../state/focus_timer_controller.dart';
import '../../state/notification_controller.dart';
import '../../state/screen_time_controller.dart';
import '../../state/settings_controller.dart';

/// Whether a running focus session is hiding notifications.
bool watchNotificationsMuted(BuildContext context) {
  final isChild = ActiveProfile.watch(context).isChild;
  final running = context.select<FocusTimerController, bool>((t) => t.isRunning);
  final mute = context.select<ScreenTimeController, bool>(
    (s) => s.focusSettings.muteNotifications,
  );
  return !isChild && running && mute;
}

/// The notifications to show now, rebuilt whenever the inputs change.
List<AppNotification> watchVisibleNotifications(BuildContext context) {
  final profile = ActiveProfile.watch(context);
  final controller = context.watch<NotificationController>();
  final reminders = context.select<SettingsController, bool>((s) => s.remindersEnabled);
  return controller.visible(
    remindersEnabled: reminders,
    windDown: profile.featuredSchedule,
    apps: profile.apps,
    muted: watchNotificationsMuted(context),
  );
}
