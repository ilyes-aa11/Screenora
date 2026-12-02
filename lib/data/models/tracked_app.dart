/// An app whose daily usage Screenora tracks.
///
/// [limit] is the daily allowance in minutes:
/// * `null` — no rule for this app
/// * `0` — the app is blocked
/// * `> 0` — a daily time limit
class TrackedApp {
  const TrackedApp({
    required this.name,
    required this.appId,
    required this.category,
    this.minutesUsed = 0,
    this.limit,
  });

  final String name;
  final String appId;
  final String category;
  final int minutesUsed;
  final int? limit;

  bool get hasLimit => limit != null;
  bool get isBlocked => limit == 0;
  bool get hasTimeLimit => limit != null && limit! > 0;
  bool get limitReached => limit != null && minutesUsed >= limit!;

  /// Returns a copy with a new limit. Pass `null` to remove the rule.
  TrackedApp withLimit(int? limit) {
    return TrackedApp(
      name: name,
      appId: appId,
      category: category,
      minutesUsed: minutesUsed,
      limit: limit,
    );
  }

  TrackedApp withUsage(int minutesUsed) {
    return TrackedApp(
      name: name,
      appId: appId,
      category: category,
      minutesUsed: minutesUsed,
      limit: limit,
    );
  }

  factory TrackedApp.fromJson(Map<String, dynamic> json) {
    return TrackedApp(
      name: json['name'] as String,
      appId: json['appId'],
      category: json['category'] as String,
      minutesUsed: (json['minutesUsed'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'appId': appId,
        'category': category,
        'minutesUsed': minutesUsed,
        'limit': limit,
      };
}
