import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:time_planner/time_planner.dart';

import '../../core/weekdays.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/lesson.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../shell/app_drawer.dart';

class WeekViewPage extends ConsumerWidget {
  const WeekViewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final List<Lesson> lessons = ref.watch(lessonsProvider).value ?? const [];

    final List<int> days = weekdaysStartingFrom(settings.firstDayOfWeek)
        .where(settings.isWeekdayActive)
        .toList();
    final int startHour = settings.weekviewStartHour;
    final int endHour = settings.weekviewEndHour;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Weekly View'),
        actions: [
          IconButton(
            tooltip: 'Timetable settings',
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(Routes.timetableSettings),
          ),
          IconButton(
            tooltip: 'New lesson',
            icon: const Icon(Icons.add_box),
            onPressed: () => context.push(Routes.newLesson),
          ),
        ],
      ),
      body: days.isEmpty
          ? const Center(
              child: Text('No active days. Turn some on in the settings.'),
            )
          : TimePlanner(
              // TimePlanner only reads its hours and columns once, so recreate
              // it whenever they change.
              key: ValueKey((
                startHour,
                endHour,
                settings.firstDayOfWeek,
                settings.activeWeekdaysMask,
              )),
              startHour: startHour,
              endHour: endHour,
              use24HourFormat: true,
              headers: [
                for (final day in days)
                  TimePlannerTitle(title: weekdayName(day)),
              ],
              tasks: [
                for (final lesson in lessons)
                  if (days.contains(lesson.weekday) &&
                      _isVisible(lesson, startHour, endHour))
                    _buildTask(context, lesson, days.indexOf(lesson.weekday)),
              ],
              style: TimePlannerStyle(
                showScrollBar: true,
                cellWidth: 65,
                cellHeight: 65,
              ),
            ),
    );
  }

  /// Whether any part of [lesson] falls inside the displayed hours.
  bool _isVisible(Lesson lesson, int startHour, int endHour) =>
      lesson.endMinute > startHour * 60 &&
      lesson.startMinute < (endHour + 1) * 60;

  TimePlannerTask _buildTask(BuildContext context, Lesson lesson, int column) {
    final subject = lesson.subject.target;
    return TimePlannerTask(
      color: subject?.color.color,
      minutesDuration: lesson.durationMinutes,
      dateTime: TimePlannerDateTime(
        day: column,
        hour: lesson.startMinute ~/ 60,
        minutes: lesson.startMinute % 60,
      ),
      onTap: () => context.push(Routes.lesson(lesson.id)),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
        isThreeLine: true,
        title: Text(
          subject?.abbreviation ?? '',
          maxLines: 1,
          overflow: TextOverflow.clip,
        ),
        subtitle: Text(
          subject?.place ?? '',
          maxLines: 1,
          overflow: TextOverflow.fade,
        ),
      ),
    );
  }
}
