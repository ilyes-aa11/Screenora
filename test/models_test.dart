import 'package:flutter_test/flutter_test.dart';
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
      weekdays: [0, 1, 2, 3, 4],
    );

    test('labels', () {
      expect(schedule.timeLabel, '10:00 PM – 7:00 AM');
      expect(schedule.daysLabel, 'Mon – Fri');
      expect(schedule.toggleDay(5).toggleDay(6).daysLabel, 'Every day');
      expect(schedule.copyWith(weekdays: [0, 2]).daysLabel, 'Mon, Wed');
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
    const child = ChildProfile(code: 'SC-1', name: 'Leo', parentEmail: 'a@b.c');
    final limited = child.withAppLimit('YouTube', 30);
    expect(limited.limits, {'YouTube': 30});
    expect(limited.withAppLimit('YouTube', null).limits, isEmpty);
    expect(ChildProfile.fromJson(limited.toJson()).limits, {'YouTube': 30});
  });

  test('Session JSON round trip', () {
    const personal = PersonalSession(name: 'Alex', email: 'alex@example.com');
    final restored = Session.fromJson(personal.toJson());
    expect(restored, isA<PersonalSession>());
    expect((restored! as PersonalSession).email, 'alex@example.com');
    expect(Session.fromJson(const ChildSession(code: 'X').toJson()),
        isA<ChildSession>());
  });
}
