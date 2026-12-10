import 'package:flutter_test/flutter_test.dart';
import 'package:timetablepp/automute/mute_windows.dart';
import 'package:timetablepp/data/models/app_settings.dart';
import 'package:timetablepp/data/models/holiday.dart';
import 'package:timetablepp/data/models/lesson.dart';

Lesson lesson(int weekday, String start, String end) {
  int minutes(String hhmm) {
    final [h, m] = hhmm.split(':').map(int.parse).toList();
    return h * 60 + m;
  }

  return Lesson(
    weekday: weekday,
    startMinute: minutes(start),
    endMinute: minutes(end),
  );
}

void main() {
  // Monday 9 March 2026, 07:00.
  final now = DateTime(2026, 3, 9, 7);

  List<MuteWindow> compute(
    List<Lesson> lessons, {
    List<Holiday> holidays = const [],
    AppSettings? settings,
    DateTime? at,
    int days = 7,
  }) => computeMuteWindows(
    lessons: lessons,
    holidays: holidays,
    settings: settings ?? AppSettings(),
    now: at ?? now,
    days: days,
  );

  test('creates one window per lesson at the right times', () {
    final windows = compute([lesson(DateTime.monday, '09:00', '10:30')]);
    expect(windows, [
      (start: DateTime(2026, 3, 9, 9), end: DateTime(2026, 3, 9, 10, 30)),
    ]);
  });

  test('merges back-to-back and overlapping lessons', () {
    final windows = compute([
      lesson(DateTime.monday, '09:00', '10:00'),
      lesson(DateTime.monday, '10:00', '11:00'), // touches the first
      lesson(DateTime.monday, '10:30', '11:30'), // overlaps the second
      lesson(DateTime.monday, '12:00', '13:00'), // separate: a real break
    ]);
    expect(windows, [
      (start: DateTime(2026, 3, 9, 9), end: DateTime(2026, 3, 9, 11, 30)),
      (start: DateTime(2026, 3, 9, 12), end: DateTime(2026, 3, 9, 13)),
    ]);
  });

  test('repeats lessons every week within the horizon', () {
    final windows = compute([
      lesson(DateTime.tuesday, '09:00', '10:00'),
    ], days: 14);
    expect(windows.map((w) => w.start), [
      DateTime(2026, 3, 10, 9),
      DateTime(2026, 3, 17, 9),
    ]);
  });

  test('skips weekdays hidden in the timetable', () {
    final windows = compute([lesson(DateTime.sunday, '09:00', '10:00')]);
    expect(windows, isEmpty);
  });

  test('skips holidays, including their first and last day', () {
    final windows = compute(
      [lesson(DateTime.monday, '09:00', '10:00')],
      holidays: [
        Holiday(
          name: 'Break',
          start: DateTime(2026, 3, 9),
          end: DateTime(2026, 3, 16),
        ),
      ],
      days: 21,
    );
    expect(windows.map((w) => w.start), [DateTime(2026, 3, 23, 9)]);
  });

  test('skips days outside the term', () {
    final settings = AppSettings()
      ..termStart = DateTime(2026, 3, 16)
      ..termEnd = DateTime(2026, 3, 23);
    final windows = compute(
      [lesson(DateTime.monday, '09:00', '10:00')],
      settings: settings,
      days: 28,
    );
    expect(windows.map((w) => w.start), [
      DateTime(2026, 3, 16, 9),
      DateTime(2026, 3, 23, 9),
    ]);
  });

  test('keeps a lesson in progress and drops finished ones', () {
    final windows = compute([
      lesson(DateTime.monday, '08:00', '09:00'),
      lesson(DateTime.monday, '09:30', '11:00'),
    ], at: DateTime(2026, 3, 9, 10));
    expect(windows, [
      (start: DateTime(2026, 3, 9, 9, 30), end: DateTime(2026, 3, 9, 11)),
    ]);
  });
}
