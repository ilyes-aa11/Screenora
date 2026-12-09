import 'data/api/api_auth_repository.dart';
import 'data/api/api_client.dart';
import 'data/api/api_family_repository.dart';
import 'data/api/synced_screen_time_repository.dart';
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
import 'data/services/device_info_service.dart';
import 'state/family/family_cubit.dart';
import 'state/navigation/navigation_cubit.dart';
import 'state/notifications/notifications_cubit.dart';
import 'state/screen_time/screen_time_cubit.dart';
import 'state/session/session_cubit.dart';
import 'state/settings/settings_cubit.dart';

/// Builds every repository and cubit the app needs.
///
/// ─── Connecting your backend ───────────────────────────────────────────
/// This is the only file that knows which implementation is used. Build with
/// `--dart-define=API_URL=http://<server>:<port>` to use the server for
/// accounts, pairing and family rules; without it everything runs on the
/// local (offline) repositories. Personal limits, settings and notifications stay
/// local either way (write an `Api…Repository` and swap it in here).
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
    final FamilyRepository familyRepository;
    final AuthRepository authRepository;
    final ScreenTimeRepository screenTimeRepository;
    if (backendConfigured) {
      final api = ApiClient(store);
      familyRepository = ApiFamilyRepository(api, store);
      authRepository = ApiAuthRepository(api, store);
      // Device data stays local; personal rules are backed up to the server.
      screenTimeRepository =
          SyncedScreenTimeRepository(LocalScreenTimeRepository(store), api, store);
    } else {
      final localFamily = LocalFamilyRepository(store);
      familyRepository = localFamily;
      authRepository = LocalAuthRepository(store, localFamily);
      screenTimeRepository = LocalScreenTimeRepository(store);
    }
    final SettingsRepository settingsRepository = LocalSettingsRepository(store);
    final NotificationRepository notificationRepository = LocalNotificationRepository(store);

    final dependencies = AppDependencies._(
      session: SessionCubit(
        auth: authRepository,
        family: familyRepository,
        screenTime: screenTimeRepository,
        notifications: notificationRepository,
        deviceInfo: const DeviceInfoService(),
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
