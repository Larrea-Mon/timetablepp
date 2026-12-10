import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'reminders.dart';

/// The reminders that should be scheduled right now, or null while lessons,
/// events and holidays are still loading (scheduling an empty list in that
/// moment would briefly cancel everything).
///
/// Recomputed whenever the timetable or the reminder settings change; the app
/// listens to it and hands the result to `NotificationService.schedule`.
final reminderPlanProvider = Provider<List<Reminder>?>((ref) {
  final lessons = ref.watch(lessonsProvider);
  final events = ref.watch(eventsProvider);
  final holidays = ref.watch(holidaysProvider);
  if (!lessons.hasValue || !events.hasValue || !holidays.hasValue) {
    return null;
  }
  return computeReminders(
    lessons: lessons.requireValue,
    events: events.requireValue,
    holidays: holidays.requireValue,
    settings: ref.watch(settingsProvider),
    now: DateTime.now(),
  );
});
