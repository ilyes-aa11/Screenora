/// Who is signed in on this device.
///
/// * [PersonalSession] — an adult with their own account (may also manage children).
/// * [ChildSession] — a child device linked to a parent with a pairing code.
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
          token: json['token'] as String?,
        ),
      'child' => ChildSession(code: json['code'] as String),
      _ => null,
    };
  }
}

class PersonalSession extends Session {
  const PersonalSession({required this.name, required this.email, this.token});

  final String name;
  final String email;

  /// Auth token from your backend. Unused by the local demo.
  final String? token;

  @override
  String get storageKey => email;

  @override
  Map<String, dynamic> toJson() => {
        'role': 'personal',
        'name': name,
        'email': email,
        'token': token,
      };
}

class ChildSession extends Session {
  const ChildSession({required this.code});

  /// The pairing code this device was linked with.
  final String code;

  @override
  String get storageKey => code;

  @override
  Map<String, dynamic> toJson() => {'role': 'child', 'code': code};
}
