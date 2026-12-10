import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'automute/auto_mute_service.dart';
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

class TimetableApp extends ConsumerStatefulWidget {
  const TimetableApp({super.key});

  @override
  ConsumerState<TimetableApp> createState() => _TimetableAppState();
}

class _TimetableAppState extends ConsumerState<TimetableApp> {
  @override
  void initState() {
    super.initState();
    // Keep the native auto-mute schedule in step with the timetable. Runs on
    // every launch too, which extends the schedule's 60-day horizon.
    ref.listenManual(autoMutePlanProvider, (_, plan) {
      if (plan != null) {
        syncAutoMute(ref.read(autoMuteServiceProvider), plan);
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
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
