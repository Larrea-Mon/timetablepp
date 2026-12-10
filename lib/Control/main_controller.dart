// ignore_for_file: , prefer_final_fields, prefer_const_constructors

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Control/widget_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Models/holidayperiod.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Models/settingsbatch.dart';
import 'package:timetablepp/Models/termperiod.dart';

import '../Models/subject.dart';

class MainController {
  MainController._privateConstructor();

  static final MainController _instance = MainController._privateConstructor();
  factory MainController() {
    return _instance;
  }
  Map<String, Color> subjectColorsMap = {};

  get getSubjectColorsMap => subjectColorsMap;

  set setSubjectColorsMap(subjectColorsMap) =>
      this.subjectColorsMap = subjectColorsMap;

  late TermPeriod _termPeriod;
  HolidayPeriod _currentHolidayPeriod = HolidayPeriod(
    start: null,
    end: null,
    name: '',
  );

  Subject _currentSubject = Subject(
      name: 'New Subject',
      abv: '',
      place: '',
      teacher: '',
      color: SubjectColors.sky.name);
  late Lesson _currentLesson;
  // TERM PERIODS -
  TermPeriod getTermPeriod() {
    var result = DatabaseController().getTermPeriod(1);
    _termPeriod = result;
    return _termPeriod;
  }

  late SettingsBatch settings;

  void setTermPeriodStart(DateTime start) {
    _termPeriod.start = start;
    DatabaseController().putTermPeriod(_termPeriod);
  }

  void setTermPeriodEnd(DateTime end) {
    _termPeriod.end = end;
    DatabaseController().putTermPeriod(_termPeriod);
  } // TERM PERIODS

  //wa LESSON
  Lesson getCurrentLesson() {
    return _currentLesson;
  }

  void setCurrentLesson(Lesson lesson) {
    //debugPrint('[MainController]: setCurrentLesson: Antes era $_currentLesson y ahora es $lesson');
    _currentLesson = lesson;
  }

  void pushCurrentLesson() {
    DatabaseController().putLesson(_currentLesson);
  }

  void deleteCurrentLesson() {
    DatabaseController().removeLesson(_currentLesson.id);
  }

  //CURRENT LESSON
  // CURRENT HOLIDAY
  HolidayPeriod getCurrentHoliday() {
    return _currentHolidayPeriod;
  }

  void setCurrentHoliday(HolidayPeriod holidayPeriod) {
    _currentHolidayPeriod = holidayPeriod;
  }

  void resetCurrentHoliday() {
    _currentHolidayPeriod.end = null;
    _currentHolidayPeriod.start = null;
    _currentHolidayPeriod.name = '';
  }

  void pushCurrentHoliday(String name) {
    _currentHolidayPeriod.setName(name);
    DatabaseController().putHolidayPeriod(getCurrentHoliday());
  }

  void deleteCurrentHoliday() {
    DatabaseController().removeHolidayPeriod(_currentHolidayPeriod.id);
  } //CURRENT HOLIDAY

  // CURRENT SUBJECT
  Subject getCurrentSubject() {
    return _currentSubject;
  }

  void setCurrentSubject(Subject subject) {
    debugPrint(
        '[MainController] : SetcurrentSubject(Antes era $_currentSubject y ahora va a ser $subject)');
    _currentSubject = subject;
    debugPrint(
        '[MainController] : SetcurrentSubject(TEST: _currentSubject es: $_currentSubject)');
  }

  void resetCurrentSubject() {
    _currentSubject = Subject(
        name: 'New Subject',
        abv: '',
        place: '',
        teacher: '',
        color: SubjectColors.sky.name);
  }

  void pushCurrentSubject() {
    DatabaseController().putSubject(_currentSubject);
  }

  void deleteCurrentSubject() {
    DatabaseController().removeSubject(_currentSubject.id);
  }

  //CURRENT SUBJECT

  //SUBJECT DB
  editCurrentSubject(
      String name, String abv, String teacher, String place, String color) {
    _currentSubject.name = name;
    _currentSubject.abv = abv;
    _currentSubject.teacher = teacher;
    _currentSubject.place = place;
    _currentSubject.color = color;
  }

//SUBJECT DB
  void initColorsMap() {
    subjectColorsMap['sky'] = Colors.blue[200]!;
    subjectColorsMap['river'] = Colors.blue[700]!;
    subjectColorsMap['grass'] = Colors.green[200]!;
    subjectColorsMap['forest'] = Colors.green[700]!;
    subjectColorsMap['sun'] = Colors.yellow[600]!;
    subjectColorsMap['orange'] = Colors.orange[600]!;
    subjectColorsMap['pink'] = Colors.pink[300]!;
    subjectColorsMap['apple'] = Colors.red[600]!;
    subjectColorsMap['lila'] = Colors.purple[400]!;
    subjectColorsMap['purple'] = Colors.purple[600]!;
    subjectColorsMap['chocolate'] = Colors.brown[400]!;
    subjectColorsMap['wood'] = Colors.brown[700]!;
  }

  Color getColorFromName(String name) {
    var result = subjectColorsMap[name];
    if (result != null) {
      //DO NOTHING
    } else {
      result = subjectColorsMap['river'];
    }
    return result!;
  }

  String? getNameForColor(Color color) {
    var orig = subjectColorsMap;
    var reversed =
        Map.fromEntries(orig.entries.map((e) => MapEntry(e.value, e.key)));
    return reversed[color];
  }

  Map<ColorSwatch<Object>, String> generateColorSwatchMap() {
    var result = <ColorSwatch<Object>, String>{
      //ColorTools.createPrimarySwatch(subjectColorsMap['sky']!) : 'sky',
    };
    for (var element in SubjectColors.values) {
      debugPrint(element.name);
      result[ColorTools.createPrimarySwatch(subjectColorsMap[element.name]!)] =
          element.name;
    }

    return result;
  }
  //COLORS

  void initAll() {
    SettingsController().initSettings();
    initColorsMap();
    WidgetController().initWidgetTheme();
  }

  String getUpcomingEventsText() {
    List<Event> events =
        DatabaseController().getAllEventsType(EventTypes.homework);
    events = _trimEvents(events);
    int tareas0 = 0;
    int tareas1 = 0;
    int tareas2 = 0;
    int tareas3 = 0;
    int examenes3 = 0;

    for (var ev in events) {
      if (ev.date.isBefore(DateTime.now())) {
        tareas0++;
      } else if (ev.date.day == DateTime.now().day) {
        tareas1++;
      } else if (ev.date.day == DateTime.now().day + 1) {
        tareas2++;
      } else {
        tareas3++;
      }
    }
    List<Event> exames = DatabaseController().getAllEventsType(EventTypes.exam);
    exames = _trimEvents(exames);
    for (var ex in exames) {
      if(ex.date.isAfter(DateTime.now())){
        examenes3++;
      }
    }


    return "$tareas0 Tareas atrasadas\n$tareas1 Tareas hoy, $tareas2 mañana\n$tareas3 Tareas futuras.\n$examenes3 Exámenes futuros";
  }

  List<Event> _trimEvents(List<Event> events) {
    List<Event> result = List.empty(growable: true);
    for (var event in events) {
      if (event.getStatus() == EventStatus.uncompleted) {
        result.add(event);
      }
    }
    return result;
  }
}

void todoButton() {
  Fluttertoast.showToast(
      msg: '//TODO implementar esto', backgroundColor: Colors.grey);
}
