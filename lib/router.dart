import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models/event.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/events/event_form_page.dart';
import 'features/events/events_page.dart';
import 'features/holidays/holiday_form_page.dart';
import 'features/holidays/holidays_page.dart';
import 'features/settings/appearance_settings_page.dart';
import 'features/settings/automute_page.dart';
import 'features/settings/debug_page.dart';
import 'features/settings/notification_settings_page.dart';
import 'features/settings/privacy_page.dart';
import 'features/settings/settings_page.dart';
import 'features/settings/timetable_settings_page.dart';
import 'features/shell/app_drawer.dart';
import 'features/subjects/subject_form_page.dart';
import 'features/timetable/lesson_form_page.dart';
import 'features/timetable/week_view_page.dart';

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

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// A full-screen route above the drawer shell (forms and sub-pages).
GoRoute _page(String path, Widget Function(GoRouterState state) builder) {
  return GoRoute(
    path: path,
    parentNavigatorKey: _rootNavigatorKey,
    builder: (context, state) => builder(state),
  );
}

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final GoRouter router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.dashboard,
  routes: [
    // The five drawer sections. Each branch keeps its own state when the
    // user switches sections. Order must match the drawer entries.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.dashboard,
              builder: (context, state) => const DashboardPage(),
              routes: [
                _page('subjects/new', (_) => const SubjectFormPage()),
                _page(
                  'subjects/:id',
                  (state) => SubjectFormPage(subjectId: _id(state)),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.week,
              builder: (context, state) => const WeekViewPage(),
              routes: [
                _page('lessons/new', (_) => const LessonFormPage()),
                _page(
                  'lessons/:id',
                  (state) => LessonFormPage(lessonId: _id(state)),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.events,
              builder: (context, state) => const EventsPage(),
              routes: [
                _page(
                  'new',
                  (state) => EventFormPage(
                    initialType:
                        EventType.values
                            .asNameMap()[state.uri.queryParameters['type']] ??
                        EventType.exam,
                  ),
                ),
                _page(':id', (state) => EventFormPage(eventId: _id(state))),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.holidays,
              builder: (context, state) => const HolidaysPage(),
              routes: [
                _page('new', (_) => const HolidayFormPage()),
                _page(':id', (state) => HolidayFormPage(holidayId: _id(state))),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => const SettingsPage(),
              routes: [
                _page('appearance', (_) => const AppearanceSettingsPage()),
                _page('notifications', (_) => const NotificationSettingsPage()),
                _page('timetable', (_) => const TimetableSettingsPage()),
                _page('privacy', (_) => const PrivacyPage()),
                _page('automute', (_) => const AutoMutePage()),
                if (kDebugMode) _page('debug', (_) => const DebugPage()),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
