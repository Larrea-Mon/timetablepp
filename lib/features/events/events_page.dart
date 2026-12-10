import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/event.dart';
import '../../data/providers.dart';
import '../../router.dart';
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
      appBar: AppBar(
        title: const Text('Exams and Homework'),
        actions: [
          IconButton(
            tooltip: _tab == EventType.exam ? 'New exam' : 'New homework',
            icon: const Icon(Icons.add_box),
            onPressed: () => context.push(Routes.newEvent(_tab)),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: (index) =>
            setState(() => _tab = EventType.values[index]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Exams',
          ),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Homework'),
        ],
      ),
      body: events.isEmpty
          ? Center(
              child: Text(
                _tab == EventType.exam ? 'No exams.' : 'No homework.',
              ),
            )
          : ListView.builder(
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
    return ListTile(
      leading: Icon(
        Icons.circle,
        size: 30,
        color: event.subject.target?.color.color,
      ),
      title: Text(
        event.name,
        style: event.completed
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        [
          formatDate(event.date),
          if (event.notes.isNotEmpty) event.notes,
        ].join('\n'),
      ),
      isThreeLine: event.notes.isNotEmpty,
      // Completed events are dimmed but stay tappable so they can be edited.
      textColor: event.completed ? Theme.of(context).disabledColor : null,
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
