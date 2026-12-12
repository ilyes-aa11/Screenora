import '../../l10n/l10n.dart';

/// Small, pure helpers for turning numbers into display text.
///
/// Text follows the language on screen ([L10n.current]).
abstract final class Formatters {
  static AppLocalizations get _l10n => L10n.current;

  /// Full day name. [day] uses 0 = Sunday … 6 = Saturday.
  static String weekdayName(int day) {
    final l = _l10n;
    return [
      l.weekdaySunday,
      l.weekdayMonday,
      l.weekdayTuesday,
      l.weekdayWednesday,
      l.weekdayThursday,
      l.weekdayFriday,
      l.weekdaySaturday,
    ][day];
  }

  /// `Sun`, `Mon`… [day] uses 0 = Sunday.
  static String weekdayShort(int day) {
    final l = _l10n;
    return [
      l.weekdayShortSunday,
      l.weekdayShortMonday,
      l.weekdayShortTuesday,
      l.weekdayShortWednesday,
      l.weekdayShortThursday,
      l.weekdayShortFriday,
      l.weekdayShortSaturday,
    ][day];
  }

  /// `Su`, `Mo`… for small day circles. [day] uses 0 = Sunday.
  static String weekdayMini(int day) {
    final l = _l10n;
    return [
      l.weekdayMiniSunday,
      l.weekdayMiniMonday,
      l.weekdayMiniTuesday,
      l.weekdayMiniWednesday,
      l.weekdayMiniThursday,
      l.weekdayMiniFriday,
      l.weekdayMiniSaturday,
    ][day];
  }

  /// Short month name. [month] is 1 = January … 12 = December.
  static String monthShort(int month) {
    final l = _l10n;
    return [
      l.monthJan,
      l.monthFeb,
      l.monthMar,
      l.monthApr,
      l.monthMay,
      l.monthJun,
      l.monthJul,
      l.monthAug,
      l.monthSep,
      l.monthOct,
      l.monthNov,
      l.monthDec,
    ][month - 1];
  }

  /// `45` → `45m`, `90` → `1h 30m`, `120` → `2h`.
  static String duration(int minutes) {
    if (minutes < 60) return _l10n.durationMinutes(minutes);
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? _l10n.durationHours(hours) : _l10n.durationHoursMinutes(hours, rest);
  }

  /// `270` → `04 hr 30 min`.
  static String longDuration(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final rest = (minutes % 60).toString().padLeft(2, '0');
    return _l10n.longDuration(hours, rest);
  }

  /// Minutes since midnight → `9:05 PM` (or `21:05` where a 24-hour clock is usual).
  static String clockTime(int minutesOfDay) {
    final hours = minutesOfDay ~/ 60;
    final minutes = (minutesOfDay % 60).toString().padLeft(2, '0');
    if (_l10n.use24HourClock == 'true') {
      return '${hours.toString().padLeft(2, '0')}:$minutes';
    }
    final hour12 = hours % 12 == 0 ? 12 : hours % 12;
    final period = hours < 12 ? _l10n.timeAm : _l10n.timePm;
    return '$hour12:$minutes $period';
  }

  /// Seconds → `24:59`.
  static String countdown(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  /// `Friday, Oct 24`.
  static String longDate(DateTime date) {
    return _l10n.longDate(weekdayName(date.weekday % 7), monthShort(date.month), date.day);
  }

  /// `Alex Morgan` → `AM`.
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0]).join().toUpperCase();
  }

  /// A greeting that matches the time of day.
  static String greeting(DateTime now) {
    if (now.hour < 12) return _l10n.greetingMorning;
    if (now.hour < 18) return _l10n.greetingAfternoon;
    return _l10n.greetingEvening;
  }
}
