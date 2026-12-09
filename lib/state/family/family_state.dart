part of 'family_cubit.dart';

/// Child profiles for a parent, or the paired profile on a child device.
class FamilyState extends Equatable {
  const FamilyState({
    this.children = const [],
    this.statuses = const {},
    this.childApps = const {},
    this.pairedChild,
  });

  /// The signed-in parent's child profiles.
  final List<ChildProfile> children;

  /// Connection state per child id.
  final Map<String, ChildStatus> statuses;

  /// Apps installed on each child's phone, by child id, once loaded.
  /// A `null` value means the repository can't know them (use this device's apps).
  final Map<String, List<TrackedApp>?> childApps;

  /// On a child device: the profile this device is linked to.
  final ChildProfile? pairedChild;

  ChildStatus statusOf(ChildProfile child) => statuses[child.id] ?? ChildStatus.disconnected;

  ChildProfile? findChild(String id) {
    for (final child in children) {
      if (child.id == id) return child;
    }
    return null;
  }

  FamilyState copyWith({
    List<ChildProfile>? children,
    Map<String, ChildStatus>? statuses,
    Map<String, List<TrackedApp>?>? childApps,
  }) {
    return FamilyState(
      children: children ?? this.children,
      statuses: statuses ?? this.statuses,
      childApps: childApps ?? this.childApps,
      pairedChild: pairedChild,
    );
  }

  @override
  List<Object?> get props => [children, statuses, childApps, pairedChild];
}
