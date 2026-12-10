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

  // --- Notifications (settings only; sending is not implemented yet) ---
  bool lessonRemindersEnabled = true;
  int lessonReminderMinutesBefore = 10;

  bool homeworkRemindersEnabled = true;
  int homeworkReminderMinutesAfterClass = 15;

  /// Time of the reminder on days without lessons, as minutes since midnight.
  int homeworkReminderFreeDayMinute = 10 * 60;
  int homeworkReminderDaysBefore = 5;

  bool examRemindersEnabled = true;
  int examReminderDaysBefore = 7;

  bool isWeekdayActive(int weekday) =>
      activeWeekdaysMask & (1 << (weekday - 1)) != 0;

  void setWeekdayActive(int weekday, bool active) {
    final int bit = 1 << (weekday - 1);
    activeWeekdaysMask = active
        ? activeWeekdaysMask | bit
        : activeWeekdaysMask & ~bit;
  }
}
