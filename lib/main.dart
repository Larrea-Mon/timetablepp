// ignore_for_file: unused_import

import 'package:material_ui/material_ui.dart';
import 'package:timetablepp/Control/Notifications/notifications_controller.dart';
import 'package:timetablepp/Control/app_theme_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Pages/TimetablePages/dashboard_page.dart';
import 'Control/objectbox.dart';
import 'Pages/holder_page.dart';
import 'dart:async';

late ObjectBox objectbox;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  objectbox = await ObjectBox.create();
  await NotificationsController.init();
  MainController().initAll();
  AppThemeController().initAppTheme();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppTheme>(
      valueListenable: AppThemeController().activeTheme,
      builder: (context, appTheme, _) => MaterialApp(
        theme: appTheme.data,
        title: 'Timetable++',
        home: const DashboardPage(),
      ),
    );
  }

  /*return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Timetable ++',
        theme: AppThemeController().getTheme(),
        home: const HolderPage(),
      ),
    );*/
}

class MyAppState extends ChangeNotifier {}
