/// Who is signed in on this device.
///
/// * [PersonalSession] — an adult with their own account (may also manage children).
/// * [ChildSession] — a child device linked to a parent's child profile
///   (with a one-time pairing code).
sealed class Session {
  const Session();

  /// Stable key for per-user data such as dismissed notifications.
  String get storageKey;

  Map<String, dynamic> toJson();

  static Session? fromJson(Map<String, dynamic> json) {
    return switch (json['role']) {
      'personal' => PersonalSession(
          name: json['name'] as String,
          email: json['email'] as String,
          parentalModeEnabled: json['parentalModeEnabled'] as bool? ?? false,
          token: json['token'] as String?,
          hasPassword: json['hasPassword'] as bool? ?? true,
        ),
      'child' => ChildSession(
          // Sessions saved before profile ids existed only have the pairing code.
          profileId: json['profileId'] as String? ?? json['code'] as String,
          childName: json['childName'] as String? ?? '',
          token: json['token'] as String?,
        ),
      _ => null,
    };
  }
}

class PersonalSession extends Session {
  const PersonalSession({
    required this.name,
    required this.email,
    required this.parentalModeEnabled,
    this.token,
    this.hasPassword = true,
  });

  final String name;
  final String email;

  /// Family mode: the Children tab is shown, and with a backend the token
  /// carries `mode: parental`, which the child-management routes require.
  final bool parentalModeEnabled;

  /// Auth token from your backend. Unused offline.
  final String? token;

  /// `false` for an account created with Google that has no password yet: it
  /// can set one without the current password, and deleting it is confirmed
  /// with Google instead.
  final bool hasPassword;

  @override
  String get storageKey => email;

  PersonalSession copyWith({String? name, bool? parentalModeEnabled, String? token, bool? hasPassword}) {
    return PersonalSession(
      name: name ?? this.name,
      email: email,
      parentalModeEnabled: parentalModeEnabled ?? this.parentalModeEnabled,
      token: token ?? this.token,
      hasPassword: hasPassword ?? this.hasPassword,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'role': 'personal',
        'name': name,
        'email': email,
        'parentalModeEnabled': parentalModeEnabled,
        'token': token,
        'hasPassword': hasPassword,
      };
}

class ChildSession extends Session {
  const ChildSession({required this.profileId, required this.childName, this.token});

  /// Which child this device belongs to: the server's `profile_id`, or the
  /// pairing code offline. Stable across re-linking the same child.
  final String profileId;

  final String childName;

  /// Device token from `POST /child/link`. `null` offline.
  final String? token;

  @override
  String get storageKey => profileId;

  @override
  Map<String, dynamic> toJson() => {
        'role': 'child',
        'profileId': profileId,
        'childName': childName,
        'token': token,
      };
}
