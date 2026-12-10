import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../../shared/widgets.dart';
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
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard-fab',
        onPressed: () => context.push(Routes.newSubject),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: ListView(
        // Leave room for the FAB below the last subject.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _UpcomingCard(summary: summary),
          const SizedBox(height: 24),
          const SectionHeader('Subjects'),
          if (subjects.isEmpty)
            const EmptyState(
              icon: Icons.class_outlined,
              message: 'No subjects yet.\nAdd one to start your timetable.',
            )
          else
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final subject in subjects)
                    ListTile(
                      leading: SubjectAvatar(subject: subject),
                      title: Text(subject.name),
                      subtitle: _subjectDetails(subject),
                      onTap: () => context.push(Routes.subject(subject.id)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget? _subjectDetails(Subject subject) {
    final String details = [
      subject.place,
      subject.teacher,
    ].where((part) => part.isNotEmpty).join(' · ');
    return details.isEmpty ? null : Text(details);
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.summary});

  final UpcomingSummary summary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card.filled(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Coming up',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: colors.onPrimaryContainer),
              ),
            ),
            if (summary.overdueHomework > 0)
              _SummaryRow(
                icon: Icons.warning_amber_rounded,
                label: 'Overdue homework',
                count: summary.overdueHomework,
                color: colors.error,
              ),
            _SummaryRow(
              icon: Icons.today,
              label: 'Homework due today',
              count: summary.homeworkToday,
            ),
            _SummaryRow(
              icon: Icons.event,
              label: 'Homework due tomorrow',
              count: summary.homeworkTomorrow,
            ),
            _SummaryRow(
              icon: Icons.date_range,
              label: 'Homework due later',
              count: summary.laterHomework,
            ),
            _SummaryRow(
              icon: Icons.school_outlined,
              label: 'Upcoming exams',
              count: summary.upcomingExams,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.count,
    this.color,
  });

  final IconData icon;
  final String label;
  final int count;

  /// Overrides the text colour, e.g. to highlight overdue work.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        color ?? Theme.of(context).colorScheme.onPrimaryContainer;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      iconColor: textColor,
      textColor: textColor,
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: Text(
        '$count',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: textColor),
      ),
    );
  }
}
