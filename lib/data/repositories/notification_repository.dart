import '../models/app_notification.dart';
import '../models/session.dart';

/// In-app updates for the signed-in user.
abstract interface class NotificationRepository {
  /// All notifications that haven't been deleted.
  Future<List<AppNotification>> fetchNotifications(Session session);

  Future<void> markRead(Session session, Iterable<String> ids);

  /// Deletes a notification for this user.
  Future<void> dismiss(Session session, String id);

  Future<void> clear(Session session);
}
