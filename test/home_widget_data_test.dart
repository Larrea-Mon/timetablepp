import 'package:flutter_test/flutter_test.dart';
import 'package:timetablepp/data/models/app_settings.dart';
import 'package:timetablepp/data/models/event.dart';
import 'package:timetablepp/data/models/holiday.dart';
import 'package:timetablepp/data/models/lesson.dart';
import 'package:timetablepp/data/models/subject.dart';
import 'package:timetablepp/homescreen/home_widget_data.dart';

void main() {
  // Monday 9 March 2026, 07:00.
  final now = DateTime(2026, 3, 9, 7);
  final maths = Subject(name: 'Maths', place: 'Room 1');
  final art = Subject(name: 'Art', color: SubjectColor.pink);

  Lesson lesson(Subject subject, int weekday, int startHour) =>
      Lesson(
          weekday: weekday,
          startMinute: startHour * 60,
          endMinute: (startHour + 1) * 60,
        )
        ..subject.target = subject;

  Event event(
    String name,
    EventType type,
    DateTime date, {
    bool completed = false,
  }) =>
      Event(name: name, date: date, type: type, completed: completed)
        ..subject.target = maths;

  Map<String, Object?> compute({
    List<Lesson> lessons = const [],
    List<Event> events = const [],
    List<Holiday> holidays = const [],
  }) => computeWidgetData(
    lessons: lessons,
    events: events,
    holidays: holidays,
    settings: AppSettings(),
    now: now,
  );

  List<Map<String, Object?>> days(Map<String, Object?> data) =>
      (data['days']! as List).cast<Map<String, Object?>>();

  Map<String, Object?> day(Map<String, Object?> data, String date) =>
      days(data).firstWhere((d) => d['date'] == date);

  List<Map<String, Object?>> tasks(Map<String, Object?> data) =>
      (data['tasks']! as List).cast<Map<String, Object?>>();

  group('days', () {
    test('cover the horizon from today, with lessons sorted by time', () {
      final data = compute(
        lessons: [
          lesson(art, DateTime.monday, 11),
          lesson(maths, DateTime.monday, 9),
          lesson(maths, DateTime.tuesday, 9),
        ],
      );
      expect(days(data), hasLength(kWidgetHorizonDays));
      final monday = days(data).first;
      expect(monday['date'], '2026-03-09');
      expect(monday['weekday'], 'Monday');
      expect(monday['next'], '2026-03-10');
      expect(monday['note'], isNull);
      expect(monday['lessons'], [
        {
          'subject': 'Maths',
          'start': '09:00',
          'end': '10:00',
          'place': 'Room 1',
          'color': SubjectColor.sky.color.toARGB32(),
        },
        {
          'subject': 'Art',
          'start': '11:00',
          'end': '12:00',
          'place': '',
          'color': SubjectColor.pink.color.toARGB32(),
        },
      ]);
    });

    test('point to the next school day, skipping the weekend', () {
      final data = compute(lessons: [lesson(maths, DateTime.monday, 9)]);
      expect(day(data, '2026-03-13')['next'], '2026-03-16');
      // Weekend days are listed (so the widget always finds today) but empty.
      expect(day(data, '2026-03-14')['lessons'], isEmpty);
      expect(day(data, '2026-03-14')['next'], '2026-03-16');
    });

    test('have no lessons on holidays, and say which holiday it is', () {
      final data = compute(
        lessons: [lesson(maths, DateTime.monday, 9)],
        holidays: [
          Holiday(
            name: 'Spring break',
            start: DateTime(2026, 3, 16),
            end: DateTime(2026, 3, 20),
          ),
        ],
      );
      final holiday = day(data, '2026-03-16');
      expect(holiday['lessons'], isEmpty);
      expect(holiday['note'], 'Spring break');
      expect(day(data, '2026-03-13')['next'], '2026-03-23');
    });
  });

  group('tasks', () {
    test('list unfinished ones from today on, soonest first', () {
      final data = compute(
        events: [
          event('Later', EventType.homework, DateTime(2026, 3, 20)),
          event('Past', EventType.homework, DateTime(2026, 3, 8)),
          event('Done', EventType.exam, DateTime(2026, 3, 10), completed: true),
          event('Homework', EventType.homework, DateTime(2026, 3, 10)),
          event('Exam', EventType.exam, DateTime(2026, 3, 10)),
          event('Today', EventType.homework, DateTime(2026, 3, 9)),
        ],
      );
      expect(tasks(data).map((t) => t['name']), [
        'Today',
        'Exam', // Exams before homework on the same day.
        'Homework',
        'Later',
      ]);
      expect(tasks(data)[1], {
        'id': 0,
        'name': 'Exam',
        'type': 'exam',
        'subject': 'Maths',
        'date': '2026-03-10',
        'color': SubjectColor.sky.color.toARGB32(),
      });
    });
  });
}
