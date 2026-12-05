part of 'family_cubit.dart';

/// Child profiles for a parent, or the paired profile on a child device.
class FamilyState extends Equatable {
  const FamilyState({
    this.children = const [],
    this.statuses = const {},
    this.pairedChild,
  });

  /// The signed-in parent's child profiles.
  final List<ChildProfile> children;

  /// Connection state per pairing code.
  final Map<String, ChildStatus> statuses;

  /// On a child device: the profile this device is linked to.
  final ChildProfile? pairedChild;

  ChildStatus statusOf(ChildProfile child) => statuses[child.code] ?? ChildStatus.disconnected;

  ChildProfile? findChild(String code) {
    for (final child in children) {
      if (child.code == code) return child;
    }
    return null;
  }

  @override
  List<Object?> get props => [children, statuses, pairedChild];
}
