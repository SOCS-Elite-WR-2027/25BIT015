import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/models.dart';
import '../data/seed/festival_seed.dart';

/// Local festival reminder scheduler using `flutter_local_notifications` and
/// `Asia/Kolkata` timezone by default.
///
/// Uses deterministic notification IDs derived from `(festivalId, leadDays)` so
/// rescheduling never creates duplicates.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String defaultTimezone = 'Asia/Kolkata';
  static const String _channelId = 'festivo_reminders';
  static const String _channelName = 'Festival Reminders';
  static const String _channelDescription =
      'Upcoming Tamil festival and celebration reminders from Festivo.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(defaultTimezone));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    try {
      await _plugin.initialize(settings);
      final AndroidFlutterLocalNotificationsPlugin? androidImpl =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.defaultImportance,
        ),
      );
      _initialized = true;
    } catch (_) {
      // Safe no-op in headless widget tests or unsupported platforms.
    }
  }

  /// Requests POST_NOTIFICATIONS runtime permission on Android 13+.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await initialize();
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImpl =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl == null) return true;
      final bool? granted = await androidImpl.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Deterministic notification ID preventing duplicates.
  int notificationIdFor(String festivalId, int leadDays) {
    final int hash = festivalId.codeUnits.fold<int>(
      17,
      (prev, unit) => (prev * 31 + unit) & 0x00FFFFFF,
    );
    return (hash * 100 + leadDays.clamp(0, 99)) & 0x7FFFFFFF;
  }

  /// Schedules reminders for [festival] for every lead time in [leadDaysList].
  /// Returns the number of future reminders successfully queued.
  Future<int> scheduleFestivalReminders({
    required Festival festival,
    required List<int> leadDaysList,
    int hour = 9,
    int minute = 0,
    String lang = 'en',
  }) async {
    if (kIsWeb) return 0;
    await initialize();
    if (!_initialized) return 0;

    final tz.Location location = _safeLocation(defaultTimezone);
    final tz.TZDateTime now = tz.TZDateTime.now(location);
    final DateTime nextDate = nextOccurrenceOf(festival, now);
    int scheduled = 0;

    for (final int lead in leadDaysList.toSet()) {
      final int id = notificationIdFor(festival.id, lead);
      // Cancel any existing notification with the same ID first.
      await _plugin.cancel(id);

      final tz.TZDateTime target = tz.TZDateTime(
        location,
        nextDate.year,
        nextDate.month,
        nextDate.day,
        hour,
        minute,
      ).subtract(Duration(days: lead));

      if (!target.isAfter(now)) continue;

      final String title = lang == 'ta'
          ? '${festival.nameTa} நினைவூட்டல்'
          : '${festival.nameEn} is coming up!';
      final String label = festival.dateLabelForYear(nextDate.year);
      final String body = lead == 0
          ? (lang == 'ta'
              ? 'இன்று ${festival.nameTa}. இனிய நல்வாழ்த்துக்கள்!'
              : 'Today is ${festival.nameEn}. Wishing you a joyful celebration!')
          : (lang == 'ta'
              ? '${festival.nameTa} இன்னும் $lead நாட்களில் ($label).'
              : '${festival.nameEn} is in $lead ${lead == 1 ? "day" : "days"} ($label).');

      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          target,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        scheduled++;
      } catch (_) {
        // Ignore platform scheduling failures cleanly.
      }
    }
    return scheduled;
  }

  /// Schedules a single custom reminder at [dateTime].
  Future<bool> scheduleCustomReminder({
    required String key,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    if (kIsWeb) return false;
    await initialize();
    if (!_initialized) return false;

    final tz.Location location = _safeLocation(defaultTimezone);
    final tz.TZDateTime target = tz.TZDateTime.from(dateTime, location);
    if (!target.isAfter(tz.TZDateTime.now(location))) return false;

    final int id = notificationIdFor(key, 99);
    await _plugin.cancel(id);
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        target,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelFestivalReminders(String festivalId) async {
    if (kIsWeb || !_initialized) return;
    for (final int lead in <int>[0, 1, 3, 7, 14, 30, 99]) {
      try {
        await _plugin.cancel(notificationIdFor(festivalId, lead));
      } catch (_) {}
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<int> pendingCount() async {
    if (kIsWeb || !_initialized) return 0;
    try {
      final List<PendingNotificationRequest> pending =
          await _plugin.pendingNotificationRequests();
      return pending.length;
    } catch (_) {
      return 0;
    }
  }

  tz.Location _safeLocation(String name) {
    try {
      return tz.getLocation(name);
    } catch (_) {
      return tz.UTC;
    }
  }
}
