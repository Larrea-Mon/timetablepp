import 'package:flutter_test/flutter_test.dart';
import 'package:timetablepp/data/models/app_settings.dart';
import 'package:timetablepp/data/models/event.dart';
import 'package:timetablepp/data/models/holiday.dart';
import 'package:timetablepp/data/models/lesson.dart';
import 'package:timetablepp/data/models/subject.dart';
import 'package:timetablepp/notifications/reminders.dart';

void main() {
  // Monday 9 March 2026, 07:00.
  final now = DateTime(2026, 3, 9, 7);
  final maths = Subject(name: 'Maths', place: 'Room 1');

  Lesson mondayLesson() =>
      Lesson(weekday: DateTime.monday, startMinute: 9 * 60, endMinute: 10 * 60)
        ..subject.target = maths;

  Event event(EventType type, DateTime date, {bool completed = false}) =>
      Event(name: 'Test', date: date, type: type, completed: completed)
        ..subject.target = maths;

  List<Reminder> compute({
    List<Lesson> lessons = const [],
    List<Event> events = const [],
    List<Holiday> holidays = const [],
    AppSettings? settings,
  }) => computeReminders(
    lessons: lessons,
    events: events,
    holidays: holidays,
    settings: settings ?? AppSettings(),
    now: now,
  );

  group('lesson reminders', () {
    test('fire N minutes before every lesson in the horizon', () {
      final reminders = compute(lessons: [mondayLesson()]);
      // 28 days from a Monday: 4 Mondays.
      expect(reminders.map((r) => r.time), [
        DateTime(2026, 3, 9, 8, 50),
        DateTime(2026, 3, 16, 8, 50),
        DateTime(2026, 3, 23, 8, 50),
        DateTime(2026, 3, 30, 8, 50),
      ]);
      expect(reminders.first.title, 'Maths in 10 min');
      expect(reminders.first.body, '09:00–10:00 · Room 1');
    });

    test('skip holidays and respect the on/off switch', () {
      final holiday = Holiday(
        name: 'Break',
        start: DateTime(2026, 3, 9),
        end: DateTime(2026, 3, 22),
      );
      expect(
        compute(lessons: [mondayLesson()], holidays: [holiday]),
        hasLength(2),
      );
      expect(
        compute(
          lessons: [mondayLesson()],
          settings: AppSettings()..lessonRemindersEnabled = false,
        ),
        isEmpty,
      );
    });

    test('skip reminders whose time has passed', () {
      final reminders = computeReminders(
        lessons: [mondayLesson()],
        events: const [],
        holidays: const [],
        settings: AppSettings(),
        now: DateTime(2026, 3, 9, 8, 55), // after 08:50, before the lesson
      );
      expect(reminders.first.time, DateTime(2026, 3, 16, 8, 50));
    });
  });

  group('exam and homework reminders', () {
    test('use their own number of days, at the reminder time', () {
      final settings = AppSettings()
        ..examReminderDaysBefore = 7
        ..homeworkReminderDaysBefore = 2
        ..eventReminderMinute = 18 * 60;
      final reminders = compute(
        settings: settings,
        events: [
          event(EventType.exam, DateTime(2026, 3, 20)), // Friday
          event(EventType.homework, DateTime(2026, 3, 20)),
        ],
      );
      expect(reminders.map((r) => (r.kind, r.time)), [
        (ReminderKind.exam, DateTime(2026, 3, 13, 18)),
        (ReminderKind.homework, DateTime(2026, 3, 18, 18)),
      ]);
      expect(reminders.first.title, 'Exam in 7 days: Test');
      expect(reminders.first.body, 'Maths · Fri 20/3/2026');
      expect(reminders.last.title, 'Homework due in 2 days: Test');
    });

    test('say "tomorrow" and "today" for 1 and 0 days', () {
      final settings = AppSettings()
        ..examReminderDaysBefore = 1
        ..homeworkReminderDaysBefore = 0;
      final reminders = compute(
        settings: settings,
        events: [
          event(EventType.exam, DateTime(2026, 3, 20)),
          event(EventType.homework, DateTime(2026, 3, 20)),
        ],
      );
      expect(reminders.map((r) => r.title), [
        'Exam tomorrow: Test',
        'Homework due today: Test',
      ]);
    });

    test('skip completed events, passed reminder times and disabled types', () {
      final reminders = compute(
        settings: AppSettings()..homeworkRemindersEnabled = false,
        events: [
          event(EventType.exam, DateTime(2026, 3, 20), completed: true),
          event(EventType.exam, DateTime(2026, 3, 10)), // 7 days before: past
          event(EventType.homework, DateTime(2026, 3, 20)), // type disabled
        ],
      );
      expect(reminders, isEmpty);
    });
  });

  test('sorts reminders by time', () {
    final reminders = compute(
      lessons: [mondayLesson()],
      events: [event(EventType.homework, DateTime(2026, 3, 12))],
    );
    final times = reminders.map((r) => r.time).toList();
    expect(times, [...times]..sort());
    expect(reminders[1].kind, ReminderKind.homework); // 10 March, 18:00
  });
}
