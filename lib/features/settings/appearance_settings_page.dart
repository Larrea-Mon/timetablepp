import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../theme/app_themes.dart';

class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppTheme current = appThemeById(ref.watch(settingsProvider).themeId);

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('App theme'),
            subtitle: Text('Current theme: ${current.label}'),
            onTap: () async {
              final String? picked = await showDialog<String>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Choose a theme'),
                  children: [
                    for (final theme in appThemes)
                      SimpleDialogOption(
                        onPressed: () => Navigator.of(context).pop(theme.id),
                        child: Text(theme.label),
                      ),
                  ],
                ),
              );
              if (picked != null) {
                ref
                    .read(settingsProvider.notifier)
                    .edit((settings) => settings.themeId = picked);
              }
            },
          ),
        ],
      ),
    );
  }
}
