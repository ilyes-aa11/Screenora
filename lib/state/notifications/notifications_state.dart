part of 'notifications_cubit.dart';

/// Every notification for the signed-in user, read or unread.
///
/// What is actually shown also depends on live data; see
/// [NotificationsCubit.visible].
class NotificationsState extends Equatable {
  const NotificationsState({this.items = const []});

  final List<AppNotification> items;

  @override
  List<Object?> get props => [items];
}
