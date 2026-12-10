import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:time_planner/time_planner.dart';

import '../../core/weekdays.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/lesson.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../../shared/widgets.dart';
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
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(Routes.timetableSettings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'week-fab',
        tooltip: 'New lesson',
        onPressed: () => context.push(Routes.newLesson),
        child: const Icon(Icons.add),
      ),
      body: days.isEmpty
          ? const Center(
              child: EmptyState(
                icon: Icons.event_busy,
                message: 'No active days.\nTurn some on in the settings.',
              ),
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
                  TimePlannerTitle(
                    title: weekdayName(day).substring(0, 3),
                    titleStyle: Theme.of(context).textTheme.titleSmall,
                  ),
              ],
              tasks: [
                for (final lesson in lessons)
                  if (days.contains(lesson.weekday) &&
                      _isVisible(lesson, startHour, endHour))
                    _buildTask(context, lesson, days.indexOf(lesson.weekday)),
              ],
              style: TimePlannerStyle(
                // time_planner reads colours from the old Material theme, so
                // pass the app theme's colours in explicitly.
                dividerColor: Theme.of(context).colorScheme.outlineVariant,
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
      child: Padding(
        padding: const EdgeInsets.all(6),
        // A single clipped Text, so short lessons cut the text off at the cell
        // edge instead of overflowing. time_planner is built on the old
        // Material library and doesn't see the app theme, so the colour is set
        // explicitly.
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: subject?.abbreviation ?? '',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subject != null && subject.place.isNotEmpty)
                TextSpan(text: '\n${subject.place}'),
            ],
          ),
          style: TextStyle(color: subject?.color.onColor, fontSize: 12),
          overflow: TextOverflow.clip,
        ),
      ),
    );
  }
}
