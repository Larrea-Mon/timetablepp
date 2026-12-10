import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/holiday.dart';
import '../../data/providers.dart';
import '../../router.dart';
import '../../shared/widgets.dart';
import '../shell/app_drawer.dart';

/// The term period and the holidays within it.
class HolidaysPage extends ConsumerWidget {
  const HolidaysPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final List<Holiday> holidays =
        ref.watch(holidaysProvider).value ?? const [];
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Holidays')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'holidays-fab',
        onPressed: () => context.push(Routes.newHoliday),
        icon: const Icon(Icons.add),
        label: const Text('New holiday'),
      ),
      body: ListView(
        // Leave room for the FAB below the last holiday.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const SectionHeader('Term'),
          Card.outlined(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Starts'),
                  trailing: Text(
                    formatDate(settings.termStart),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  onTap: () async {
                    final picked = await pickDate(
                      context,
                      initial: settings.termStart,
                    );
                    if (picked != null) {
                      settingsNotifier.edit((s) => s.termStart = picked);
                    }
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.sports_score),
                  title: const Text('Ends'),
                  trailing: Text(
                    formatDate(settings.termEnd),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  onTap: () async {
                    final picked = await pickDate(
                      context,
                      initial: settings.termEnd ?? settings.termStart,
                    );
                    if (picked != null) {
                      settingsNotifier.edit((s) => s.termEnd = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader('Holidays'),
          if (holidays.isEmpty)
            const EmptyState(
              icon: Icons.beach_access_outlined,
              message: 'No holidays yet.',
            )
          else
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final holiday in holidays)
                    ListTile(
                      leading: const Icon(Icons.beach_access_outlined),
                      title: Text(holiday.name),
                      subtitle: Text(_describe(holiday)),
                      onTap: () => context.push(Routes.holiday(holiday.id)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// "22/12/2026 – 7/1/2027 · 17 days", or a single date for one-day holidays.
  String _describe(Holiday holiday) {
    final int days = daysFromToday(holiday.end, holiday.start) + 1;
    if (days <= 1) return formatDate(holiday.start);
    return '${formatDate(holiday.start)} – ${formatDate(holiday.end)}'
        ' · $days days';
  }
}
