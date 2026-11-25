import '../models/app_notification.dart';
import '../models/session.dart';
import '../repositories/notification_repository.dart';
import 'demo_data.dart';
import 'local_store.dart';

/// Serves the sample notifications and remembers which ones were read or
/// deleted on this device.
class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(this._store);

  final LocalStore _store;

  @override
  Future<List<AppNotification>> fetchNotifications(Session session) async {
    final dismissed = _ids(StorageKeys.dismissedNotifications(session.storageKey));
    final read = _ids(StorageKeys.readNotifications(session.storageKey));
    return [
      for (final item in DemoData.notifications)
        if (!dismissed.contains(item.id))
          read.contains(item.id) ? item.copyWith(read: true) : item,
    ];
  }

  @override
  Future<void> markRead(Session session, Iterable<String> ids) {
    final key = StorageKeys.readNotifications(session.storageKey);
    return _store.write(key, {..._ids(key), ...ids}.toList());
  }

  @override
  Future<void> dismiss(Session session, String id) {
    final key = StorageKeys.dismissedNotifications(session.storageKey);
    return _store.write(key, {..._ids(key), id}.toList());
  }

  @override
  Future<void> clear(Session session) async {
    await _store.remove(StorageKeys.dismissedNotifications(session.storageKey));
    await _store.remove(StorageKeys.readNotifications(session.storageKey));
  }

  Set<String> _ids(String key) {
    return _store.read<Set<String>>(key, (json) => (json! as List<dynamic>).cast<String>().toSet()) ??
        <String>{};
  }
}
