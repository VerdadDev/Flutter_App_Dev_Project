import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

/// Manages all local push-notification scheduling for the app.
///
/// Uses `flutter_local_notifications` with timezone-aware scheduling so
/// notifications fire at the correct wall-clock time regardless of DST.
/// All public methods are safe to call before [init] completes — [init] is
/// idempotent and re-entrant calls return immediately after the first run.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  /// Android notification channel configuration shared by all task reminders.
  /// High importance ensures the notification makes a sound and appears as a
  /// heads-up banner on Android 8+.
  static const _channelDetails = AndroidNotificationDetails(
    'task_reminders',
    'Task Reminders',
    channelDescription: 'Reminders for your scheduled tasks',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    color: Color(0xFF3B5BDB),
  );

  // ── Initialization ────────────────────────────────────────────────────────

  /// Initializes the notification plugin and timezone data.
  ///
  /// Safe to call multiple times — subsequent calls return immediately due to
  /// the [_initialized] guard. The timezone is hardcoded to Asia/Manila for
  /// reliable behaviour on Philippine devices (some Android ROMs report
  /// incorrect system timezones).
  static Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    // Always hardcode Asia/Manila — reliable for PH devices
    tz.setLocalLocation(tz.getLocation('Asia/Manila'));
    debugPrint('Timezone set to: Asia/Manila');
    debugPrint('Current TZ time: ${tz.TZDateTime.now(tz.local)}');

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (_) {}, // handle tap-to-open here if needed
    );

    // Create the persistent notification channel required on Android 8+.
    // Creating it again if it already exists is a no-op.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'task_reminders',
            'Task Reminders',
            description: 'Reminders for your scheduled tasks',
            importance: Importance.high,
          ),
        );

    _initialized = true;
  }

  // ── Permission Requests ───────────────────────────────────────────────────

  /// Requests the runtime notification permission introduced in Android 13
  /// (API 33). Returns `true` if the user grants permission, `false` otherwise.
  static Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    debugPrint('Notification permission granted: $granted');
    return granted ?? false;
  }

  /// Requests the SCHEDULE_EXACT_ALARM permission introduced in Android 12
  /// (API 31). Returns `true` if the app can schedule exact alarms.
  ///
  /// Without this permission the plugin falls back to inexact delivery, which
  /// may fire several minutes late. The method is safe to call even if the
  /// permission is already granted.
  static Future<bool> requestExactAlarmPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canExact = await android?.canScheduleExactNotifications() ?? false;
    debugPrint('Can schedule exact: $canExact');
    if (!canExact) {
      await android?.requestExactAlarmsPermission();
    }
    return await android?.canScheduleExactNotifications() ?? false;
  }

  // ── Scheduling ────────────────────────────────────────────────────────────

  /// Schedules a notification for a task to fire today at [startTime].
  ///
  /// If the start time has already passed for today, the notification is
  /// skipped (no next-day rescheduling — repeat tasks are rescheduled on the
  /// next app launch).
  ///
  /// The numeric notification ID is derived from the task's string [id] via
  /// `hashCode % 100000` to fit within Android's int range while remaining
  /// deterministic (so the same task always maps to the same notification slot,
  /// enabling cancellation by ID).
  ///
  /// Uses exact scheduling when the permission is granted, falling back to
  /// inexact (`inexactAllowWhileIdle`) otherwise.
  static Future<void> scheduleTask({
    required String id,
    required String title,
    required String category,
    required TimeOfDay startTime,
  }) async {
    await init();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canExact = await android?.canScheduleExactNotifications() ?? false;

    // Build a timezone-aware DateTime for today at the task's start time
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      startTime.hour,
      startTime.minute,
    );

    // Skip if the scheduled time is already in the past
    if (scheduled.isBefore(now)) {
      debugPrint('SKIPPED — time already passed');
      return;
    }

    // Derive a stable integer ID from the task's UUID
    final notifId = id.hashCode.abs() % 100000;

    // Format the time string for the notification body (e.g. "9:05 AM")
    final minute = startTime.minute.toString().padLeft(2, '0');
    final period = startTime.hour >= 12 ? 'PM' : 'AM';
    final displayHour = startTime.hour > 12
        ? startTime.hour - 12
        : startTime.hour == 0
        ? 12
        : startTime.hour;
    final timeStr = '$displayHour:$minute $period';

    try {
      await _plugin.zonedSchedule(
        id: notifId,
        title: title,
        body: '[$category] Starts at $timeStr',
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(android: _channelDetails),
        // Use exact alarm if permission was granted, otherwise fall back
        androidScheduleMode: canExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      debugPrint('SUCCESS — notif $notifId scheduled for $scheduled');
    } catch (e) {
      debugPrint('ERROR scheduling notification: $e');
    }
  }

  // ── Immediate Notification ────────────────────────────────────────────────

  /// Shows a notification immediately without scheduling. Useful for testing
  /// or for surfacing instant feedback (e.g. confirming an action).
  static Future<void> showNow({
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: _channelDetails),
    );
  }

  // ── Cancellation ──────────────────────────────────────────────────────────

  /// Cancels the scheduled notification for a single task, identified by the
  /// same hash-derived ID used in [scheduleTask].
  static Future<void> cancelTask(String id) async {
    await init();
    await _plugin.cancel(id: id.hashCode.abs() % 100000);
  }

  /// Cancels every pending notification managed by this app. Called when the
  /// user disables notifications in settings.
  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }
}
