import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router.dart';
import '../shell/app_drawer.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    ListTile entry(String title, String route) => ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(route),
    );

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          entry('Appearance', Routes.appearanceSettings),
          entry('Notifications', Routes.notificationSettings),
          entry('Auto-mute', Routes.automute),
          entry('Weekly timetable', Routes.timetableSettings),
          entry('Privacy', Routes.privacy),
          // Developer tools are only available in debug builds.
          if (kDebugMode) entry('DEBUG', Routes.debug),
        ],
      ),
    );
  }
}
