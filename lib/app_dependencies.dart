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
import 'state/family/family_cubit.dart';
import 'state/navigation/navigation_cubit.dart';
import 'state/notifications/notifications_cubit.dart';
import 'state/screen_time/screen_time_cubit.dart';
import 'state/session/session_cubit.dart';
import 'state/settings/settings_cubit.dart';

/// Builds every repository and cubit the app needs.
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
    required this.family,
    required this.notifications,
    required this.navigation,
  });

  final SessionCubit session;
  final SettingsCubit settings;
  final ScreenTimeCubit screenTime;
  final FamilyCubit family;
  final NotificationsCubit notifications;
  final NavigationCubit navigation;

  static Future<AppDependencies> create() async {
    final store = await LocalStore.create();

    // Repositories — swap these for API implementations.
    final FamilyRepository familyRepository = LocalFamilyRepository(store);
    final AuthRepository authRepository = LocalAuthRepository(store, familyRepository);
    final ScreenTimeRepository screenTimeRepository = LocalScreenTimeRepository(store);
    final SettingsRepository settingsRepository = LocalSettingsRepository(store);
    final NotificationRepository notificationRepository = LocalNotificationRepository(store);

    final dependencies = AppDependencies._(
      session: SessionCubit(
        auth: authRepository,
        family: familyRepository,
        screenTime: screenTimeRepository,
        settings: settingsRepository,
        notifications: notificationRepository,
      ),
      settings: SettingsCubit(settingsRepository),
      screenTime: ScreenTimeCubit(screenTimeRepository),
      family: FamilyCubit(familyRepository),
      notifications: NotificationsCubit(notificationRepository),
      navigation: NavigationCubit(),
    );

    // Load what the first screen needs, so the app opens without flicker.
    await dependencies.settings.loadDevicePreferences();
    await dependencies.session.restore();
    return dependencies;
  }
}
