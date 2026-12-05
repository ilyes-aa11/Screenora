import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/core/navigation/app_tab.dart';
import 'package:screenora/data/local/demo_data.dart';
import 'package:screenora/data/local/local_auth_repository.dart';
import 'package:screenora/data/local/local_family_repository.dart';
import 'package:screenora/data/local/local_notification_repository.dart';
import 'package:screenora/data/local/local_screen_time_repository.dart';
import 'package:screenora/data/local/local_settings_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/child_profile.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/l10n/l10n.dart';
import 'package:screenora/state/family/family_cubit.dart';
import 'package:screenora/state/navigation/navigation_cubit.dart';
import 'package:screenora/state/notifications/notifications_cubit.dart';
import 'package:screenora/state/session/session_cubit.dart';
import 'package:screenora/state/settings/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.create();
  });

  group('NavigationCubit', () {
    blocTest<NavigationCubit, NavigationState>(
      'go switches tabs and counts edit requests',
      build: NavigationCubit.new,
      act: (cubit) => cubit
        ..go(AppTab.schedules)
        ..go(AppTab.appLimits, editApp: 'TikTok')
        ..reset(),
      expect: () => const [
        NavigationState(current: AppTab.schedules),
        NavigationState(current: AppTab.appLimits, appToEdit: 'TikTok', editRequest: 1),
        NavigationState(editRequest: 1),
      ],
    );
  });

  group('SettingsCubit', () {
    blocTest<SettingsCubit, SettingsState>(
      'changes are emitted and saved',
      build: () => SettingsCubit(LocalSettingsRepository(store)),
      act: (cubit) async {
        await cubit.setLanguage(AppLanguage.arabic);
        await cubit.setThemeMode(ThemeMode.dark);
        await cubit.setRemindersEnabled(false);
      },
      expect: () => const [
        SettingsState(language: AppLanguage.arabic),
        SettingsState(language: AppLanguage.arabic, themeMode: ThemeMode.dark),
        SettingsState(
          language: AppLanguage.arabic,
          themeMode: ThemeMode.dark,
          remindersEnabled: false,
        ),
      ],
      verify: (_) async {
        final reloaded = SettingsCubit(LocalSettingsRepository(store));
        await reloaded.loadDevicePreferences();
        expect(
          reloaded.state,
          const SettingsState(
            language: AppLanguage.arabic,
            themeMode: ThemeMode.dark,
            remindersEnabled: false,
          ),
        );
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'family mode is loaded per account',
      build: () => SettingsCubit(LocalSettingsRepository(store)),
      act: (cubit) async {
        await cubit.setFamilyEnabled('a@example.com', true);
        await cubit.loadForSession(const PersonalSession(name: 'B', email: 'b@example.com'));
        await cubit.loadForSession(const PersonalSession(name: 'A', email: 'a@example.com'));
      },
      expect: () => const [
        SettingsState(familyEnabled: true),
        SettingsState(),
        SettingsState(familyEnabled: true),
      ],
    );
  });

  group('SessionCubit', () {
    SessionCubit build() {
      final family = LocalFamilyRepository(store);
      return SessionCubit(
        auth: LocalAuthRepository(store, family),
        family: family,
        screenTime: LocalScreenTimeRepository(store),
        settings: LocalSettingsRepository(store),
        notifications: LocalNotificationRepository(store),
      );
    }

    blocTest<SessionCubit, SessionState>(
      'sign in shows busy, then the account; sign out clears it',
      build: build,
      act: (cubit) async {
        await cubit.signIn('Me@Example.com', 'Secret1');
        await cubit.signOut();
      },
      expect: () => [
        const SessionState(isBusy: true),
        isA<SessionState>()
            .having((s) => s.isBusy, 'isBusy', false)
            .having((s) => s.personal?.email, 'email', 'me@example.com'),
        const SessionState(),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'pairing with an unknown code changes nothing; the demo code links the device',
      build: build,
      act: (cubit) async {
        expect(await cubit.pairDevice('NOPE'), isFalse);
        expect(await cubit.pairDevice(DemoData.demoChildCode), isTrue);
      },
      expect: () => [
        isA<SessionState>().having((s) => s.isChild, 'isChild', true),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'restore picks up the saved session',
      setUp: () async {
        final family = LocalFamilyRepository(store);
        await LocalAuthRepository(store, family).signIn(email: 'x@example.com', password: 'p');
      },
      build: build,
      act: (cubit) => cubit.restore(),
      expect: () => [
        isA<SessionState>().having((s) => s.personal?.email, 'email', 'x@example.com'),
      ],
    );
  });

  group('FamilyCubit', () {
    blocTest<FamilyCubit, FamilyState>(
      'add, update and remove a child',
      build: () => FamilyCubit(LocalFamilyRepository(store)),
      act: (cubit) async {
        await cubit.loadForParent('p@example.com');
        final child = await cubit.addChild('Sam');
        await cubit.updateChild(child.copyWith(dailyGoal: 60));
        await cubit.removeChild(child.code);
      },
      expect: () => [
        const FamilyState(),
        isA<FamilyState>()
            .having((s) => s.children.single.name, 'name', 'Sam')
            .having((s) => s.statusOf(s.children.single), 'status', ChildStatus.disconnected),
        isA<FamilyState>().having((s) => s.children.single.dailyGoal, 'goal', 60),
        const FamilyState(),
      ],
    );

    blocTest<FamilyCubit, FamilyState>(
      'a child device loads its paired profile',
      build: () => FamilyCubit(LocalFamilyRepository(store)),
      act: (cubit) async => expect(await cubit.loadForChild(DemoData.demoChildCode), isTrue),
      expect: () => [
        isA<FamilyState>().having((s) => s.pairedChild?.name, 'child', DemoData.demoChild.name),
      ],
    );
  });

  group('NotificationsCubit', () {
    const session = PersonalSession(name: 'A', email: 'a@example.com');

    blocTest<NotificationsCubit, NotificationsState>(
      'mark read and dismiss are saved per user',
      build: () => NotificationsCubit(LocalNotificationRepository(store)),
      act: (cubit) async {
        await cubit.load(session);
        await cubit.markRead([NotificationIds.windDown]);
        await cubit.dismiss(NotificationIds.weeklyReport);
      },
      skip: 1,
      expect: () => [
        isA<NotificationsState>().having(
          (s) => s.items.firstWhere((n) => n.id == NotificationIds.windDown).read,
          'wind-down read',
          true,
        ),
        isA<NotificationsState>().having(
          (s) => s.items.map((n) => n.id),
          'ids',
          isNot(contains(NotificationIds.weeklyReport)),
        ),
      ],
      verify: (_) async {
        final reloaded = NotificationsCubit(LocalNotificationRepository(store));
        await reloaded.load(session);
        expect(
            reloaded.state.items.map((n) => n.id), isNot(contains(NotificationIds.weeklyReport)));
      },
    );

    test('visible hides the limit alert until the app reaches its limit', () {
      const state = NotificationsState(items: DemoData.notifications);
      List<String> visibleIds(int minutesUsed) => NotificationsCubit.visible(
            state,
            remindersEnabled: false,
            windDown: null,
            apps: [
              TrackedApp(
                name: 'TikTok',
                appId: 'com.zhiliaoapp.musically',
                category: 'Social',
                minutesUsed: minutesUsed,
                limit: 45,
              ),
            ],
          ).map((n) => n.id).toList();

      expect(visibleIds(10), [NotificationIds.weeklyReport]);
      expect(visibleIds(45), [NotificationIds.tiktokLimit, NotificationIds.weeklyReport]);
    });
  });
}
