import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/app_settings.dart';
import '../../data/providers.dart';
import '../../notifications/notification_service.dart';
import '../../shared/widgets.dart';

/// Reminder preferences, plus warnings when Android permissions are missing.
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  late final AppLifecycleListener _lifecycle;

  /// Null until the first check finishes.
  bool? _notificationsAllowed;
  bool? _exactAllowed;

  @override
  void initState() {
    super.initState();
    // The user may change permissions in system settings and come back.
    _lifecycle = AppLifecycleListener(onResume: _refreshPermissions);
    _refreshPermissions();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshPermissions() async {
    final bool notifications = await NotificationService.areEnabled();
    final bool exact = await NotificationService.canScheduleExact();
    if (!mounted) return;
    setState(() {
      _notificationsAllowed = notifications;
      _exactAllowed = exact;
    });
  }

  Future<void> _allowNotifications() async {
    // The system prompt only appears twice; after that, open the settings.
    if (!await NotificationService.requestPermission()) {
      await NotificationService.openSettings();
    }
    await _refreshPermissions();
  }

  void _edit(void Function(AppSettings settings) change) =>
      ref.read(settingsProvider.notifier).edit(change);

  Future<void> _pickNumber({
    required String title,
    required String hint,
    required int value,
    required void Function(AppSettings settings, int value) apply,
  }) async {
    final int? picked = await showNumberDialog(
      context,
      title: title,
      hint: hint,
      initialValue: value,
      min: 0,
    );
    if (picked != null) _edit((s) => apply(s, picked));
  }

  @override
  Widget build(BuildContext context) {
    final AppSettings s = ref.watch(settingsProvider);
    final bool anyEnabled =
        s.lessonRemindersEnabled ||
        s.examRemindersEnabled ||
        s.homeworkRemindersEnabled;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (anyEnabled && _notificationsAllowed == false)
            _WarningCard(
              icon: Icons.notifications_off_outlined,
              title: 'Notifications are blocked',
              message: 'You won\'t get any reminders. Tap to allow them.',
              isError: true,
              onTap: _allowNotifications,
            )
          else if (anyEnabled && _exactAllowed == false)
            _WarningCard(
              icon: Icons.schedule,
              title: 'Reminders may be a few minutes late',
              message:
                  'Allow alarms & reminders so they arrive on time. Tap to '
                  'open settings.',
              onTap: NotificationService.requestExactPermission,
            ),

          const SectionHeader('Lessons'),
          SwitchListTile(
            secondary: const Icon(Icons.class_outlined),
            title: const Text('Before each lesson'),
            value: s.lessonRemindersEnabled,
            onChanged: (value) =>
                _edit((s) => s.lessonRemindersEnabled = value),
          ),
          ListTile(
            enabled: s.lessonRemindersEnabled,
            leading: const SizedBox(),
            title: const Text('How early'),
            subtitle: Text(
              _count(s.lessonReminderMinutesBefore, 'minute', 'before'),
            ),
            onTap: () => _pickNumber(
              title: 'Minutes before a lesson',
              hint: 'Minutes',
              value: s.lessonReminderMinutesBefore,
              apply: (s, v) => s.lessonReminderMinutesBefore = v,
            ),
          ),

          const SectionHeader('Exams'),
          SwitchListTile(
            secondary: const Icon(Icons.school_outlined),
            title: const Text('Before each exam'),
            value: s.examRemindersEnabled,
            onChanged: (value) => _edit((s) => s.examRemindersEnabled = value),
          ),
          ListTile(
            enabled: s.examRemindersEnabled,
            leading: const SizedBox(),
            title: const Text('How early'),
            subtitle: Text(_count(s.examReminderDaysBefore, 'day', 'before')),
            onTap: () => _pickNumber(
              title: 'Days before an exam',
              hint: 'Days (0 = on the day)',
              value: s.examReminderDaysBefore,
              apply: (s, v) => s.examReminderDaysBefore = v,
            ),
          ),

          const SectionHeader('Homework'),
          SwitchListTile(
            secondary: const Icon(Icons.menu_book_outlined),
            title: const Text('Before homework is due'),
            value: s.homeworkRemindersEnabled,
            onChanged: (value) =>
                _edit((s) => s.homeworkRemindersEnabled = value),
          ),
          ListTile(
            enabled: s.homeworkRemindersEnabled,
            leading: const SizedBox(),
            title: const Text('How early'),
            subtitle: Text(
              _count(s.homeworkReminderDaysBefore, 'day', 'before it is due'),
            ),
            onTap: () => _pickNumber(
              title: 'Days before homework is due',
              hint: 'Days (0 = on the day)',
              value: s.homeworkReminderDaysBefore,
              apply: (s, v) => s.homeworkReminderDaysBefore = v,
            ),
          ),

          const Divider(indent: 16, endIndent: 16),
          ListTile(
            enabled: s.examRemindersEnabled || s.homeworkRemindersEnabled,
            leading: const Icon(Icons.access_time),
            title: const Text('Exam and homework reminder time'),
            subtitle: Text(formatMinutes(s.eventReminderMinute)),
            onTap: () async {
              final TimeOfDay? picked = await showTimePicker(
                context: context,
                initialTime: minutesToTime(s.eventReminderMinute),
              );
              if (picked != null) {
                _edit((s) => s.eventReminderMinute = timeToMinutes(picked));
              }
            },
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            subtitle: Text(
              'No lesson reminders are sent on holidays, outside the term, or '
              'on days hidden in the weekly view. Completed homework and exams '
              'get no reminder.',
            ),
          ),
        ],
      ),
    );
  }

  /// "0 minutes before", "1 day before", "3 days before it is due"...
  static String _count(int value, String unit, String suffix) {
    if (value == 0 && unit == 'day') return 'On the day';
    if (value == 0) return 'When it starts';
    return '$value ${value == 1 ? unit : '${unit}s'} $suffix';
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color background = isError
        ? colors.errorContainer
        : colors.tertiaryContainer;
    final Color foreground = isError
        ? colors.onErrorContainer
        : colors.onTertiaryContainer;
    return Card.filled(
      color: background,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListTile(
        textColor: foreground,
        iconColor: foreground,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(message),
        onTap: onTap,
      ),
    );
  }
}
