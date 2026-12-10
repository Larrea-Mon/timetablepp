import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

/// Schedules the app's reminders with flutter_local_notifications.
///
/// [schedule] replaces every pending reminder with a new list; the app calls
/// it whenever the timetable or reminder settings change, and on launch.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Called with a reminder's route when the user taps its notification.
  static void Function(String route)? onTap;

  /// Route of the notification that launched the app, if any. Read once by
  /// the app after its first frame.
  static String? launchRoute;

  /// Serialises [schedule] calls so two updates can't interleave.
  static Future<void> _lastSchedule = Future<void>.value();

  static Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      // Unknown zone name: keep the default (UTC) rather than failing to start.
      debugPrint('Could not set the local timezone: $error');
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final String? route = response.payload;
        if (route != null) onTap?.call(route);
      },
    );

    final NotificationAppLaunchDetails? launch = await _plugin
        .getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      launchRoute = launch?.notificationResponse?.payload;
    }
  }

  /// Replaces all pending reminders with [reminders]. Notifications already
  /// shown stay in the notification shade.
  static Future<void> schedule(List<Reminder> reminders) {
    return _lastSchedule = _lastSchedule
        .then((_) => _schedule(reminders))
        .catchError((Object error) {
          debugPrint('Scheduling reminders failed: $error');
        });
  }

  static Future<void> _schedule(List<Reminder> reminders) async {
    await _plugin.cancelAllPendingNotifications();
    if (reminders.isEmpty) return;
    // Without exact-alarm access Android may deliver reminders a few minutes
    // late, which is better than not at all.
    final AndroidScheduleMode mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final (index, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: index,
        scheduledDate: tz.TZDateTime.from(reminder.time, tz.local),
        title: reminder.title,
        body: reminder.body,
        payload: reminder.route,
        notificationDetails: NotificationDetails(
          android: _channels[reminder.kind],
        ),
        androidScheduleMode: mode,
      );
    }
  }

  static const Map<ReminderKind, AndroidNotificationDetails> _channels = {
    ReminderKind.lesson: AndroidNotificationDetails(
      'lesson_reminders',
      'Lesson reminders',
      channelDescription: 'A few minutes before each lesson',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
    ReminderKind.exam: AndroidNotificationDetails(
      'exam_reminders',
      'Exam reminders',
      channelDescription: 'Days before each exam',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
    ReminderKind.homework: AndroidNotificationDetails(
      'homework_reminders',
      'Homework reminders',
      channelDescription: 'Days before homework is due',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
  };

  // --- Permissions ---

  /// Whether the app may post notifications (always true before Android 13).
  static Future<bool> areEnabled() async =>
      await _android?.areNotificationsEnabled() ?? false;

  /// Shows the system prompt for posting notifications. Android shows it at
  /// most twice; after that this returns false without asking.
  static Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  /// Opens Android's notification settings for this app.
  static Future<void> openSettings() =>
      const MethodChannel('timetablepp/system')
          .invokeMethod<void>('openNotificationSettings');

  /// Whether reminders can be delivered at the exact minute.
  static Future<bool> canScheduleExact() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  /// Opens the system screen where the user allows exact alarms.
  static Future<void> requestExactPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  /// Shows a notification straight away, for the debug page.
  static Future<void> showTest() => _plugin.show(
    id: 9999,
    title: 'Test notification',
    body: 'Reminders are working.',
    notificationDetails: NotificationDetails(
      android: _channels[ReminderKind.lesson],
    ),
  );

  static Future<List<PendingNotificationRequest>> pendingRequests() =>
      _plugin.pendingNotificationRequests();
}
