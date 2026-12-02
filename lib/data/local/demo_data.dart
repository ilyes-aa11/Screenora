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
    TrackedApp(
        name: 'Instagram',
        appId: 'com.instagram.android',
        category: 'Social',
        minutesUsed: 75,
        limit: 90),
    TrackedApp(
        name: 'YouTube',
        appId: 'com.google.android.youtube',
        category: 'Entertainment',
        minutesUsed: 54,
        limit: 60),
    TrackedApp(
        name: 'TikTok',
        appId: 'com.zhiliaoapp.musically',
        category: 'Social',
        minutesUsed: 45,
        limit: 45),
    TrackedApp(
        name: 'Spotify',
        appId: 'com.spotify.music',
        category: 'Music',
        minutesUsed: 28,
        limit: 60),
    TrackedApp(
        name: 'Notion',
        appId: 'notion.id',
        category: 'Productivity',
        minutesUsed: 20,
        limit: 60),
    TrackedApp(
        name: 'Netflix',
        appId: 'com.netflix.mediaclient',
        category: 'Entertainment'),
    TrackedApp(name: 'Discord', appId: 'com.discord', category: 'Social'),
    TrackedApp(name: 'Roblox', appId: 'com.roblox.client', category: 'Games'),
    TrackedApp(
        name: 'Steam',
        appId: 'com.valvesoftware.android.steam.community',
        category: 'Games'),
    TrackedApp(name: 'Duolingo', appId: 'com.duolingo', category: 'Education'),
    TrackedApp(
        name: 'Google Maps',
        appId: 'com.google.android.apps.maps',
        category: 'Travel'),
    TrackedApp(name: 'WhatsApp', appId: 'com.whatsapp', category: 'Messaging'),
    TrackedApp(
        name: 'Telegram',
        appId: 'org.telegram.messenger',
        category: 'Messaging'),
    TrackedApp(
        name: 'Reddit', appId: 'com.reddit.frontpage', category: 'Social'),
    TrackedApp(
        name: 'Pinterest', appId: 'com.pinterest', category: 'Lifestyle'),
    TrackedApp(
        name: 'Chrome', appId: 'com.android.chrome', category: 'Utilities'),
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
