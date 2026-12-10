import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'automute/auto_mute_service.dart';
import 'data/providers.dart';
import 'data/timetable_repository.dart';
import 'homescreen/home_widget_service.dart';
import 'notifications/notification_service.dart';
import 'notifications/reminder_sync.dart';
import 'router.dart';
import 'theme/app_themes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final TimetableRepository repository = await TimetableRepository.open();
  await NotificationService.init();
  HomeWidgetService.init();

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
  late final AppLifecycleListener _lifecycle;
  Timer? _reminderDebounce;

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

    // Same for reminders. Rescheduling cancels and re-adds every reminder, so
    // wait for a burst of changes (e.g. loading sample data) to settle.
    ref.listenManual(reminderPlanProvider, (_, reminders) {
      if (reminders == null) return;
      _reminderDebounce?.cancel();
      _reminderDebounce = Timer(
        const Duration(milliseconds: 500),
        () => NotificationService.schedule(reminders),
      );
    }, fireImmediately: true);

    // And the home-screen widgets' copy of today's lessons and upcoming tasks.
    ref.listenManual(homeWidgetDataProvider, (_, data) {
      if (data != null) HomeWidgetService.update(data);
    }, fireImmediately: true);

    // Recompute all three when the app comes back to the foreground: this moves
    // their time horizons (and the widgets' "today") forward and picks up exact-alarm access the user
    // may have just granted in system settings.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(autoMutePlanProvider);
        ref.invalidate(reminderPlanProvider);
        ref.invalidate(homeWidgetDataProvider);
      },
    );

    NotificationService.onTap = _openRoute;
    HomeWidgetService.onOpen = _openRoute;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The app may have been launched by tapping a notification or a widget.
      final String? launchRoute =
          NotificationService.launchRoute ??
          await HomeWidgetService.takeLaunchRoute();
      NotificationService.launchRoute = null;
      if (launchRoute != null && mounted) _openRoute(launchRoute);
      await _askForNotificationPermissionOnce();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _reminderDebounce?.cancel();
    NotificationService.onTap = null;
    HomeWidgetService.onOpen = null;
    super.dispose();
  }

  /// Opens the screen a tapped notification or widget points to.
  void _openRoute(String route) {
    // Top-level sections are switched to; detail pages open on top.
    if (route == Routes.week || route == Routes.events) {
      router.go(route);
    } else {
      router.push(route);
    }
  }

  Future<void> _askForNotificationPermissionOnce() async {
    if (ref.read(settingsProvider).notificationPermissionAsked) return;
    ref
        .read(settingsProvider.notifier)
        .edit((settings) => settings.notificationPermissionAsked = true);
    await NotificationService.requestPermission();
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
