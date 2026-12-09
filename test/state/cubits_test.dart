import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/core/navigation/app_tab.dart';
import 'package:screenora/data/local/local_auth_repository.dart';
import 'package:screenora/data/local/local_family_repository.dart';
import 'package:screenora/data/local/local_notification_repository.dart';
import 'package:screenora/data/local/local_screen_time_repository.dart';
import 'package:screenora/data/local/local_settings_repository.dart';
import 'package:screenora/data/local/local_store.dart';
import 'package:screenora/data/models/child_profile.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/models/tracked_app.dart';
import 'package:screenora/data/repositories/auth_repository.dart';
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

  /// Set by tests that create a child profile first.
  late String pairingCode;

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

  });

  group('SessionCubit', () {
    SessionCubit build() {
      final family = LocalFamilyRepository(store);
      return SessionCubit(
        auth: LocalAuthRepository(store, family),
        family: family,
        screenTime: LocalScreenTimeRepository(store),
        notifications: LocalNotificationRepository(store),
      );
    }

    test('family mode is saved on the account and comes back after signing in again', () async {
      final cubit = build();
      await cubit.signIn('a@example.com', 'Secret1');
      expect(cubit.state.personal?.parentalModeEnabled, isFalse);
      await cubit.setParentalMode(true);
      expect(cubit.state.personal?.parentalModeEnabled, isTrue);

      await cubit.signOut();
      await cubit.signIn('b@example.com', 'Secret1');
      expect(cubit.state.personal?.parentalModeEnabled, isFalse);
      await cubit.signOut();
      await cubit.signIn('a@example.com', 'Secret1');
      expect(cubit.state.personal?.parentalModeEnabled, isTrue);

      final restored = build();
      await restored.restore();
      expect(restored.state.personal?.parentalModeEnabled, isTrue);
      await cubit.close();
      await restored.close();
    });

    test('offline accounts keep the name given at sign-up', () async {
      final cubit = build();
      expect(cubit.supportsGoogleSignIn, isFalse);
      await cubit.signUp('Sam Rivera', 'Sam@Example.com', 'Secret1');
      expect(cubit.state.personal?.name, 'Sam Rivera');
      await cubit.signOut();
      await cubit.signIn('sam@example.com', 'Secret1');
      expect(cubit.state.personal?.name, 'Sam Rivera');
      await cubit.signOut();
      await cubit.signIn('lee@example.com', 'Secret1');
      expect(cubit.state.personal?.name, 'lee');
      await cubit.close();
    });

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
      'pairing with an unknown code changes nothing; a profile code links the device',
      setUp: () async {
        final family = LocalFamilyRepository(store);
        pairingCode = (await family.addChild(parentEmail: 'p@example.com', name: 'Sam')).pairingCode!;
      },
      build: build,
      act: (cubit) async {
        expect(await cubit.pairDevice('NOPE'), isFalse);
        expect(await cubit.pairDevice('DEMO-KIDS'), isFalse);
        expect(await cubit.pairDevice(pairingCode), isTrue);
      },
      expect: () => [
        isA<SessionState>().having((s) => s.isChild, 'isChild', true),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'delete account with the password removes the account and its children',
      build: build,
      act: (cubit) async {
        await cubit.signIn('me@example.com', 'Secret1');
        await LocalFamilyRepository(store).addChild(parentEmail: 'me@example.com', name: 'Sam');
        await cubit.deleteAccount('Secret1');
      },
      skip: 2, // the sign-in states
      expect: () => [const SessionState()],
      verify: (_) async {
        expect(await LocalFamilyRepository(store).fetchChildren('me@example.com'), isEmpty);
        expect(await LocalAuthRepository(store, LocalFamilyRepository(store)).restoreSession(), isNull);
      },
    );

    test('a rejected password keeps the account and everything stored for it', () async {
      final family = LocalFamilyRepository(store);
      final cubit = SessionCubit(
        auth: _RejectingDeleteAuth(store, family),
        family: family,
        screenTime: LocalScreenTimeRepository(store),
        notifications: LocalNotificationRepository(store),
      );
      await cubit.signIn('me@example.com', 'Secret1');
      await family.addChild(parentEmail: 'me@example.com', name: 'Sam');

      await expectLater(cubit.deleteAccount('wrong'), throwsA(isA<AuthException>()));

      expect(cubit.state.personal?.email, 'me@example.com');
      expect(await family.fetchChildren('me@example.com'), hasLength(1));
      expect(await LocalAuthRepository(store, family).restoreSession(), isNotNull);
      await cubit.close();
    });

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
        await cubit.setDailyGoal(child, 60);
        await cubit.removeChild(child.id);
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
      setUp: () async {
        final family = LocalFamilyRepository(store);
        final child = await family.addChild(parentEmail: 'p@example.com', name: 'Sam');
        await family.linkDevice(child.pairingCode!);
        pairingCode = child.id;
      },
      build: () => FamilyCubit(LocalFamilyRepository(store)),
      act: (cubit) async => expect(
        await cubit.loadForChild(ChildSession(profileId: pairingCode, childName: 'Sam')),
        isTrue,
      ),
      expect: () => [
        isA<FamilyState>().having((s) => s.pairedChild?.name, 'child', 'Sam'),
      ],
    );

    test('an example profile saved by an older version is dropped', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.children: jsonEncode([
          {'id': 'SC-1', 'name': 'Leo', 'parentEmail': 'p@example.com', 'isSample': true},
          {'id': 'SC-2', 'name': 'Sam', 'parentEmail': 'p@example.com'},
        ]),
      });
      final repository = LocalFamilyRepository(await LocalStore.create());
      final children = await repository.fetchChildren('p@example.com');
      expect(children.map((c) => c.name), ['Sam']);
    });

    test('signing a child out unlinks the device and issues a new code', () async {
      final repository = LocalFamilyRepository(store);
      final cubit = FamilyCubit(repository);
      await cubit.loadForParent('p@example.com');
      final child = await cubit.addChild('Sam');
      final oldCode = child.pairingCode!;

      // The child links on this phone with the code.
      final linked = await repository.linkDevice(oldCode);
      final session = ChildSession(profileId: linked!.id, childName: linked.name);
      expect(await repository.fetchForChild(session), isNotNull);

      await cubit.signChildOut(child.id);
      final updated = cubit.state.findChild(child.id)!;
      expect(updated.linked, isFalse);
      expect(updated.pairingCode, isNot(oldCode));
      expect(await repository.fetchForChild(session), isNull);
      expect(await repository.findByCode(oldCode), isNull);
      await cubit.close();
    });

    test('refresh picks up a child phone that paired elsewhere', () async {
      final repository = LocalFamilyRepository(store);
      final cubit = FamilyCubit(repository);
      await cubit.loadForParent('p@example.com');
      final child = await cubit.addChild('Sam');
      expect(cubit.state.findChild(child.id)!.linked, isFalse);

      await repository.linkDevice(child.pairingCode!);
      await cubit.refresh();
      expect(cubit.state.findChild(child.id)!.linked, isTrue);
      await cubit.close();
    });

    test('refresh does nothing on a child device', () async {
      final cubit = FamilyCubit(LocalFamilyRepository(store));
      await cubit.refresh();
      expect(cubit.state, const FamilyState());
      await cubit.close();
    });
  });

  group('NotificationsCubit', () {
    const session = PersonalSession(name: 'A', email: 'a@example.com', parentalModeEnabled: false);
    const windDown = Schedule(
      id: 'wd',
      name: 'Wind-down',
      startMinutes: 22 * 60,
      endMinutes: 7 * 60,
      weekdays: [0, 1, 2, 3, 4, 5, 6],
    );
    final today = DateTime(2026, 12, 9);
    TrackedApp app(String id, {required int used, int? limit}) =>
        TrackedApp(name: id, appId: id, category: 'Social', minutesUsed: used, limit: limit);

    List<String> visibleIds(
      NotificationsState state, {
      bool reminders = true,
      Schedule? schedule = windDown,
      List<TrackedApp> apps = const [],
      DateTime? now,
    }) =>
        NotificationsCubit.visible(
          state,
          remindersEnabled: reminders,
          windDown: schedule,
          apps: apps,
          now: now ?? today,
        ).map((n) => n.id).toList();

    test('builds a schedule reminder and one alert per app at its limit', () {
      const state = NotificationsState();
      final apps = [
        app('com.at', used: 45, limit: 45),
        app('com.under', used: 10, limit: 45),
        app('com.blocked', used: 0, limit: 0),
        app('com.none', used: 300),
      ];
      expect(visibleIds(state, apps: apps), ['schedule:wd', 'limit:com.at:2026-12-9']);
      expect(visibleIds(state, apps: apps, reminders: false), ['limit:com.at:2026-12-9']);
      expect(
        visibleIds(state, schedule: windDown.copyWith(enabled: false)),
        isEmpty,
      );
    });

    test('a deleted limit alert comes back the next day', () {
      final apps = [app('com.at', used: 50, limit: 45)];
      const state = NotificationsState(dismissedIds: {'limit:com.at:2026-12-9'});
      expect(visibleIds(state, schedule: null, apps: apps), isEmpty);
      expect(
        visibleIds(state, schedule: null, apps: apps, now: DateTime(2026, 12, 10)),
        ['limit:com.at:2026-12-10'],
      );
    });

    test('mark read and dismiss are saved per user', () async {
      final cubit = NotificationsCubit(LocalNotificationRepository(store));
      await cubit.load(session);
      await cubit.markRead(['schedule:wd']);
      await cubit.dismiss('limit:com.at:2026-12-9');

      final reloaded = NotificationsCubit(LocalNotificationRepository(store));
      await reloaded.load(session);
      final items = NotificationsCubit.visible(
        reloaded.state,
        remindersEnabled: true,
        windDown: windDown,
        apps: [app('com.at', used: 50, limit: 45)],
        now: today,
      );
      expect(items.map((n) => n.id), ['schedule:wd']);
      expect(items.single.read, isTrue);

      // Another user starts fresh.
      await reloaded.load(
        const PersonalSession(name: 'B', email: 'b@example.com', parentalModeEnabled: false),
      );
      expect(reloaded.state, const NotificationsState());
      await cubit.close();
      await reloaded.close();
    });
  });
}

/// Local auth whose backend always rejects the delete-account password.
class _RejectingDeleteAuth extends LocalAuthRepository {
  _RejectingDeleteAuth(super.store, super.family);

  @override
  Future<void> deleteAccount(PersonalSession session, String? password) async {
    throw const AuthException('Incorrect password');
  }
}
