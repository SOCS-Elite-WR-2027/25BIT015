import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Single source of truth for the current date and time in Festivo.
///
/// Calendar state, festival countdowns, "upcoming festival" ordering and the
/// greeting on Home all derive from [now]/[today] so every screen agrees on
/// what day it is in the app's canonical timezone (`Asia/Kolkata`), no matter
/// which timezone the device itself is set to.
class AppTime {
  AppTime._();

  /// Canonical timezone for every date calculation in the app.
  static const String timezoneName = 'Asia/Kolkata';

  static bool _timeZonesReady = false;

  /// Loads the IANA timezone database once (safe to call repeatedly).
  static void ensureInitialized() {
    if (_timeZonesReady) return;
    try {
      tzdata.initializeTimeZones();
      _timeZonesReady = true;
    } catch (_) {
      // Database unavailable → [now] degrades to the device clock.
    }
  }

  /// Current instant expressed on the Asia/Kolkata wall clock.
  static DateTime now() {
    ensureInitialized();
    try {
      final tz.TZDateTime kolkata =
          tz.TZDateTime.now(tz.getLocation(timezoneName));
      return DateTime(
        kolkata.year,
        kolkata.month,
        kolkata.day,
        kolkata.hour,
        kolkata.minute,
        kolkata.second,
      );
    } catch (_) {
      return DateTime.now();
    }
  }

  /// Midnight of the current day on the Asia/Kolkata wall clock.
  static DateTime today() {
    final DateTime current = now();
    return DateTime(current.year, current.month, current.day);
  }
}

/// Number of whole calendar days from [from] to [to], clamped at `0`.
///
/// Both arguments are reduced to their date component and compared in UTC so
/// daylight-saving transitions can never shift the result by a day. The return
/// value is never negative: a date that has already passed counts as `0`
/// ("today"/"ongoing") instead of showing a reverse countdown.
int daysBetween(DateTime from, DateTime to) {
  final DateTime start = DateTime.utc(from.year, from.month, from.day);
  final DateTime end = DateTime.utc(to.year, to.month, to.day);
  final int days = end.difference(start).inDays;
  return days < 0 ? 0 : days;
}
