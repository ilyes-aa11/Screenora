/// Small, pure helpers for turning numbers into display text.
abstract final class Formatters {
  static const weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// `45` → `45m`, `90` → `1h 30m`, `120` → `2h`.
  static String duration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
  }

  /// `270` → `04 hr 30 min`.
  static String longDuration(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final rest = (minutes % 60).toString().padLeft(2, '0');
    return '$hours hr $rest min';
  }

  /// Minutes since midnight → `9:05 PM`.
  static String clockTime(int minutesOfDay) {
    final hours = minutesOfDay ~/ 60;
    final minutes = minutesOfDay % 60;
    final hour12 = hours % 12 == 0 ? 12 : hours % 12;
    final period = hours < 12 ? 'AM' : 'PM';
    return '$hour12:${minutes.toString().padLeft(2, '0')} $period';
  }

  /// Seconds → `24:59`.
  static String countdown(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  /// `Friday, Oct 24`.
  static String longDate(DateTime date) {
    return '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}';
  }

  /// `Alex Morgan` → `AM`.
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0]).join().toUpperCase();
  }

  /// A greeting that matches the time of day.
  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 18) return 'Good afternoon';
    return 'Good evening';
  }
}
