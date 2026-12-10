import 'package:objectbox/objectbox.dart';

/// All user preferences. The database holds a single row of this entity.
@Entity()
class AppSettings {
  AppSettings();

  @Id()
  int id = 0;

  // --- General ---
  String themeId = 'system';

  // --- Timetable ---
  /// 1 = Monday ... 7 = Sunday.
  int firstDayOfWeek = DateTime.monday;

  /// Bit `day - 1` is set when that weekday is shown. Default: Monday–Friday.
  int activeWeekdaysMask = 0x1F;

  int weekviewStartHour = 8;
  int weekviewEndHour = 23;

  @Property(type: PropertyType.date)
  DateTime? termStart;

  @Property(type: PropertyType.date)
  DateTime? termEnd;

  // --- Auto-mute ---
  /// Turn on Do Not Disturb (alarms only) during lessons.
  bool autoMuteEnabled = false;

  // --- Reminders ---
  bool lessonRemindersEnabled = true;
  int lessonReminderMinutesBefore = 10;

  bool examRemindersEnabled = true;
  int examReminderDaysBefore = 7;

  bool homeworkRemindersEnabled = true;
  int homeworkReminderDaysBefore = 2;

  /// Time of day exam and homework reminders are sent, as minutes since
  /// midnight.
  int eventReminderMinute = 18 * 60;

  /// Whether the app has already asked for permission to post notifications,
  /// so the system prompt is shown only once.
  bool notificationPermissionAsked = false;

  bool isWeekdayActive(int weekday) =>
      activeWeekdaysMask & (1 << (weekday - 1)) != 0;

  void setWeekdayActive(int weekday, bool active) {
    final int bit = 1 << (weekday - 1);
    activeWeekdaysMask = active
        ? activeWeekdaysMask | bit
        : activeWeekdaysMask & ~bit;
  }
}
