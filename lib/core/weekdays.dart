/// Weekday names indexed by `weekday - 1` (1 = Monday ... 7 = Sunday).
const List<String> kWeekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String weekdayName(int weekday) => kWeekdayNames[weekday - 1];

/// All seven weekdays (1 = Monday ... 7 = Sunday) in order, starting at
/// [firstDay]. For example `weekdaysStartingFrom(7)` is `[7, 1, 2, 3, 4, 5, 6]`.
List<int> weekdaysStartingFrom(int firstDay) => [
  for (var i = 0; i < 7; i++) ((firstDay - 1 + i) % 7) + 1,
];
