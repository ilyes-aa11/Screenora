import '../../core/navigation/app_tab.dart';
import '../models/app_notification.dart';
import '../models/child_profile.dart';
import '../models/focus_settings.dart';
import '../models/schedule.dart';
import '../models/tracked_app.dart';

/// Sample content used by the local (offline) repositories.
///
/// Once your backend is connected, this data is only needed for tests
/// and previews.
abstract final class DemoData {
  static const defaultUserName = 'Alex Morgan';
  static const defaultEmail = 'alex@example.com';
  static const defaultDailyGoal = 270;
  static const defaultChildGoal = 180;

  /// Pairing code that always opens the sample child account.
  static const demoChildCode = 'DEMO-KIDS';

  static const apps = <TrackedApp>[
    TrackedApp(name: 'Instagram', category: 'Social', minutesUsed: 75, limit: 90),
    TrackedApp(name: 'YouTube', category: 'Entertainment', minutesUsed: 54, limit: 60),
    TrackedApp(name: 'TikTok', category: 'Social', minutesUsed: 45, limit: 45),
    TrackedApp(name: 'Spotify', category: 'Music', minutesUsed: 28, limit: 60),
    TrackedApp(name: 'Notion', category: 'Productivity', minutesUsed: 20, limit: 60),
    TrackedApp(name: 'Netflix', category: 'Entertainment'),
    TrackedApp(name: 'Discord', category: 'Social'),
    TrackedApp(name: 'Roblox', category: 'Games'),
    TrackedApp(name: 'Steam', category: 'Games'),
    TrackedApp(name: 'Duolingo', category: 'Education'),
    TrackedApp(name: 'Google Maps', category: 'Travel'),
    TrackedApp(name: 'WhatsApp', category: 'Messaging'),
    TrackedApp(name: 'Telegram', category: 'Messaging'),
    TrackedApp(name: 'Reddit', category: 'Social'),
    TrackedApp(name: 'Pinterest', category: 'Lifestyle'),
    TrackedApp(name: 'Chrome', category: 'Utilities'),
  ];

  static const schedules = <Schedule>[
    Schedule(
      id: 'evening-wind-down',
      name: 'Evening wind-down',
      startMinutes: 22 * 60,
      endMinutes: 7 * 60,
      weekdays: [0, 1, 2, 3, 4, 5, 6],
    ),
    Schedule(
      id: 'deep-work',
      name: 'Deep work',
      startMinutes: 9 * 60,
      endMinutes: 12 * 60,
      weekdays: [0, 1, 2, 3, 4],
      enabled: false,
    ),
  ];

  static const focusSettings = FocusSettings();

  /// Screen time for each day of last week (Mon → Sun), in minutes.
  static const previousWeek = <int>[193, 232, 183, 266, 241, 158, 139];

  /// Sample screen time for days of the current week that have passed.
  static const currentWeekSamples = <int>[165, 204, 149, 271, 238, 190, 176];

  static const demoChild = ChildProfile(
    code: demoChildCode,
    name: 'Leo',
    parentEmail: defaultEmail,
    dailyGoal: 120,
    limits: {'TikTok': 30, 'YouTube': 45},
    schedules: [
      Schedule(
        id: 'leo-wind-down',
        name: 'Evening wind-down',
        startMinutes: 20 * 60 + 30,
        endMinutes: 7 * 60,
        weekdays: [0, 1, 2, 3, 4, 5, 6],
      ),
    ],
    linked: true,
  );

  static const notifications = <AppNotification>[
    AppNotification(
      id: NotificationIds.windDown,
      kind: NotificationKind.schedule,
      title: 'Evening wind-down',
      detail: 'Your evening schedule starts at 10:00 PM.',
      timeLabel: 'Upcoming',
      target: AppTab.schedules,
    ),
    AppNotification(
      id: NotificationIds.tiktokLimit,
      kind: NotificationKind.appLimit,
      title: 'TikTok reached its limit',
      detail: 'You’ve used 45 minutes today.',
      timeLabel: 'Today',
      target: AppTab.appLimits,
      appName: 'TikTok',
    ),
    AppNotification(
      id: NotificationIds.weeklyReport,
      kind: NotificationKind.report,
      title: 'Your weekly activity is ready',
      detail: 'See how your screen time has changed this week.',
      timeLabel: 'Today',
      target: AppTab.overview,
      read: true,
    ),
  ];
}

/// Ids of notifications that the app shows or hides based on live data.
abstract final class NotificationIds {
  static const windDown = 'wind-down';
  static const tiktokLimit = 'tiktok';
  static const weeklyReport = 'weekly';
}
