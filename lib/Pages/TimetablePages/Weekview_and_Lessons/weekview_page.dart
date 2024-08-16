// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';

import 'package:timetablepp/Control/weekview_controller.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Pages/SettingsPages/Timetable/settings_weekview_times_page.dart';
import 'package:time_planner/time_planner.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/add_lesson_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/edit_lesson_page.dart';


class WeekViewPage extends StatefulWidget {
  const WeekViewPage({super.key});

  @override
  State<WeekViewPage> createState() => _WeekViewPageState();
}

class _WeekViewPageState extends State<WeekViewPage> {
  late MyCustomGrid customGrid;
  @override
  void initState() {
    customGrid = MyCustomGrid();
    super.initState();
  }

  IconButton buildSettingsIconButton() {
    return IconButton(
      onPressed: () async {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SettingsTimesPage(),
          ),
        )
            .then(
          (_) => setState(() {}),
        )
            .then(
          (value) {
            Fluttertoast.showToast(
                msg: 'Recarga la página para ver tus cambios',
                backgroundColor: Colors.grey);
          },
        );
      },
      icon: Icon(Icons.settings),
    );
  }

  IconButton buildAddLessonIconButton() {
    return IconButton(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddLessonPage(),
          ),
        ).then((_) => setState(() {}));
      },
      icon: Icon(Icons.add_box),
    );
  }

  AppBar buildWeekViewAppBar() {
    return AppBar(
      title: Text('Vista Semanal'),
      actions: <Widget>[
        buildSettingsIconButton(),
        buildAddLessonIconButton(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildWeekViewAppBar(),
      body: customGrid,
    );
  }
}

class MyCustomGrid extends StatefulWidget {
  const MyCustomGrid({super.key});
  @override
  State<StatefulWidget> createState() => MyCustomGridState();
}

class MyCustomGridState extends State<MyCustomGrid> {
  //late List<TimePlannerTitle> headers;
  //late List<TimePlannerTask> tasks;
  @override
  void initState() {
    //headers = WeekviewBackend().getActiveDays();
    //tasks = WeekviewBackend().getTasks();
    super.initState();
  }

  List<TimePlannerTask> getTasks() {
    List<TimePlannerTask> result = List.empty(growable: true);

    int counter = 0;
    for (var i = 0; i < 6; i++) {
      int dayMod = (i + SettingsController().getFirstDayOfTheWeek()) % 7;
      if (SettingsController().getIsDayActive(day: dayMod)) {
        debugPrint(
            '[WeekviewPage]: GetTasks: Pintando las tasks del dia de la semana: $dayMod');
        List<Lesson> lessons = WeekviewController().getLessonsDay(day: dayMod);
        debugPrint(
            '[WeekviewPage]: GetTasks: Hay ${lessons.length} clases el día $dayMod');
        for (var element in lessons) {
          result.add(
            TimePlannerTask(
              onTap: () async {
                MainController().setCurrentLesson(element); 
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditLessonPage(),
                  ),
                );
              },
              color: MainController()
                  .getColorFromName(element.subject.target!.color),
              minutesDuration: element.getDuration(),
              dateTime: TimePlannerDateTime(
                  day: counter,
                  hour: element.startHour,
                  minutes: element.startMinute),
              child: ListTile(
                contentPadding: EdgeInsets.fromLTRB(5, 0, 5, 5),
                isThreeLine: true,
                title: Text(element.subject.target!.abv!),
                subtitle: Text(
                  element.subject.target!.place!,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                ),
              ),
            ),
          );
        }
        counter++;
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    TimePlanner myTimePlanner = TimePlanner(
      startHour: SettingsController().getWeekviewStartTime(),
      endHour: SettingsController().getWeekviewEndTime(),
      use24HourFormat: true,
      headers: WeekviewController().getActiveDays(),
      tasks: getTasks(),
      style:
          TimePlannerStyle(showScrollBar: true, cellWidth: 65, cellHeight: 65),
    );
    return myTimePlanner;
  }
}
