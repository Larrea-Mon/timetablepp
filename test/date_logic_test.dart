import 'package:flutter_test/flutter_test.dart';
import 'package:timetablepp/core/dates.dart';
import 'package:timetablepp/core/weekdays.dart';

void main() {
  group('weekdaysStartingFrom', () {
    test('starting on Monday includes Sunday last', () {
      expect(weekdaysStartingFrom(1), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('starting on Sunday wraps around', () {
      expect(weekdaysStartingFrom(7), [7, 1, 2, 3, 4, 5, 6]);
    });

    test('every start day yields all seven days exactly once', () {
      for (var first = 1; first <= 7; first++) {
        final days = weekdaysStartingFrom(first);
        expect(days.first, first);
        expect(days.toSet(), {1, 2, 3, 4, 5, 6, 7});
      }
    });
  });

  group('daysFromToday', () {
    final now = DateTime(2026, 3, 15, 18, 30);

    test('ignores the time of day', () {
      expect(daysFromToday(DateTime(2026, 3, 15), now), 0);
      expect(daysFromToday(DateTime(2026, 3, 15, 23, 59), now), 0);
    });

    test('yesterday and tomorrow', () {
      expect(daysFromToday(DateTime(2026, 3, 14), now), -1);
      expect(daysFromToday(DateTime(2026, 3, 16), now), 1);
    });

    test('tomorrow across a month boundary', () {
      expect(daysFromToday(DateTime(2026, 2, 1), DateTime(2026, 1, 31, 9)), 1);
    });

    test('across the spring daylight-saving change', () {
      // 29 March 2026 is when Europe moves clocks forward.
      expect(daysFromToday(DateTime(2026, 3, 30), DateTime(2026, 3, 28)), 2);
    });
  });

  group('initialPickerDate', () {
    test('keeps a date inside the pickable range', () {
      final date = DateTime(2024, 5, 1);
      expect(initialPickerDate(date), date);
    });

    test('falls back to today for null or out-of-range dates', () {
      final today = DateTime.now();
      for (final date in [null, DateTime(1970), DateTime(2200)]) {
        final result = initialPickerDate(date);
        expect(result.year, today.year);
        expect(result.month, today.month);
        expect(result.day, today.day);
      }
    });
  });

  group('relativeDay', () {
    final now = DateTime(2026, 3, 10, 18);
    test('names nearby days', () {
      expect(relativeDay(DateTime(2026, 3, 10), now), 'Today');
      expect(relativeDay(DateTime(2026, 3, 11), now), 'Tomorrow');
      expect(relativeDay(DateTime(2026, 3, 9), now), 'Yesterday');
    });
    test('counts days further away', () {
      expect(relativeDay(DateTime(2026, 3, 15), now), 'In 5 days');
      expect(relativeDay(DateTime(2026, 3, 7), now), '3 days ago');
    });
  });
}
