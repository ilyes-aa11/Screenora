import 'package:flutter_test/flutter_test.dart';
import 'package:screenora/core/utils/formatters.dart';

void main() {
  group('Formatters.duration', () {
    test('shows minutes under an hour', () => expect(Formatters.duration(45), '45m'));
    test('shows whole hours', () => expect(Formatters.duration(120), '2h'));
    test('shows hours and minutes', () => expect(Formatters.duration(90), '1h 30m'));
  });

  test('clockTime uses a 12-hour clock', () {
    expect(Formatters.clockTime(0), '12:00 AM');
    expect(Formatters.clockTime(22 * 60), '10:00 PM');
    expect(Formatters.clockTime(12 * 60 + 5), '12:05 PM');
  });

  test('countdown pads seconds', () => expect(Formatters.countdown(1499), '24:59'));

  test('initials takes the first two words', () {
    expect(Formatters.initials('Alex Morgan'), 'AM');
    expect(Formatters.initials('leo'), 'L');
  });
}
