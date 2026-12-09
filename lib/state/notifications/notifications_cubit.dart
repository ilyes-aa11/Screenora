import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/navigation/app_tab.dart';
import '../../data/models/app_notification.dart';
import '../../data/models/schedule.dart';
import '../../data/models/session.dart';
import '../../data/models/tracked_app.dart';
import '../../data/repositories/notification_repository.dart';

part 'notifications_state.dart';

/// The notifications panel: read state and deleting.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationRepository _repository;

  /// Whose read / deleted notifications are being saved.
  Session? _session;

  Future<void> load(Session session) async {
    _session = session;
    final results = await Future.wait([
      _repository.fetchReadIds(session),
      _repository.fetchDismissedIds(session),
    ]);
    emit(NotificationsState(readIds: results[0], dismissedIds: results[1]));
  }

  Future<void> markRead(Iterable<String> ids) async {
    final idSet = ids.toSet();
    emit(state.copyWith(readIds: {...state.readIds, ...idSet}));
    final session = _session;
    if (session != null) await _repository.markRead(session, idSet);
  }

  Future<void> dismiss(String id) async {
    emit(state.copyWith(dismissedIds: {...state.dismissedIds, id}));
    final session = _session;
    if (session != null) await _repository.dismiss(session, id);
  }

  /// Notifications to show right now, built from the user's current data.
  ///
  /// * A reminder for [windDown] (the featured schedule) while it's enabled
  ///   and reminders are on.
  /// * One alert per app that reached its time limit today. Blocked apps
  ///   (limit `0`) have no alert. The id includes the date, so an alert
  ///   deleted today comes back if the limit is reached again tomorrow.
  static List<AppNotification> visible(
    NotificationsState state, {
    required bool remindersEnabled,
    required Schedule? windDown,
    required List<TrackedApp> apps,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final day = '${today.year}-${today.month}-${today.day}';
    final candidates = [
      if (remindersEnabled && windDown != null && windDown.enabled)
        AppNotification(
          id: scheduleId(windDown),
          kind: NotificationKind.schedule,
          target: AppTab.schedules,
          schedule: windDown,
        ),
      for (final app in apps)
        if (app.limit != null && app.limit! > 0 && app.limitReached)
          AppNotification(
            id: 'limit:${app.appId}:$day',
            kind: NotificationKind.appLimit,
            target: AppTab.appLimits,
            app: app,
          ),
    ];
    return [
      for (final item in candidates)
        if (!state.dismissedIds.contains(item.id))
          state.readIds.contains(item.id) ? item.copyWith(read: true) : item,
    ];
  }

  /// Id of the reminder for [schedule].
  static String scheduleId(Schedule schedule) => 'schedule:${schedule.id}';
}
