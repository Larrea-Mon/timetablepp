import '../data/models/app_settings.dart';
import '../data/models/holiday.dart';
import '../data/models/lesson.dart';

/// One real-world occurrence of a weekly [lesson].
typedef LessonOccurrence = ({Lesson lesson, DateTime start, DateTime end});

/// Every lesson occurrence from the start of [now]'s day until [days] days
/// later, in no particular order.
///
/// Shared by auto-mute and lesson reminders, so both follow the same rules:
/// lessons are skipped on weekdays hidden in the timetable, on holidays, and
/// outside the term (when term dates are set).
Iterable<LessonOccurrence> lessonOccurrences({
  required Iterable<Lesson> lessons,
  required Iterable<Holiday> holidays,
  required AppSettings settings,
  required DateTime now,
  required int days,
}) sync* {
  final DateTime today = DateTime(now.year, now.month, now.day);
  for (int offset = 0; offset < days; offset++) {
    // Construct from components rather than adding a Duration, so daylight
    // saving changes can't shift the date.
    final DateTime day = DateTime(today.year, today.month, today.day + offset);
    if (!isSchoolDay(day, holidays: holidays, settings: settings)) continue;
    for (final lesson in lessons) {
      if (lesson.weekday != day.weekday) continue;
      if (lesson.endMinute <= lesson.startMinute) continue;
      yield (
        lesson: lesson,
        start: atMinute(day, lesson.startMinute),
        end: atMinute(day, lesson.endMinute),
      );
    }
  }
}

/// Whether lessons take place on [day]: an active weekday, inside the term and
/// not on a holiday.
bool isSchoolDay(
  DateTime day, {
  required Iterable<Holiday> holidays,
  required AppSettings settings,
}) {
  if (!settings.isWeekdayActive(day.weekday)) return false;
  final DateTime? termStart = settings.termStart;
  final DateTime? termEnd = settings.termEnd;
  if (termStart != null && day.isBefore(dateOnly(termStart))) return false;
  if (termEnd != null && day.isAfter(dateOnly(termEnd))) return false;
  return !holidays.any(
    (holiday) =>
        !day.isBefore(dateOnly(holiday.start)) &&
        !day.isAfter(dateOnly(holiday.end)),
  );
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// [day]'s date at [minute] minutes past midnight.
DateTime atMinute(DateTime day, int minute) =>
    DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);
