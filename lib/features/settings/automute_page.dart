import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../automute/auto_mute_service.dart';
import '../../data/providers.dart';

/// Turns auto-mute on or off, and walks the user through granting the
/// Do Not Disturb access it needs.
class AutoMutePage extends ConsumerStatefulWidget {
  const AutoMutePage({super.key});

  @override
  ConsumerState<AutoMutePage> createState() => _AutoMutePageState();
}

class _AutoMutePageState extends ConsumerState<AutoMutePage> {
  late final AppLifecycleListener _lifecycle;

  /// Null until the first check finishes.
  bool? _hasAccess;

  /// Set while the user is in system settings after trying to turn auto-mute
  /// on, so it can be turned on when they come back with access granted.
  bool _enableWhenGranted = false;

  AutoMuteService get _service => ref.read(autoMuteServiceProvider);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshAccess);
    _refreshAccess();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshAccess() async {
    final bool granted = await _service.hasAccess();
    if (!mounted) return;
    setState(() => _hasAccess = granted);
    if (granted && _enableWhenGranted) {
      _enableWhenGranted = false;
      _setEnabled(true);
    }
  }

  void _setEnabled(bool enabled) {
    ref
        .read(settingsProvider.notifier)
        .edit((settings) => settings.autoMuteEnabled = enabled);
  }

  Future<void> _onSwitchChanged(bool enable) async {
    if (!enable) {
      _setEnabled(false);
      return;
    }
    if (await _service.hasAccess()) {
      _setEnabled(true);
      return;
    }
    if (!mounted) return;
    final bool? openSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.do_not_disturb_on_outlined),
        title: const Text('Allow Do Not Disturb access'),
        content: const Text(
          'To mute your phone during lessons, Timetable++ needs permission to '
          'change Do Not Disturb.\n\nOn the next screen, find Timetable++ and '
          'allow access, then come back.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (openSettings ?? false) {
      _enableWhenGranted = true;
      await _service.requestAccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = ref.watch(
      settingsProvider.select((s) => s.autoMuteEnabled),
    );
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool? hasAccess = _hasAccess;

    return Scaffold(
      appBar: AppBar(title: const Text('Auto-mute')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_paused_outlined),
            title: const Text('Mute during lessons'),
            subtitle: const Text(
              'Turns on Do Not Disturb (alarms only) while a lesson is in '
              'progress, and back off when it ends.',
            ),
            isThreeLine: true,
            value: enabled,
            onChanged: _onSwitchChanged,
          ),
          if (enabled && hasAccess == false)
            Card.filled(
              color: colors.errorContainer,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                textColor: colors.onErrorContainer,
                iconColor: colors.onErrorContainer,
                leading: const Icon(Icons.warning_amber_rounded),
                title: const Text('Do Not Disturb access is off'),
                subtitle: const Text(
                  'Auto-mute can\'t work until you allow it again. Tap to '
                  'open settings.',
                ),
                onTap: _service.requestAccess,
              ),
            ),
          if (hasAccess != null)
            ListTile(
              leading: Icon(
                hasAccess ? Icons.check_circle_outline : Icons.block,
              ),
              title: const Text('Do Not Disturb access'),
              subtitle: Text(hasAccess ? 'Allowed' : 'Not allowed'),
              trailing: const Icon(Icons.open_in_new),
              onTap: _service.requestAccess,
            ),
          const Divider(indent: 16, endIndent: 16),
          const ListTile(
            leading: Icon(Icons.info_outline),
            subtitle: Text(
              'Alarms still ring while muted. Lessons on holidays, outside the '
              'term, or on days hidden in the weekly view are skipped.\n\n'
              'If you turn Do Not Disturb on or off yourself during a lesson, '
              'auto-mute leaves your choice alone.',
            ),
          ),
        ],
      ),
    );
  }
}
