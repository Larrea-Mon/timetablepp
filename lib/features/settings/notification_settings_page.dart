import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/app_settings.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';

/// Reminder preferences. Note: reminders are not sent yet; that feature is
/// planned and will read these settings.
class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    /// A tile that edits a number setting through [showNumberDialog].
    Widget numberTile({
      required bool enabled,
      required String title,
      required String subtitle,
      required String hint,
      required int value,
      required void Function(AppSettings settings, int value) apply,
    }) {
      return ListTile(
        enabled: enabled,
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: () async {
          final int? picked = await showNumberDialog(
            context,
            title: title,
            hint: hint,
            initialValue: value,
          );
          if (picked != null) notifier.edit((s) => apply(s, picked));
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          // --- Lessons ---
          SwitchListTile(
            title: const Text('Lesson reminders'),
            value: s.lessonRemindersEnabled,
            onChanged: (value) =>
                notifier.edit((s) => s.lessonRemindersEnabled = value),
          ),
          numberTile(
            enabled: s.lessonRemindersEnabled,
            title: 'Remind me before class',
            subtitle: '${s.lessonReminderMinutesBefore} minutes before class',
            hint: 'Minutes before class',
            value: s.lessonReminderMinutesBefore,
            apply: (s, v) => s.lessonReminderMinutesBefore = v,
          ),
          const Divider(),
          // --- Homework ---
          SwitchListTile(
            title: const Text('Homework reminders'),
            value: s.homeworkRemindersEnabled,
            onChanged: (value) =>
                notifier.edit((s) => s.homeworkRemindersEnabled = value),
          ),
          numberTile(
            enabled: s.homeworkRemindersEnabled,
            title: 'Remind me after class',
            subtitle:
                '${s.homeworkReminderMinutesAfterClass} minutes after '
                'the last lesson',
            hint: 'Minutes after class',
            value: s.homeworkReminderMinutesAfterClass,
            apply: (s, v) => s.homeworkReminderMinutesAfterClass = v,
          ),
          ListTile(
            enabled: s.homeworkRemindersEnabled,
            title: const Text('Remind me on days off'),
            subtitle: Text(
              'Reminder at ${formatMinutes(s.homeworkReminderFreeDayMinute)}',
            ),
            onTap: () async {
              final TimeOfDay? picked = await showTimePicker(
                context: context,
                initialTime: minutesToTime(s.homeworkReminderFreeDayMinute),
              );
              if (picked != null) {
                notifier.edit(
                  (s) =>
                      s.homeworkReminderFreeDayMinute = timeToMinutes(picked),
                );
              }
            },
          ),
          numberTile(
            enabled: s.homeworkRemindersEnabled,
            title: 'Remind me in advance',
            subtitle: '${s.homeworkReminderDaysBefore} days before it is due',
            hint: 'Days before it is due',
            value: s.homeworkReminderDaysBefore,
            apply: (s, v) => s.homeworkReminderDaysBefore = v,
          ),
          const Divider(),
          // --- Exams ---
          SwitchListTile(
            title: const Text('Exam reminders'),
            value: s.examRemindersEnabled,
            onChanged: (value) =>
                notifier.edit((s) => s.examRemindersEnabled = value),
          ),
          numberTile(
            enabled: s.examRemindersEnabled,
            title: 'Remind me in advance',
            subtitle: '${s.examReminderDaysBefore} days before the exam',
            hint: 'Days before the exam',
            value: s.examReminderDaysBefore,
            apply: (s, v) => s.examReminderDaysBefore = v,
          ),
        ],
      ),
    );
  }
}
