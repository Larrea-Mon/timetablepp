import 'data/models/event.dart';

/// Route paths, so screens never hard-code URLs.
abstract final class Routes {
  static const dashboard = '/';
  static const week = '/week';
  static const events = '/events';
  static const holidays = '/holidays';
  static const settings = '/settings';

  static const newSubject = '/subjects/new';
  static String subject(int id) => '/subjects/$id';
  static const newLesson = '/week/lessons/new';
  static String lesson(int id) => '/week/lessons/$id';
  static String newEvent(EventType type) => '/events/new?type=${type.name}';
  static String event(int id) => '/events/$id';
  static const newHoliday = '/holidays/new';
  static String holiday(int id) => '/holidays/$id';

  static const appearanceSettings = '/settings/appearance';
  static const notificationSettings = '/settings/notifications';
  static const timetableSettings = '/settings/timetable';
  static const privacy = '/settings/privacy';
  static const automute = '/settings/automute';
  static const debug = '/settings/debug';
}
