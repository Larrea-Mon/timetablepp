import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/providers.dart';
import 'data/timetable_repository.dart';
import 'notifications/notification_service.dart';
import 'router.dart';
import 'theme/app_themes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final TimetableRepository repository = await TimetableRepository.open();
  await NotificationService.init();

  runApp(
    ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(repository)],
      child: const TimetableApp(),
    ),
  );
}

class TimetableApp extends ConsumerWidget {
  const TimetableApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String themeId = ref.watch(
      settingsProvider.select((settings) => settings.themeId),
    );
    final AppTheme theme = appThemeById(themeId);
    return MaterialApp.router(
      title: 'Timetable++',
      theme: theme.light,
      darkTheme: theme.dark,
      themeMode: theme.mode,
      routerConfig: router,
    );
  }
}
