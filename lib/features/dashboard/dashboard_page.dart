import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../shell/app_drawer.dart';
import 'upcoming_summary.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = UpcomingSummary.from(
      ref.watch(eventsProvider).value ?? const [],
      DateTime.now(),
    );
    final List<Subject> subjects =
        ref.watch(subjectsProvider).value ?? const [];

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Dashboard')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(20),
            child: ListTile(
              isThreeLine: true,
              title: const Text('Coming up'),
              subtitle: Text('$summary'),
            ),
          ),
          Expanded(
            child: Card(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Subjects',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    trailing: IconButton(
                      tooltip: 'New subject',
                      icon: const Icon(Icons.add_box),
                      onPressed: () => context.push(Routes.newSubject),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: subjects.isEmpty
                        ? const Center(child: Text('No subjects yet.'))
                        : ListView.builder(
                            itemCount: subjects.length,
                            itemBuilder: (context, index) =>
                                _SubjectRow(subject: subjects[index]),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 12, color: subject.color.color),
          Expanded(
            child: ListTile(
              title: Text(subject.name),
              subtitle: Text(
                [
                  subject.place,
                  subject.teacher,
                ].where((part) => part.isNotEmpty).join(' - '),
              ),
              onTap: () => context.push(Routes.subject(subject.id)),
            ),
          ),
        ],
      ),
    );
  }
}
