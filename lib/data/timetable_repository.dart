import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'models/app_settings.dart';
import 'models/event.dart';
import 'models/holiday.dart';
import 'models/lesson.dart';
import 'models/subject.dart';
import 'objectbox.g.dart';

/// The only class that talks to ObjectBox. Screens read data through the
/// providers in `providers.dart`, which wrap the `watch*` streams below, so
/// they rebuild automatically after any write.
class TimetableRepository {
  TimetableRepository(this._store);

  /// Opens (or creates) the database in the app's documents folder.
  static Future<TimetableRepository> open() async {
    final Directory docsDir = await getApplicationDocumentsDirectory();
    // Data from the pre-2026 schema lived in "obx-example"; it is not
    // compatible with the current models, so it is discarded.
    final Directory legacyDir = Directory(p.join(docsDir.path, 'obx-example'));
    if (legacyDir.existsSync()) {
      legacyDir.deleteSync(recursive: true);
    }
    final Store store = await openStore(
      directory: p.join(docsDir.path, 'timetable-db'),
    );
    return TimetableRepository(store);
  }

  final Store _store;
  late final Box<Subject> _subjects = _store.box<Subject>();
  late final Box<Lesson> _lessons = _store.box<Lesson>();
  late final Box<Event> _events = _store.box<Event>();
  late final Box<Holiday> _holidays = _store.box<Holiday>();
  late final Box<AppSettings> _settings = _store.box<AppSettings>();

  // --- Subjects ---
  Stream<List<Subject>> watchSubjects() => _subjects
      .query()
      .order(Subject_.name) // ObjectBox sorts strings case-insensitively.
      .watch(triggerImmediately: true)
      .map((query) => query.find());

  Subject? getSubject(int id) => _subjects.get(id);

  void saveSubject(Subject subject) => _subjects.put(subject);

  /// Deletes a subject together with all of its lessons and events, in a
  /// single transaction so a failure can't leave orphans behind.
  void deleteSubject(int id) {
    _store.runInTransaction(TxMode.write, () {
      _removeWhere(_lessons.query(Lesson_.subject.equals(id)));
      _removeWhere(_events.query(Event_.subject.equals(id)));
      _subjects.remove(id);
    });
  }

  // --- Lessons ---
  Stream<List<Lesson>> watchLessons() => _lessons
      .query()
      .order(Lesson_.startMinute)
      .watch(triggerImmediately: true)
      .map((query) => query.find());

  Lesson? getLesson(int id) => _lessons.get(id);

  void saveLesson(Lesson lesson) => _lessons.put(lesson);

  void deleteLesson(int id) => _lessons.remove(id);

  // --- Events ---
  Stream<List<Event>> watchEvents() => _events
      .query()
      .order(Event_.date)
      .watch(triggerImmediately: true)
      .map((query) => query.find());

  Event? getEvent(int id) => _events.get(id);

  void saveEvent(Event event) => _events.put(event);

  void deleteEvent(int id) => _events.remove(id);

  // --- Holidays ---
  Stream<List<Holiday>> watchHolidays() => _holidays
      .query()
      .order(Holiday_.start)
      .watch(triggerImmediately: true)
      .map((query) => query.find());

  Holiday? getHoliday(int id) => _holidays.get(id);

  void saveHoliday(Holiday holiday) => _holidays.put(holiday);

  void deleteHoliday(int id) => _holidays.remove(id);

  // --- Settings ---
  AppSettings loadSettings() => _settings.getAll().firstOrNull ?? AppSettings();

  void saveSettings(AppSettings settings) => _settings.put(settings);

  // --- Debug helpers ---
  /// Deletes everything except settings. Returns the number of removed rows.
  int deleteAllData() {
    return _store.runInTransaction(TxMode.write, () {
      return _events.removeAll() +
          _lessons.removeAll() +
          _subjects.removeAll() +
          _holidays.removeAll();
    });
  }

  void _removeWhere<T>(QueryBuilder<T> builder) {
    final Query<T> query = builder.build();
    query.remove();
    query.close();
  }
}
