// ignore_for_file: prefer_const_constructors, unused_import, unused_element

import 'package:material_ui/material_ui.dart';
import 'package:time_planner/time_planner.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Models/subject.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/edit_lesson_page.dart';

class WeekviewController {
  WeekviewController._privateConstructor();

  static final WeekviewController _instance =
      WeekviewController._privateConstructor();
  factory WeekviewController() {
    return _instance;
  }

  List<DateTime> getDatesForWeekView() {
    //EN DESUSO TOTAL
    DateTime now = DateTime.now();
    DateTime date = DateTime(now.year, now.month, now.day);
    List<DateTime> result = List<DateTime>.empty(growable: true);
    //result.add(date);
    //CALCULAMOS LOS DIAS QUE MOSTRAR EN EL CALENDARIO.
    int firstDotW = SettingsController().getFirstDayOfTheWeek();
    //EL PLAN: PRIMERO SACAR LA SEMANA, SUS SIETE DÍAS Y LUEGO RESTAR LOS DIAS INACTIVOS
    //PASO 1
    if (date.weekday == firstDotW) {
      debugPrint('[WeekviewBackend]: Haber si me muero 1');
      for (var i = 0; i < 7; i++) {
        result.add(date.add(Duration(days: i)));
      }
      /*
      result.add(date.add(Duration(days: 1)));
      result.add(date.add(Duration(days: 2)));
      result.add(date.add(Duration(days: 3)));       
      result.add(date.add(Duration(days: 4))); 
      result.add(date.add(Duration(days: 5))); 
      result.add(date.add(Duration(days: 6))); 
      result.add(date.add(Duration(days: 7))); 
      */
    } else if (date.weekday > firstDotW) {
      debugPrint('[WeekviewBackend]:Haber si me muero 2');
      int delta = firstDotW - date.weekday;
      for (var i = 0; i < 7; i++) {
        if (i < delta) {
          result.add(date.subtract(Duration(days: delta - i)));
        } else if (i >= delta) {
          result.add(date.add(Duration(days: i - delta)));
        }
      }
    } else if (date.weekday < firstDotW) {
      debugPrint('[WeekviewBackend]: Haber si me muero 3');
      int delta = date.weekday - firstDotW;
      for (var i = 0; i < 7; i++) {
        if (i < delta) {
          result.add(date.subtract(Duration(days: delta - i)));
        } else if (i >= delta) {
          result.add(date.add(Duration(days: i - delta)));
        }
      }
    }
    for (var i = 0; i < 7; i++) {
      debugPrint('[WeekviewBackend][getDatesForWeekView]:${result[i]}');
    }
    return result;
  }

  static const List<String> _dayNames = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  /// The active weekdays (1 = Monday ... 7 = Sunday) in display order,
  /// starting from the user's first day of the week.
  List<int> getActiveDaysInOrder() {
    return weekdaysStartingFrom(SettingsController().getFirstDayOfTheWeek())
        .where((day) => SettingsController().getIsDayActive(day: day))
        .toList();
  }

  List<TimePlannerTitle> getActiveDays() {
    return [
      for (final day in getActiveDaysInOrder())
        TimePlannerTitle(title: _dayNames[day - 1]),
    ];
  }

  List<Lesson> getLessonsDay({required int day}) {
    debugPrint(
      '[WeekviewBackend]: getLessonsDay(): me han pedido el numero de clases del día de la semana:$day',
    );
    List<Lesson> result = List.empty(growable: true);
    List<Lesson> lessons = DatabaseController().getActiveLessons();
    ('[WeekviewBackend]: getLessonsDay(): Hay un total de ${lessons.length} lessons.');
    for (var lesson in lessons) {
      if (lesson.day == day) {
        result.add(lesson);
      }
    }
    ('[WeekviewBackend]getLessonsDay(): result contiene ${result.length} lessons.');
    return result;
  }

  int _getRelativeLessonDay(Lesson lesson) {
    int result = 0;
    result = result + lesson.day;
    result = result - SettingsController().getFirstDayOfTheWeek();
    return result;
  }

  List<Subject> getAllSubjects() {
    return DatabaseController().getAllSubjects();
  }
}

/// All seven weekdays (1 = Monday ... 7 = Sunday) in order, starting at
/// [firstDay]. For example `weekdaysStartingFrom(7)` is `[7, 1, 2, 3, 4, 5, 6]`.
List<int> weekdaysStartingFrom(int firstDay) => [
      for (var i = 0; i < 7; i++) ((firstDay - 1 + i) % 7) + 1,
    ];
