import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../shared/widgets.dart';
import '../../theme/app_themes.dart';

class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String currentId = appThemeById(ref.watch(settingsProvider).themeId)
        .id;

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const SectionHeader('Theme'),
          RadioGroup<String>(
            groupValue: currentId,
            onChanged: (id) {
              if (id == null) return;
              ref
                  .read(settingsProvider.notifier)
                  .edit((settings) => settings.themeId = id);
            },
            child: Column(
              children: [
                for (final theme in appThemes)
                  RadioListTile<String>(
                    value: theme.id,
                    title: Text(theme.label),
                    subtitle: theme.brightness == null
                        ? const Text('Follows your phone\'s light/dark mode')
                        : null,
                    secondary: _ThemeSwatch(theme: theme),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small preview of a theme's main colours.
class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.theme});

  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    // For "System", preview whichever brightness the phone is using now.
    final Brightness brightness =
        theme.brightness ?? MediaQuery.platformBrightnessOf(context);
    final ColorScheme colors =
        (brightness == Brightness.dark ? theme.dark : theme.light).colorScheme;
    return Container(
      width: 48,
      height: 32,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        // The colour blocks have no content, so stretch them to full height.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final color in [
            colors.surface,
            colors.primary,
            colors.primaryContainer,
          ])
            Expanded(child: ColoredBox(color: color)),
        ],
      ),
    );
  }
}
