import 'package:material_ui/material_ui.dart';

/// Date range shared by every date picker in the app.
///
/// `showDatePicker` asserts that its initial date (today by default) lies
/// between `firstDate` and `lastDate`, so these must never be hard-coded to a
/// year that will eventually be in the past.
final DateTime kFirstPickableDate = DateTime(2000);
final DateTime kLastPickableDate = DateTime(2100, 12, 31);

/// Returns [date] if it is within the pickable range, otherwise today.
DateTime initialPickerDate(DateTime? date) {
  if (date == null ||
      date.isBefore(kFirstPickableDate) ||
      date.isAfter(kLastPickableDate)) {
    return DateTime.now();
  }
  return date;
}

/// Shows a date picker over the app's full date range.
Future<DateTime?> pickDate(BuildContext context, {DateTime? initial}) {
  return showDatePicker(
    context: context,
    initialDate: initialPickerDate(initial),
    firstDate: kFirstPickableDate,
    lastDate: kLastPickableDate,
  );
}

/// Whole calendar days from [now]'s date to [date]'s date: 0 = today,
/// 1 = tomorrow, -1 = yesterday. The time of day is ignored.
int daysFromToday(DateTime date, DateTime now) {
  // Use UTC midnights so daylight saving changes can't shift the result.
  final DateTime day = DateTime.utc(date.year, date.month, date.day);
  final DateTime today = DateTime.utc(now.year, now.month, now.day);
  return day.difference(today).inDays;
}

/// Formats a date as day/month/year, e.g. `5/3/2026`.
String formatDate(DateTime? date) =>
    date == null ? '-' : '${date.day}/${date.month}/${date.year}';

/// Converts minutes since midnight to a [TimeOfDay].
TimeOfDay minutesToTime(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

/// Converts a [TimeOfDay] to minutes since midnight.
int timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

/// Formats minutes since midnight as 24-hour `HH:mm`.
String formatMinutes(int minutes) {
  final String hours = (minutes ~/ 60).toString().padLeft(2, '0');
  final String mins = (minutes % 60).toString().padLeft(2, '0');
  return '$hours:$mins';
}

/// Describes how far [date] is from [now] in words, e.g. "Today",
/// "Tomorrow", "In 3 days" or "2 days ago".
String relativeDay(DateTime date, DateTime now) {
  final int days = daysFromToday(date, now);
  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    -1 => 'Yesterday',
    > 1 => 'In $days days',
    _ => '${-days} days ago',
  };
}
