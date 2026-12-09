import '../models/session.dart';
import '../repositories/notification_repository.dart';
import 'local_store.dart';

/// Remembers which notifications were read or deleted on this device.
class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(this._store);

  final LocalStore _store;

  /// Ids kept per list. Limit alerts get a new id every day, so old ones are
  /// dropped instead of piling up.
  static const _maxIds = 200;

  @override
  Future<Set<String>> fetchReadIds(Session session) async =>
      _ids(StorageKeys.readNotifications(session.storageKey));

  @override
  Future<Set<String>> fetchDismissedIds(Session session) async =>
      _ids(StorageKeys.dismissedNotifications(session.storageKey));

  @override
  Future<void> markRead(Session session, Iterable<String> ids) =>
      _add(StorageKeys.readNotifications(session.storageKey), ids);

  @override
  Future<void> dismiss(Session session, String id) =>
      _add(StorageKeys.dismissedNotifications(session.storageKey), [id]);

  @override
  Future<void> clear(Session session) async {
    await _store.remove(StorageKeys.dismissedNotifications(session.storageKey));
    await _store.remove(StorageKeys.readNotifications(session.storageKey));
  }

  Future<void> _add(String key, Iterable<String> ids) {
    final all = ({..._ids(key)}..removeAll(ids)).toList()..addAll(ids);
    final kept = all.length > _maxIds ? all.sublist(all.length - _maxIds) : all;
    return _store.write(key, kept);
  }

  Set<String> _ids(String key) {
    return _store.read<Set<String>>(key, (json) => (json! as List<dynamic>).cast<String>().toSet()) ??
        <String>{};
  }
}
