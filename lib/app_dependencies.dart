import 'data/local/local_auth_repository.dart';
import 'data/local/local_family_repository.dart';
import 'data/local/local_notification_repository.dart';
import 'data/local/local_screen_time_repository.dart';
import 'data/local/local_settings_repository.dart';
import 'data/local/local_store.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/family_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/screen_time_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'state/family_controller.dart';
import 'state/focus_timer_controller.dart';
import 'state/navigation_controller.dart';
import 'state/notification_controller.dart';
import 'state/screen_time_controller.dart';
import 'state/session_controller.dart';
import 'state/settings_controller.dart';

/// Builds every repository and controller the app needs.
///
/// ─── Connecting your backend ───────────────────────────────────────────
/// This is the only file that knows which implementation is used. Replace a
/// `Local…Repository` below with your own class that implements the same
/// interface (for example `ApiScreenTimeRepository(apiClient)`), and the rest
/// of the app keeps working unchanged.
/// ───────────────────────────────────────────────────────────────────────
class AppDependencies {
  AppDependencies._({
    required this.session,
    required this.settings,
    required this.screenTime,
    required this.focusTimer,
    required this.family,
    required this.notifications,
    required this.navigation,
  });

  final SessionController session;
  final SettingsController settings;
  final ScreenTimeController screenTime;
  final FocusTimerController focusTimer;
  final FamilyController family;
  final NotificationController notifications;
  final NavigationController navigation;

  static Future<AppDependencies> create() async {
    final store = await LocalStore.create();

    // Repositories — swap these for API implementations.
    final FamilyRepository familyRepository = LocalFamilyRepository(store);
    final AuthRepository authRepository = LocalAuthRepository(store, familyRepository);
    final ScreenTimeRepository screenTimeRepository = LocalScreenTimeRepository(store);
    final SettingsRepository settingsRepository = LocalSettingsRepository(store);
    final NotificationRepository notificationRepository = LocalNotificationRepository(store);

    final dependencies = AppDependencies._(
      session: SessionController(
        auth: authRepository,
        family: familyRepository,
        screenTime: screenTimeRepository,
        settings: settingsRepository,
        notifications: notificationRepository,
      ),
      settings: SettingsController(settingsRepository),
      screenTime: ScreenTimeController(screenTimeRepository),
      focusTimer: FocusTimerController(),
      family: FamilyController(familyRepository),
      notifications: NotificationController(notificationRepository),
      navigation: NavigationController(),
    );

    // Load what the first screen needs, so the app opens without flicker.
    await dependencies.settings.loadDevicePreferences();
    await dependencies.session.restore();
    return dependencies;
  }
}
