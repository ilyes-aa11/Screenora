/// How a focus session behaves.
class FocusSettings {
  const FocusSettings({
    this.minutes = 25,
    this.muteNotifications = false,
    this.blockedApps = const [],
  });

  /// Length of one focus session.
  final int minutes;

  /// Hide Screenora notifications while a session runs.
  final bool muteNotifications;

  /// Apps shown as blocked while a session runs.
  final List<String> blockedApps;

  FocusSettings copyWith({
    int? minutes,
    bool? muteNotifications,
    List<String>? blockedApps,
  }) {
    return FocusSettings(
      minutes: minutes ?? this.minutes,
      muteNotifications: muteNotifications ?? this.muteNotifications,
      blockedApps: blockedApps ?? this.blockedApps,
    );
  }

  factory FocusSettings.fromJson(Map<String, dynamic> json) {
    return FocusSettings(
      minutes: (json['minutes'] as num?)?.toInt() ?? 25,
      muteNotifications: json['muteNotifications'] as bool? ?? false,
      blockedApps: (json['blockedApps'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() => {
        'minutes': minutes,
        'muteNotifications': muteNotifications,
        'blockedApps': blockedApps,
      };
}
