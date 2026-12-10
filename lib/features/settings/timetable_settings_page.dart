import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/weekdays.dart';
import '../../data/models/app_settings.dart';
import '../../data/providers.dart';

/// Appearance of the week view: first day, visible days and hours.
class TimetableSettingsPage extends ConsumerStatefulWidget {
  const TimetableSettingsPage({super.key});

  @override
  ConsumerState<TimetableSettingsPage> createState() =>
      _TimetableSettingsPageState();
}

class _TimetableSettingsPageState extends ConsumerState<TimetableSettingsPage> {
  /// Range being dragged; saved only when the drag ends.
  RangeValues? _draggingHours;

  @override
  Widget build(BuildContext context) {
    final AppSettings s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final RangeValues hours =
        _draggingHours ??
        RangeValues(
          s.weekviewStartHour.toDouble(),
          s.weekviewEndHour.toDouble(),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly timetable'),
        actions: [
          IconButton(
            tooltip: 'Help',
            icon: const Icon(Icons.info),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => const AlertDialog(
                content: Text(
                  'These options change how the weekly view looks.',
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          const ListTile(title: Text('First day of the week')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Slider(
              value: s.firstDayOfWeek.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              label: weekdayName(s.firstDayOfWeek),
              onChanged: (value) =>
                  notifier.edit((s) => s.firstDayOfWeek = value.toInt()),
            ),
          ),
          Center(child: Text(weekdayName(s.firstDayOfWeek))),
          const ListTile(title: Text('Active days')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in weekdaysStartingFrom(s.firstDayOfWeek))
                  FilterChip(
                    label: Text(weekdayName(day)),
                    selected: s.isWeekdayActive(day),
                    onSelected: (active) =>
                        notifier.edit((s) => s.setWeekdayActive(day, active)),
                  ),
              ],
            ),
          ),
          const ListTile(title: Text('Hours shown in the timetable')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: RangeSlider(
              min: 0,
              max: 23,
              divisions: 23,
              values: hours,
              labels: RangeLabels(
                '${hours.start.round()}:00',
                '${hours.end.round()}:00',
              ),
              onChanged: (values) => setState(() => _draggingHours = values),
              onChangeEnd: (values) {
                notifier.edit((s) {
                  s.weekviewStartHour = values.start.round();
                  s.weekviewEndHour = values.end.round();
                });
                setState(() => _draggingHours = null);
              },
            ),
          ),
        ],
      ),
    );
  }
}
