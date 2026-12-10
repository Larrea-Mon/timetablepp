import '../../core/dates.dart';
import '../../data/models/event.dart';

/// Counts of pending (not completed) homework and exams for the dashboard.
class UpcomingSummary {
  const UpcomingSummary({
    required this.overdueHomework,
    required this.homeworkToday,
    required this.homeworkTomorrow,
    required this.laterHomework,
    required this.upcomingExams,
  });

  /// Summarises [events] relative to [now]. Completed events are ignored.
  factory UpcomingSummary.from(Iterable<Event> events, DateTime now) {
    int overdue = 0, today = 0, tomorrow = 0, later = 0, exams = 0;
    for (final event in events.where((event) => !event.completed)) {
      final int days = daysFromToday(event.date, now);
      switch (event.type) {
        case EventType.exam:
          if (days >= 0) exams++;
        case EventType.homework:
          if (days < 0) {
            overdue++;
          } else if (days == 0) {
            today++;
          } else if (days == 1) {
            tomorrow++;
          } else {
            later++;
          }
      }
    }
    return UpcomingSummary(
      overdueHomework: overdue,
      homeworkToday: today,
      homeworkTomorrow: tomorrow,
      laterHomework: later,
      upcomingExams: exams,
    );
  }

  final int overdueHomework;
  final int homeworkToday;
  final int homeworkTomorrow;
  final int laterHomework;
  final int upcomingExams;

  @override
  String toString() =>
      'Overdue homework: $overdueHomework\n'
      'Homework due today: $homeworkToday, tomorrow: $homeworkTomorrow\n'
      'Homework due later: $laterHomework\n'
      'Upcoming exams: $upcomingExams';
}
