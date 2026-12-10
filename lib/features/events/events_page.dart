import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/event.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../../shared/widgets.dart';
import '../shell/app_drawer.dart';

/// Exams and homework, one tab each.
class EventsPage extends ConsumerStatefulWidget {
  const EventsPage({super.key});

  @override
  ConsumerState<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends ConsumerState<EventsPage> {
  EventType _tab = EventType.exam;

  @override
  Widget build(BuildContext context) {
    final List<Event> events = (ref.watch(eventsProvider).value ?? const [])
        .where((event) => event.type == _tab)
        .toList();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Exams and Homework')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'events-fab',
        onPressed: () => context.push(Routes.newEvent(_tab)),
        icon: const Icon(Icons.add),
        label: Text(_tab == EventType.exam ? 'New exam' : 'New homework'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: (index) =>
            setState(() => _tab = EventType.values[index]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Exams',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Homework',
          ),
        ],
      ),
      body: events.isEmpty
          ? Center(
              child: EmptyState(
                icon: _tab == EventType.exam
                    ? Icons.school_outlined
                    : Icons.menu_book_outlined,
                message: _tab == EventType.exam ? 'No exams.' : 'No homework.',
              ),
            )
          : ListView.builder(
              // Leave room for the FAB below the last event.
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: events.length,
              itemBuilder: (context, index) => _EventTile(event: events[index]),
            ),
    );
  }
}

class _EventTile extends ConsumerWidget {
  const _EventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime now = DateTime.now();
    final bool overdue = !event.completed && daysFromToday(event.date, now) < 0;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String when =
        '${formatDate(event.date)} · ${relativeDay(event.date, now)}';
    final String? subjectName = event.subject.target?.name;

    return ListTile(
      leading: Opacity(
        opacity: event.completed ? 0.4 : 1,
        child: SubjectAvatar(subject: event.subject.target),
      ),
      title: Text(
        event.name,
        style: event.completed
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text.rich(
        TextSpan(
          children: [
            if (subjectName != null) TextSpan(text: '$subjectName\n'),
            TextSpan(
              text: when,
              style: overdue ? TextStyle(color: colors.error) : null,
            ),
            if (event.notes.isNotEmpty) TextSpan(text: '\n${event.notes}'),
          ],
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: subjectName != null || event.notes.isNotEmpty,
      // Completed events are dimmed but stay tappable so they can be edited.
      textColor: event.completed
          ? colors.onSurface.withValues(alpha: 0.5)
          : null,
      trailing: Checkbox(
        value: event.completed,
        onChanged: (value) {
          event.completed = value ?? false;
          ref.read(repositoryProvider).saveEvent(event);
        },
      ),
      onTap: () => context.push(Routes.event(event.id)),
    );
  }
}
