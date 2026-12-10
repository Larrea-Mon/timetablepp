import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/event.dart';
import '../../data/models/holiday.dart';
import '../../data/models/lesson.dart';
import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../data/timetable_repository.dart';
import '../../notifications/notification_service.dart';
import '../../shared/widgets.dart';

/// Developer tools. Only reachable in debug builds.
class DebugPage extends ConsumerWidget {
  const DebugPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimetableRepository repository = ref.read(repositoryProvider);
    final int subjects = ref.watch(subjectsProvider).value?.length ?? 0;
    final int lessons = ref.watch(lessonsProvider).value?.length ?? 0;
    final int events = ref.watch(eventsProvider).value?.length ?? 0;
    final int holidays = ref.watch(holidaysProvider).value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Debug')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Database contents'),
            subtitle: Text(
              '$subjects subjects, $lessons lessons, '
              '$events events, $holidays holidays',
            ),
          ),
          ListTile(
            title: const Text('Pending notifications'),
            subtitle: const Text('Count, and the next reminder'),
            onTap: () async {
              final pending = await NotificationService.pendingRequests();
              // Reminders are scheduled soonest first with ids 0, 1, 2...
              pending.sort((a, b) => a.id.compareTo(b.id));
              final String next = pending.isEmpty
                  ? ''
                  : '\nNext: ${pending.first.title}';
              if (context.mounted) {
                showMessage(context, '${pending.length} pending.$next');
              }
            },
          ),
          ListTile(
            title: const Text('Send test notification'),
            onTap: NotificationService.showTest,
          ),
          ListTile(
            title: const Text('Load sample data'),
            subtitle: const Text('Subjects, lessons, events and holidays'),
            onTap: () {
              _seedSampleData(repository);
              showMessage(context, 'Sample data added.');
            },
          ),
          ListTile(
            title: const Text('Delete all data'),
            subtitle: const Text('Settings are kept'),
            onTap: () async {
              if (!await confirmDelete(context, 'all data')) return;
              final int removed = repository.deleteAllData();
              if (context.mounted) {
                showMessage(context, '$removed items deleted.');
              }
            },
          ),
        ],
      ),
    );
  }
}

void _seedSampleData(TimetableRepository repository) {
  final int year = DateTime.now().year;

  Subject subject(String name, String abbreviation, SubjectColor color) {
    final s = Subject(
      name: name,
      abbreviation: abbreviation,
      teacher: '$abbreviation teacher',
      place: 'Room 1$abbreviation',
      color: color,
    );
    repository.saveSubject(s);
    return s;
  }

  void lesson(Subject s, int weekday, int startHour, int endHour) {
    repository.saveLesson(
      Lesson(
        weekday: weekday,
        startMinute: startHour * 60,
        endMinute: endHour * 60 - 10,
      )..subject.target = s,
    );
  }

  final maths = subject('Maths', 'MAT', SubjectColor.river);
  final history = subject('History', 'HIS', SubjectColor.chocolate);
  final biology = subject('Biology', 'BIO', SubjectColor.grass);
  final art = subject('Art', 'ART', SubjectColor.pink);

  lesson(maths, DateTime.monday, 9, 11);
  lesson(maths, DateTime.thursday, 9, 11);
  lesson(history, DateTime.monday, 11, 12);
  lesson(history, DateTime.wednesday, 15, 17);
  lesson(biology, DateTime.tuesday, 9, 11);
  lesson(biology, DateTime.friday, 12, 14);
  lesson(art, DateTime.wednesday, 9, 11);
  lesson(art, DateTime.sunday, 10, 12); // Sunday: checks the week view wrap.

  final DateTime today = DateTime.now();
  repository.saveEvent(
    Event(
      name: 'Midterm exam',
      date: today.add(const Duration(days: 10)),
      type: EventType.exam,
    )..subject.target = maths,
  );
  repository.saveEvent(
    Event(name: 'Unit 3 exercises', date: today, type: EventType.homework)
      ..subject.target = maths,
  );
  repository.saveEvent(
    Event(
      name: 'Essay',
      date: today.add(const Duration(days: 1)),
      type: EventType.homework,
    )..subject.target = history,
  );
  repository.saveEvent(
    Event(
      name: 'Lab report',
      date: today.subtract(const Duration(days: 2)),
      type: EventType.homework,
    )..subject.target = biology,
  );

  repository.saveHoliday(
    Holiday(
      name: 'Christmas break',
      start: DateTime(year, 12, 22),
      end: DateTime(year + 1, 1, 7),
    ),
  );
  repository.saveHoliday(
    Holiday(
      name: 'Labour Day',
      start: DateTime(year, 5, 1),
      end: DateTime(year, 5, 1),
    ),
  );
}
