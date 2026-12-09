part of 'notifications_cubit.dart';

/// Which notifications the signed-in user has read or deleted.
///
/// The notifications themselves come from live data; see
/// [NotificationsCubit.visible].
class NotificationsState extends Equatable {
  const NotificationsState({this.readIds = const {}, this.dismissedIds = const {}});

  final Set<String> readIds;
  final Set<String> dismissedIds;

  NotificationsState copyWith({Set<String>? readIds, Set<String>? dismissedIds}) {
    return NotificationsState(
      readIds: readIds ?? this.readIds,
      dismissedIds: dismissedIds ?? this.dismissedIds,
    );
  }

  @override
  List<Object?> get props => [readIds, dismissedIds];
}
