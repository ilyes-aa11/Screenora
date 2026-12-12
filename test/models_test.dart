import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/data/models/child_device.dart';
import 'package:screenora/data/models/child_profile.dart';
import 'package:screenora/data/models/schedule.dart';
import 'package:screenora/data/models/session.dart';
import 'package:screenora/data/models/tracked_app.dart';

void main() {
  group('Schedule', () {
    const schedule = Schedule(
      id: 'a',
      name: 'Wind-down',
      startMinutes: 22 * 60,
      endMinutes: 7 * 60,
      weekdays: [1, 2, 3, 4, 5],
    );

    test('labels', () {
      expect(schedule.timeLabel, '10:00 PM – 7:00 AM');
      expect(schedule.daysLabel, 'Mon – Fri');
      expect(schedule.toggleDay(0).toggleDay(6).daysLabel, 'Every day');
      expect(schedule.copyWith(weekdays: [6, 0]).daysLabel, 'Sat – Sun');
      expect(schedule.copyWith(weekdays: [3, 0, 1]).daysLabel, 'Sun, Mon, Wed');
    });

    test('JSON round trip', () {
      final copy = Schedule.fromJson(schedule.toJson());
      expect(copy.toJson(), schedule.toJson());
    });
  });

  test('TrackedApp limit states', () {
    const app = TrackedApp(
      name: 'TikTok',
      appId: 'com.zhiliaoapp.musically',
      category: 'Social',
      minutesUsed: 45,
      limit: 45,
    );
    expect(app.limitReached, isTrue);
    expect(app.withLimit(0).isBlocked, isTrue);
    expect(app.withLimit(null).hasLimit, isFalse);
  });

  test('ChildProfile withAppLimit adds and removes rules', () {
    const child = ChildProfile(id: '7', name: 'Leo', parentEmail: 'a@b.c');
    final limited = child.withAppLimit('com.google.android.youtube', 30);
    expect(limited.limits, {'com.google.android.youtube': 30});
    expect(limited.withAppLimit('com.google.android.youtube', null).limits, isEmpty);
    expect(ChildProfile.fromJson(limited.toJson()).limits, {'com.google.android.youtube': 30});
  });

  test('ChildProfile pairing code expiry and JSON round trip', () {
    final now = DateTime(2026, 12, 9, 10);
    final child = ChildProfile(
      id: '7',
      name: 'Leo',
      parentEmail: 'a@b.c',
      pairingCode: 'ABCD2345',
      pairingExpiresAt: now.add(const Duration(minutes: 15)),
      lastSeenAt: now,
    );
    expect(child.hasLivePairingCode(now), isTrue);
    expect(child.hasLivePairingCode(now.add(const Duration(minutes: 16))), isFalse);
    expect(child.copyWith(pairingCode: () => null).hasLivePairingCode(now), isFalse);
    // Local demo codes have no expiry.
    expect(const ChildProfile(id: 'X', name: 'L', parentEmail: '', pairingCode: 'X').hasLivePairingCode(), isTrue);

    final restored = ChildProfile.fromJson(child.toJson());
    expect(restored.id, '7');
    expect(restored.pairingCode, 'ABCD2345');
    expect(restored.pairingExpiresAt, child.pairingExpiresAt);
    expect(restored.lastSeenAt, now);
  });

  test('A child profile saved with only a code keeps it as id and pairing code', () {
    final legacy = ChildProfile.fromJson({'code': 'SC-1A2B3C4D', 'name': 'Sam', 'parentEmail': 'p@x.y'});
    expect(legacy.id, 'SC-1A2B3C4D');
    expect(legacy.pairingCode, 'SC-1A2B3C4D');
  });

  test('Session JSON round trip', () {
    const personal = PersonalSession(name: 'Alex', email: 'alex@example.com', parentalModeEnabled: false);
    final restored = Session.fromJson(personal.toJson());
    expect(restored, isA<PersonalSession>());
    expect((restored! as PersonalSession).email, 'alex@example.com');
    final child = Session.fromJson(
      const ChildSession(profileId: '42', childName: 'Sam', token: 't').toJson(),
    )! as ChildSession;
    expect(child.profileId, '42');
    expect(child.childName, 'Sam');
    expect(child.token, 't');
    expect(child.storageKey, '42');
  });

  test('A child session saved with only a pairing code still restores', () {
    final legacy = Session.fromJson({'role': 'child', 'code': 'ABCD1234'})! as ChildSession;
    expect(legacy.profileId, 'ABCD1234');
    expect(legacy.token, isNull);
  });

  test('ChildDevice caps its fields to the server column sizes', () {
    final json = ChildDevice(androidId: 'a' * 80, deviceName: '  ${'n' * 150}  ').toJson();
    expect((json['androidId'] as String).length, 64);
    expect((json['deviceName'] as String).length, 100);
  });
}
