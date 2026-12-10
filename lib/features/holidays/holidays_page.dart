import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/holiday.dart';
import '../../data/providers.dart';
import '../../router.dart';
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
      appBar: AppBar(
        title: const Text('Holidays'),
        actions: [
          IconButton(
            tooltip: 'New holiday',
            icon: const Icon(Icons.add_box),
            onPressed: () => context.push(Routes.newHoliday),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            title: const Text('Term start'),
            subtitle: Text(formatDate(settings.termStart)),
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
          const Divider(thickness: 2),
          Expanded(
            child: holidays.isEmpty
                ? const Center(child: Text('No holidays.'))
                : ListView.builder(
                    itemCount: holidays.length,
                    itemBuilder: (context, index) {
                      final Holiday holiday = holidays[index];
                      return ListTile(
                        title: Text(holiday.name),
                        subtitle: Text(
                          '${formatDate(holiday.start)} - ${formatDate(holiday.end)}',
                        ),
                        onTap: () => context.push(Routes.holiday(holiday.id)),
                      );
                    },
                  ),
          ),
          const Divider(thickness: 2),
          ListTile(
            title: const Text('Term end'),
            subtitle: Text(formatDate(settings.termEnd)),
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
    );
  }
}
