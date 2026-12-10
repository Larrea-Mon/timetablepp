import '../core/schedule.dart';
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
/// Lessons are skipped by the rules of [lessonOccurrences]. Windows that
/// already ended are dropped; one that is in progress is kept.
List<MuteWindow> computeMuteWindows({
  required Iterable<Lesson> lessons,
  required Iterable<Holiday> holidays,
  required AppSettings settings,
  required DateTime now,
  int days = kMuteHorizonDays,
}) {
  final List<MuteWindow> windows = [
    for (final occurrence in lessonOccurrences(
      lessons: lessons,
      holidays: holidays,
      settings: settings,
      now: now,
      days: days,
    ))
      if (occurrence.end.isAfter(now))
        (start: occurrence.start, end: occurrence.end),
  ];
  return _merge(windows);
}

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
