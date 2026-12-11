import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screenora/l10n/l10n.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screenora/app.dart';
import 'package:screenora/app_dependencies.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppDependencies> pumpApp(WidgetTester tester, List<Locale> phoneLocales, {Map<String, Object>? prefs}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  SharedPreferences.setMockInitialValues(prefs ?? {});
  tester.platformDispatcher.localesTestValue = phoneLocales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final deps = await tester.runAsync(AppDependencies.create);
  await tester.pumpWidget(ScreenoraApp(dependencies: deps!));
  await tester.pump(const Duration(milliseconds: 100));
  return deps;
}

/// Answers the native channel like a phone with a few apps and two weeks of
/// history, so the tabs have real content to lay out. Other methods behave
/// as if not on Android.
void mockDevice(WidgetTester tester) {
  const channel = MethodChannel('screenora/screen_time');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    switch (call.method) {
      case 'hasUsagePermission' || 'canDrawOverlays':
        return true;
      case 'getInstalledAppsWithUsage':
        return [
          {'appId': 'com.video', 'name': 'Application vidéo au nom très long', 'category': 'Video', 'usageMs': 50 * 60000},
          {'appId': 'com.chat', 'name': 'Messagerie', 'category': 'Social', 'usageMs': 125 * 60000},
          {'appId': 'com.game', 'name': 'Jeu', 'category': 'Games', 'usageMs': 0},
        ];
      case 'getDailyScreenTime':
        final days = (call.arguments as Map)['days'] as int;
        return [null, for (var i = 1; i < days; i++) (90 + 37 * i) * 60000];
    }
    throw MissingPluginException();
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

void main() {
  testWidgets('Arabic phone opens in Arabic', (tester) async {
    await pumpApp(tester, const [Locale('ar', 'DZ')]);
    expect(find.text('أنشئ حسابك'), findsOneWidget);
  });

  testWidgets('French phone opens in French', (tester) async {
    await pumpApp(tester, const [Locale('fr', 'FR')]);
    expect(find.text('Créez votre compte'), findsOneWidget);
  });

  testWidgets('Unsupported phone language falls back to English', (tester) async {
    await pumpApp(tester, const [Locale('de', 'DE')]);
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('Saved choice overrides the phone language', (tester) async {
    await pumpApp(tester, const [Locale('ar')], prefs: {'language': '"fr"'});
    expect(find.text('Créez votre compte'), findsOneWidget);
  });

  for (final code in ['ar', 'fr']) {
    testWidgets('Every tab renders in "$code" without layout errors', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      mockDevice(tester);
      final deps = await pumpApp(tester, [Locale(code)], prefs: {
        'session': '{"role":"personal","name":"Alex Morgan","email":"alex@example.com"}',
        'family_owners': '["alex@example.com"]',
        // One app at its limit (shows an alert), one blocked.
        'apps:alex@example.com': '{"com.video":45,"com.game":0}',
      });
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump(const Duration(seconds: 1));
      final screenTime = deps.screenTime.state;
      expect(screenTime.apps, hasLength(3));
      expect(screenTime.weeklyActivity!.previousWeek.whereType<int>(), hasLength(6));

      final l = lookupAppLocalizations(Locale(code));
      for (final tab in [l.tabAppLimits, l.tabSchedules, l.tabChildren, l.tabSettings, l.tabOverview]) {
        await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(); // let the tab-switch animation drop the old tab
        // Scroll through the whole tab so every card gets laid out.
        for (var i = 0; i < 6; i++) {
          // Drag on the screen, so it reaches the visible tab during transitions too.
          await tester.dragFrom(const Offset(196, 420), const Offset(0, -600));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }
      expect(find.text(l.overviewTitle), findsNothing); // scrolled past the top

      // Switching language from Settings updates the app at once.
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.tabSettings)));
      await tester.pump(const Duration(seconds: 1));
      await tester.dragUntilVisible(find.text('English'), find.byType(Scrollable).first, const Offset(0, -200));
      await tester.tap(find.text('English'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Language'), findsOneWidget);
    });
  }

  // Kept in this file: google_fonts only tries to load each font once per
  // isolate, and the tests above make that attempt, so this test doesn't
  // hit the "font not in assets" error that runtime fetching being off causes.
  testWidgets('Pulling down on a tab reloads its data', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    var usageReads = 0;
    const channel = MethodChannel('screenora/screen_time');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'hasUsagePermission' || 'canDrawOverlays':
          return true;
        case 'getInstalledAppsWithUsage':
          usageReads++;
          return [
            {'appId': 'com.chat', 'name': 'Chat', 'category': 'Social', 'usageMs': 30 * 60000},
          ];
      }
      throw MissingPluginException();
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await pumpApp(tester, const [Locale('fr')], prefs: {
      'session': '{"role":"personal","name":"Alex Morgan","email":"alex@example.com"}',
      'family_owners': '["alex@example.com"]',
    });
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 1));

    final l = lookupAppLocalizations(const Locale('fr'));
    for (final tab in [l.tabOverview, l.tabAppLimits, l.tabSchedules, l.tabChildren]) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      // The tab that was just left may still be fading out: pull on the new one.
      final indicator = find.byType(RefreshIndicator).last;
      expect(indicator, findsOneWidget, reason: tab);

      final before = usageReads;
      await tester.fling(indicator, const Offset(0, 400), 1000);
      await tester.pump(); // start the indicator
      await tester.pump(const Duration(seconds: 1)); // let it reach "refresh"
      await tester.pump(const Duration(seconds: 1));
      expect(usageReads, greaterThan(before), reason: tab);
    }
  });
}
