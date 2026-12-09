import '../models/session.dart';

/// Remembers which notifications the signed-in user read or deleted.
///
/// The notifications themselves are built from live data
/// (see `NotificationsCubit.visible`).
abstract interface class NotificationRepository {
  Future<Set<String>> fetchReadIds(Session session);

  Future<Set<String>> fetchDismissedIds(Session session);

  Future<void> markRead(Session session, Iterable<String> ids);

  /// Deletes a notification for this user.
  Future<void> dismiss(Session session, String id);

  Future<void> clear(Session session);
}
