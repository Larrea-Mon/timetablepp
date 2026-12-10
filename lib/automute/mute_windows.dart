import '../data/models/app_settings.dart';
import '../data/models/holiday.dart';
import '../data/models/lesson.dart';

/// A period during which the phone should be muted.
typedef MuteWindow = ({DateTime start, DateTime end});

/// How far ahead mute windows are computed. The app recomputes them every time
/// it starts or the timetable changes, so this only matters if the app isn't
/// opened for this long.
const int kMuteHorizonDays = 60;

/// Computes when the phone should be muted, from [now] until [days] days later:
/// one window per lesson, merged when lessons overlap or follow each other
/// directly, so the phone doesn't unmute between back-to-back lessons.
///
/// Lessons are skipped on weekdays hidden in the timetable, on holidays, and
/// outside the term (when term dates are set). Windows that already ended are
/// dropped; one that is in progress is kept.
List<MuteWindow> computeMuteWindows({
  required Iterable<Lesson> lessons,
  required Iterable<Holiday> holidays,
  required AppSettings settings,
  required DateTime now,
  int days = kMuteHorizonDays,
}) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  final List<MuteWindow> windows = [];

  for (int offset = 0; offset < days; offset++) {
    // Construct from components rather than adding a Duration, so daylight
    // saving changes can't shift the date.
    final DateTime day = DateTime(today.year, today.month, today.day + offset);
    if (!settings.isWeekdayActive(day.weekday)) continue;
    if (!_isInTerm(day, settings)) continue;
    if (holidays.any((holiday) => _isWithin(day, holiday.start, holiday.end))) {
      continue;
    }
    for (final lesson in lessons) {
      if (lesson.weekday != day.weekday) continue;
      if (lesson.endMinute <= lesson.startMinute) continue;
      final MuteWindow window = (
        start: _atMinute(day, lesson.startMinute),
        end: _atMinute(day, lesson.endMinute),
      );
      if (window.end.isAfter(now)) windows.add(window);
    }
  }
  return _merge(windows);
}

bool _isInTerm(DateTime day, AppSettings settings) {
  final DateTime? start = settings.termStart;
  final DateTime? end = settings.termEnd;
  if (start != null && day.isBefore(_dateOnly(start))) return false;
  if (end != null && day.isAfter(_dateOnly(end))) return false;
  return true;
}

/// Whether [day] falls on or between the calendar dates [start] and [end].
bool _isWithin(DateTime day, DateTime start, DateTime end) =>
    !day.isBefore(_dateOnly(start)) && !day.isAfter(_dateOnly(end));

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _atMinute(DateTime day, int minute) =>
    DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

/// Sorts [windows] and joins those that overlap or touch.
List<MuteWindow> _merge(List<MuteWindow> windows) {
  windows.sort((a, b) => a.start.compareTo(b.start));
  final List<MuteWindow> merged = [];
  for (final window in windows) {
    if (merged.isNotEmpty && !window.start.isAfter(merged.last.end)) {
      final MuteWindow last = merged.removeLast();
      merged.add((
        start: last.start,
        end: window.end.isAfter(last.end) ? window.end : last.end,
      ));
    } else {
      merged.add(window);
    }
  }
  return merged;
}
