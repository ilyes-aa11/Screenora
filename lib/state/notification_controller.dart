import 'package:flutter/foundation.dart';

import '../data/local/demo_data.dart';
import '../data/models/app_notification.dart';
import '../data/models/schedule.dart';
import '../data/models/session.dart';
import '../data/models/tracked_app.dart';
import '../data/repositories/notification_repository.dart';

/// The notifications panel: loading, read state and deleting.
class NotificationController extends ChangeNotifier {
  NotificationController(this._repository);

  final NotificationRepository _repository;

  Session? _session;
  List<AppNotification> _items = const [];

  Future<void> load(Session session) async {
    _session = session;
    _items = await _repository.fetchNotifications(session);
    notifyListeners();
  }

  /// Adds a notification created on the device (e.g. focus completed).
  void push(AppNotification notification) {
    _items = [notification, ..._items];
    notifyListeners();
  }

  Future<void> markRead(Iterable<String> ids) async {
    final idSet = ids.toSet();
    _items = [
      for (final item in _items) idSet.contains(item.id) ? item.copyWith(read: true) : item,
    ];
    notifyListeners();
    final session = _session;
    if (session != null) await _repository.markRead(session, idSet);
  }

  Future<void> dismiss(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
    final session = _session;
    if (session != null) await _repository.dismiss(session, id);
  }

  /// Notifications to show right now, given the user's current data.
  ///
  /// * The wind-down reminder follows the first schedule and the reminders setting.
  /// * The TikTok alert only shows while TikTok is at its limit.
  /// * Everything is hidden while a focus session mutes notifications.
  List<AppNotification> visible({
    required bool remindersEnabled,
    required Schedule? windDown,
    required List<TrackedApp> apps,
    required bool muted,
  }) {
    if (muted) return const [];
    final result = <AppNotification>[];
    for (final item in _items) {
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
