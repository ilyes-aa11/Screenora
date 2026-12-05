import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/local/demo_data.dart';
import '../../data/models/app_notification.dart';
import '../../data/models/schedule.dart';
import '../../data/models/session.dart';
import '../../data/models/tracked_app.dart';
import '../../data/repositories/notification_repository.dart';

part 'notifications_state.dart';

/// The notifications panel: loading, read state and deleting.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationRepository _repository;

  /// Whose read / deleted notifications are being saved.
  Session? _session;

  Future<void> load(Session session) async {
    _session = session;
    emit(NotificationsState(items: await _repository.fetchNotifications(session)));
  }

  Future<void> markRead(Iterable<String> ids) async {
    final idSet = ids.toSet();
    emit(NotificationsState(items: [
      for (final item in state.items) idSet.contains(item.id) ? item.copyWith(read: true) : item,
    ]));
    final session = _session;
    if (session != null) await _repository.markRead(session, idSet);
  }

  Future<void> dismiss(String id) async {
    emit(NotificationsState(items: state.items.where((item) => item.id != id).toList()));
    final session = _session;
    if (session != null) await _repository.dismiss(session, id);
  }

  /// Notifications to show right now, given the user's current data.
  ///
  /// * The wind-down reminder follows the first schedule and the reminders setting.
  /// * The TikTok alert only shows while TikTok is at its limit.
  static List<AppNotification> visible(
    NotificationsState state, {
    required bool remindersEnabled,
    required Schedule? windDown,
    required List<TrackedApp> apps,
  }) {
    final result = <AppNotification>[];
    for (final item in state.items) {
      switch (item.id) {
        case NotificationIds.windDown:
          if (remindersEnabled && windDown != null && windDown.enabled) {
            result.add(
              item.copyWith(
                title: windDown.name,
                detail: '${windDown.timeLabel} · ${windDown.daysLabel}',
              ),
            );
          }
        case NotificationIds.tiktokLimit:
          final tiktok = apps.where((app) => app.name == item.appName).firstOrNull;
          if (tiktok != null && tiktok.limitReached) result.add(item);
        default:
          result.add(item);
      }
    }
    return result;
  }
}
