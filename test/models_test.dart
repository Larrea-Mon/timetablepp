import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:timetablepp/data/models/app_settings.dart';
import 'package:timetablepp/data/models/event.dart';
import 'package:timetablepp/data/models/subject.dart';
import 'package:timetablepp/features/dashboard/upcoming_summary.dart';

void main() {
  group('AppSettings weekdays', () {
    test('defaults to Monday–Friday', () {
      final settings = AppSettings();
      expect(
        [for (var d = 1; d <= 7; d++) settings.isWeekdayActive(d)],
        [true, true, true, true, true, false, false],
      );
    });

    test('toggling one day leaves the others unchanged', () {
      final settings = AppSettings()
        ..setWeekdayActive(DateTime.sunday, true)
        ..setWeekdayActive(DateTime.wednesday, false);
      expect(settings.isWeekdayActive(DateTime.sunday), isTrue);
      expect(settings.isWeekdayActive(DateTime.wednesday), isFalse);
      expect(settings.isWeekdayActive(DateTime.tuesday), isTrue);
      expect(settings.isWeekdayActive(DateTime.saturday), isFalse);
    });
  });

  group('enum database mapping', () {
    test('unknown stored values fall back to a default', () {
      expect((Subject(name: 'x')..dbColor = 'nope').color, SubjectColor.sky);
      expect(
        (Event(name: 'x', date: DateTime(2026))..dbType = 'nope').type,
        EventType.exam,
      );
    });

    test('round-trips through the stored name', () {
      final subject = Subject(name: 'x', color: SubjectColor.forest);
      expect(
        (Subject(name: 'y')..dbColor = subject.dbColor).color,
        SubjectColor.forest,
      );
    });
  });

  group('UpcomingSummary', () {
    final now = DateTime(2026, 3, 15, 18);
    Event homework(DateTime date, {bool completed = false}) => Event(
      name: 'h',
      date: date,
      type: EventType.homework,
      completed: completed,
    );
    Event exam(DateTime date) =>
        Event(name: 'e', date: date, type: EventType.exam);

    test('buckets homework by calendar day and ignores completed', () {
      final summary = UpcomingSummary.from([
        homework(DateTime(2026, 3, 14)), // overdue
        homework(DateTime(2026, 3, 15)), // today (midnight, before `now`)
        homework(DateTime(2026, 3, 16)), // tomorrow
        homework(DateTime(2026, 3, 20)), // later
        homework(DateTime(2026, 3, 10), completed: true), // ignored
      ], now);
      expect(summary.overdueHomework, 1);
      expect(summary.homeworkToday, 1);
      expect(summary.homeworkTomorrow, 1);
      expect(summary.laterHomework, 1);
    });

    test('counts exams from today onwards', () {
      final summary = UpcomingSummary.from([
        exam(DateTime(2026, 3, 14)),
        exam(DateTime(2026, 3, 15)),
        exam(DateTime(2026, 4, 1)),
      ], now);
      expect(summary.upcomingExams, 2);
    });
  });

  group('SubjectColor.onColor', () {
    test('uses black on light colours and white on dark ones', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      expect(SubjectColor.grass.onColor, black);
      expect(SubjectColor.sun.onColor, black);
      expect(SubjectColor.wood.onColor, white);
      expect(SubjectColor.river.onColor, white);
    });
  });
}
