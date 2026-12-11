import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/app_notification.dart';
import '../../state/active_profile.dart';
import '../../state/notifications/notifications_cubit.dart';
import '../../state/settings/settings_cubit.dart';

/// The notifications to show now, rebuilt whenever the inputs change.
List<AppNotification> watchVisibleNotifications(BuildContext context) {
  final profile = ActiveProfile.watch(context);
  final notifications = context.watch<NotificationsCubit>().state;
  final reminders = context
      .select<SettingsCubit, bool>((cubit) => cubit.state.remindersEnabled);
  return NotificationsCubit.visible(
    notifications,
    remindersEnabled: reminders,
    windDown: profile.featuredSchedule,
    apps: profile.apps,
  );
}
