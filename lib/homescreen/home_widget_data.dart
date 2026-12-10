import '../core/dates.dart';
import '../core/schedule.dart';
import '../core/weekdays.dart';
import '../data/models/app_settings.dart';
import '../data/models/event.dart';
import '../data/models/holiday.dart';
import '../data/models/lesson.dart';

/// How many days of lessons the home-screen widgets get. The app refreshes the
/// data on every launch and timetable change, so this only matters when it
/// isn't opened for a long time.
const int kWidgetHorizonDays = 60;

/// At most this many upcoming exams and homework are sent to the tasks widget.
const int kWidgetMaxTasks = 50;

/// Everything the Android home-screen widgets show, as JSON-ready maps. The
/// widgets read it in `HomeWidgets.kt`; keep both sides in step.
///
/// ```
/// {
///   "days": [{
///     "date": "2026-12-10", "weekday": "Thursday",
///     "next": "2026-12-11",            // the next school day, or null
///     "note": "Christmas holidays",    // holiday name, or null
///     "lessons": [{"subject": "Maths", "start": "09:00", "end": "11:00",
///                  "place": "Room 1", "color": 4287679225}]
///   }],
///   "tasks": [{"id": 3, "name": "Essay", "type": "homework",
///              "subject": "History", "date": "2026-12-11", "color": ...}]
/// }
/// ```
///
/// `days` has one entry per day for [kWidgetHorizonDays] days from [now],
/// school day or not, so the widget can always find today. `tasks` holds
/// unfinished exams and homework due from today on, soonest first.
Map<String, Object?> computeWidgetData({
  required Iterable<Lesson> lessons,
  required Iterable<Event> events,
  required Iterable<Holiday> holidays,
  required AppSettings settings,
  required DateTime now,
}) {
  final DateTime today = dateOnly(now);
  final List<DateTime> days = [
    for (int i = 0; i < kWidgetHorizonDays; i++)
      DateTime(today.year, today.month, today.day + i),
  ];
  final List<bool> school = [
    for (final day in days)
      isSchoolDay(day, holidays: holidays, settings: settings),
  ];

  final List<Map<String, Object?>> dayEntries = [];
  for (int i = 0; i < days.length; i++) {
    final DateTime day = days[i];
    final int nextIndex = school.indexWhere((isSchool) => isSchool, i + 1);
    final List<Lesson> todays = school[i]
        ? (lessons
              .where(
                (lesson) =>
                    lesson.weekday == day.weekday &&
                    lesson.endMinute > lesson.startMinute,
              )
              .toList()
            ..sort((a, b) => a.startMinute.compareTo(b.startMinute)))
        : const [];
    dayEntries.add({
      'date': _isoDate(day),
      'weekday': weekdayName(day.weekday),
      'next': nextIndex == -1 ? null : _isoDate(days[nextIndex]),
      'note': _holidayOn(day, holidays)?.name,
      'lessons': [
        for (final lesson in todays)
          {
            'subject': lesson.subject.target?.name ?? '',
            'start': formatMinutes(lesson.startMinute),
            'end': formatMinutes(lesson.endMinute),
            'place': lesson.subject.target?.place ?? '',
            'color': lesson.subject.target?.color.color.toARGB32(),
          },
      ],
    });
  }

  final List<Event> upcoming =
      events
          .where((event) => !event.completed && !event.date.isBefore(today))
          .toList()
        ..sort((a, b) {
          final int byDate = dateOnly(a.date).compareTo(dateOnly(b.date));
          if (byDate != 0) return byDate;
          // Exams first on the same day: they matter more.
          final int byType = a.type.index.compareTo(b.type.index);
          return byType != 0 ? byType : a.name.compareTo(b.name);
        });

  return {
    'days': dayEntries,
    'tasks': [
      for (final event in upcoming.take(kWidgetMaxTasks))
        {
          'id': event.id,
          'name': event.name,
          'type': event.type.name,
          'subject': event.subject.target?.name ?? '',
          'date': _isoDate(event.date),
          'color': event.subject.target?.color.color.toARGB32(),
        },
    ],
  };
}

Holiday? _holidayOn(DateTime day, Iterable<Holiday> holidays) {
  for (final holiday in holidays) {
    if (!day.isBefore(dateOnly(holiday.start)) &&
        !day.isAfter(dateOnly(holiday.end))) {
      return holiday;
    }
  }
  return null;
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
