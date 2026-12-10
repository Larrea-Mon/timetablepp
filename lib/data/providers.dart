import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/app_settings.dart';
import 'models/event.dart';
import 'models/holiday.dart';
import 'models/lesson.dart';
import 'models/subject.dart';
import 'timetable_repository.dart';

/// The opened repository. `main()` overrides this after opening the database.
final repositoryProvider = Provider<TimetableRepository>(
  (ref) => throw UnimplementedError('repositoryProvider must be overridden'),
);

final subjectsProvider = StreamProvider<List<Subject>>(
  (ref) => ref.watch(repositoryProvider).watchSubjects(),
);

/// Lessons and events show their subject's name and colour. Watching
/// [subjectsProvider] re-queries them whenever a subject is edited, so they
/// never display a stale cached subject.
final lessonsProvider = StreamProvider<List<Lesson>>((ref) {
  ref.watch(subjectsProvider);
  return ref.watch(repositoryProvider).watchLessons();
});

final eventsProvider = StreamProvider<List<Event>>((ref) {
  ref.watch(subjectsProvider);
  return ref.watch(repositoryProvider).watchEvents();
});

final holidaysProvider = StreamProvider<List<Holiday>>(
  (ref) => ref.watch(repositoryProvider).watchHolidays(),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(repositoryProvider).loadSettings();

  /// Applies [change] to the settings, saves them and notifies listeners.
  ///
  /// ```dart
  /// ref.read(settingsProvider.notifier).edit((s) => s.firstDayOfWeek = 7);
  /// ```
  void edit(void Function(AppSettings settings) change) {
    final repository = ref.read(repositoryProvider);
    // A fresh copy, so Riverpod sees a new object and notifies listeners.
    final AppSettings settings = repository.loadSettings();
    change(settings);
    repository.saveSettings(settings);
    state = settings;
  }
}
