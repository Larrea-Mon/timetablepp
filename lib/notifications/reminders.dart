import '../core/dates.dart';
import '../core/schedule.dart';
import '../core/weekdays.dart';
import '../data/models/app_settings.dart';
import '../data/models/event.dart';
import '../data/models/holiday.dart';
import '../data/models/lesson.dart';
import '../routes.dart';

/// Which notification channel a reminder belongs to. Users can silence each
/// channel separately in Android's settings.
enum ReminderKind { lesson, exam, homework }

/// A notification to show at [time].
typedef Reminder = ({
  ReminderKind kind,
  DateTime time,
  String title,
  String body,

  /// Route opened when the notification is tapped.
  String route,
});

/// How far ahead lesson reminders are scheduled. The app reschedules them on
/// every launch and timetable change.
const int kLessonReminderHorizonDays = 28;

/// Android allows an app 500 pending alarms; stay well below that, leaving
/// room for auto-mute and the system.
const int kMaxReminders = 400;

/// Every reminder that should be scheduled after [now], soonest first, at most
/// [kMaxReminders].
///
/// - Lessons: [AppSettings.lessonReminderMinutesBefore] minutes before each
///   lesson, following the rules of [lessonOccurrences].
/// - Exams and homework: [AppSettings.examReminderDaysBefore] or
///   [AppSettings.homeworkReminderDaysBefore] days before the date, at
///   [AppSettings.eventReminderMinute]. Completed ones are skipped, and so are
///   ones whose reminder time has already passed (no reminder pops up the
///   moment you save something due soon).
List<Reminder> computeReminders({
  required Iterable<Lesson> lessons,
  required Iterable<Event> events,
  required Iterable<Holiday> holidays,
  required AppSettings settings,
  required DateTime now,
}) {
  final List<Reminder> reminders = [];

  if (settings.lessonRemindersEnabled) {
    final int before = settings.lessonReminderMinutesBefore;
    for (final occurrence in lessonOccurrences(
      lessons: lessons,
      holidays: holidays,
      settings: settings,
      now: now,
      days: kLessonReminderHorizonDays,
    )) {
      final DateTime time = occurrence.start.subtract(
        Duration(minutes: before),
      );
      if (!time.isAfter(now)) continue;
      reminders.add(_lessonReminder(occurrence, time, before));
    }
  }

  for (final event in events) {
    if (event.completed) continue;
    final (bool enabled, int daysBefore) = switch (event.type) {
      EventType.exam => (
        settings.examRemindersEnabled,
        settings.examReminderDaysBefore,
      ),
      EventType.homework => (
        settings.homeworkRemindersEnabled,
        settings.homeworkReminderDaysBefore,
      ),
    };
    if (!enabled) continue;
    final DateTime day = dateOnly(event.date);
    final DateTime time = atMinute(
      DateTime(day.year, day.month, day.day - daysBefore),
      settings.eventReminderMinute,
    );
    if (!time.isAfter(now)) continue;
    reminders.add(_eventReminder(event, time, daysBefore));
  }

  reminders.sort((a, b) => a.time.compareTo(b.time));
  return reminders.length > kMaxReminders
      ? reminders.sublist(0, kMaxReminders)
      : reminders;
}

Reminder _lessonReminder(
  LessonOccurrence occurrence,
  DateTime time,
  int minutesBefore,
) {
  final subject = occurrence.lesson.subject.target;
  final String name = subject?.name ?? 'Lesson';
  final String hours =
      '${formatMinutes(occurrence.lesson.startMinute)}–'
      '${formatMinutes(occurrence.lesson.endMinute)}';
  final String place = subject?.place ?? '';
  return (
    kind: ReminderKind.lesson,
    time: time,
    title: minutesBefore == 0
        ? '$name starts now'
        : '$name in $minutesBefore min',
    body: place.isEmpty ? hours : '$hours · $place',
    route: Routes.week,
  );
}

Reminder _eventReminder(Event event, DateTime time, int daysBefore) {
  final String when = switch (daysBefore) {
    0 => 'today',
    1 => 'tomorrow',
    _ => 'in $daysBefore days',
  };
  final String date =
      '${weekdayName(event.date.weekday).substring(0, 3)} '
      '${formatDate(event.date)}';
  final String? subject = event.subject.target?.name;
  return (
    kind: event.type == EventType.exam
        ? ReminderKind.exam
        : ReminderKind.homework,
    time: time,
    title: event.type == EventType.exam
        ? 'Exam $when: ${event.name}'
        : 'Homework due $when: ${event.name}',
    body: subject == null ? date : '$subject · $date',
    route: Routes.event(event.id),
  );
}
