import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/main.dart';
import 'package:screenora/screens/rules.dart';

void main() {
  testWidgets('sign-in switches between personal, parent, and child', (
    tester,
  ) async {
    const channel = MethodChannel('screenora/device');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(460, 920);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const Screenora());
    await tester.pumpAndSettle();
    expect(find.text('Email Address'), findsOneWidget);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Screenora Account'), findsOneWidget);

    await tester.tap(find.text('Child'));
    await tester.pumpAndSettle();
    expect(find.text('Family Link Code'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);

    await tester.tap(find.text('Parent'));
    await tester.pumpAndSettle();
    expect(find.text('Email Address'), findsOneWidget);
  });

  test('overnight schedule belongs to its start day', () {
    final rule = {
      'enabled': true,
      'days': [5],
      'start': 22 * 60,
      'end': 7 * 60,
    };
    expect(windowActive(rule, {'weekday': 6, 'minute': 6 * 60}), isTrue);
    expect(windowActive(rule, {'weekday': 6, 'minute': 7 * 60}), isFalse);
    expect(windowActive(rule, {'weekday': 7, 'minute': 6 * 60}), isFalse);
  });
}
