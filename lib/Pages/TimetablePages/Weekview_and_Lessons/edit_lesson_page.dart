// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, must_be_immutable, unused_import

import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Control/weekview_controller.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Models/subject.dart';
import 'package:timetablepp/Pages/SettingsPages/Timetable/settings_weekview_times_page.dart';
import 'package:timetablepp/Pages/shared_widgets.dart';

class EditLessonPage extends StatefulWidget {
  const EditLessonPage({super.key});

  @override
  State<EditLessonPage> createState() => _EditLessonPageState();
}

class _EditLessonPageState extends State<EditLessonPage> {
  @override
  void initState() {
    super.initState();
  }

  //MATERIALES NECESARIOS PARA EL ASUNTO
  Color pickedcolor = Colors.black;
  int pickedDayOfTheWeek = MainController().getCurrentLesson().getDay();
  TimeOfDay pickedStartTime =
      MainController().getCurrentLesson().getStartTimeOfDay();
  TimeOfDay pickedEndTime =
      MainController().getCurrentLesson().getEndTimeOfDay();
  Subject? pickedSubject = MainController().getCurrentLesson().subject.target;

  late AppBar myAppBar = AppBar(
    title: Text(MainController().getCurrentLesson().subject.target!.name!),
    actions: [
      IconButton(
        onPressed: () async {
          final lesson = MainController().getCurrentLesson();
          final confirmed = await confirmDelete(
            context,
            'esta clase de ${lesson.subject.target?.name ?? ''}',
          );
          if (!confirmed || !mounted) return;
          MainController().deleteCurrentLesson();
          Navigator.of(context).pop();
        },
        icon: Icon(Icons.delete),
      ),
      IconButton(
        onPressed: () {
          final Subject? subject = pickedSubject;
          if (subject != null) {
            if ((pickedStartTime.hour > pickedEndTime.hour) ||
                ((pickedStartTime.hour == pickedEndTime.hour) &&
                    (pickedStartTime.minute > pickedEndTime.minute))) {
              Fluttertoast.showToast(
                  msg: 'La hora inicio debe ser anterior a la hora final.',
                  backgroundColor: Colors.grey);
            } else {
              Lesson myLesson = MainController().getCurrentLesson();
               myLesson.day = pickedDayOfTheWeek;
              myLesson.setStartTimeOfDay(pickedStartTime);
              myLesson.setEndTimeOfDay(pickedEndTime);
              myLesson.subject.target = subject;
              MainController().setCurrentLesson(myLesson);
              MainController().pushCurrentLesson();
              Navigator.of(context).pop();
            }
          } else {
            Fluttertoast.showToast(
                msg: 'Debes Elegir una asignatura',
                backgroundColor: Colors.grey);
          }
        },
        icon: Icon(Icons.save_as),
      ),
    ],
  );

  Widget _buildPickSubjectListTile() {
    // Not a ListTile trailing widget: long subject names would make the
    // dropdown wider than the tile, which ListTile reports as an error.
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SubjectDropdown(
        initialSubject: pickedSubject,
        onSelected: (subject) => pickedSubject = subject,
      ),
    );
  }

  Column _buildPickDayOfTheWeekColumn() {
    Slider mySlider = Slider(
      value: pickedDayOfTheWeek.toDouble(),
      min: 1.0,
      divisions: 6,
      max: 7.0,
      label: intToDay(pickedDayOfTheWeek),
      onChanged: (double value) {
        setState(
          () {
            pickedDayOfTheWeek = value.toInt();
            //SettingsController().setFirstDayOfTheWeek(value.toInt());
          },
        );
      },
    );
    Padding mySliderRow = Padding(
      padding: EdgeInsets.fromLTRB(15, 10, 15, 0),
      child: mySlider,
    );

    ListTile myTitleTile = ListTile(
      title: Text(
        'Día de la clase',
        style: TextStyle(
          color: Colors.blue,
        ),
      ),
    );

    return Column(
      children: [myTitleTile, mySliderRow],
    );
  }
  /*ListTile _buildPickStartHour(){
    return ListTile(title: Text(pickedStartTime.toString()),);
  }*/

  Column _buildPickHourColumn() {
    ListTile myTitleTile = ListTile(
      title: Text(
        'Horas de la clase',
        style: TextStyle(
          color: Colors.blue,
        ),
      ),
    );

    Row myRow = Row(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(0, 0, 20, 0),
          child: OutlinedButton.icon(
            onPressed: () async {
              TimeOfDay? pickedTime = await showDialog(
                context: context,
                builder: (BuildContext context) {
                  return TimePickerDialog(
                    initialTime: pickedStartTime,
                    initialEntryMode: TimePickerEntryMode.dial,
                  );
                },
              );
              if (pickedTime != null) {
                setState(() {
                  pickedStartTime = pickedTime;
                });
              }
            },
            icon: Icon(Icons.access_time),
            label: Text('Inicio: ${toDtoString(pickedStartTime)}'),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 0, 0),
          child: OutlinedButton.icon(
            onPressed: () async {
              TimeOfDay? pickedTime = await showDialog(
                context: context,
                builder: (BuildContext context) {
                  return TimePickerDialog(
                    initialTime: pickedEndTime,
                    initialEntryMode: TimePickerEntryMode.dial,
                  );
                },
              );
              if (pickedTime != null) {
                setState(() {
                  pickedEndTime = pickedTime;
                });
              }
            },
            icon: Icon(Icons.timelapse),
            label: Text('Final: ${toDtoString(pickedEndTime)}'),
          ),
        )
      ],
    );

    return Column(
      children: [
        myTitleTile,
        Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: myRow,
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myAppBar,
      body: Column(
        children: [
          _buildPickSubjectListTile(),
          _buildPickDayOfTheWeekColumn(),
          _buildPickHourColumn(),
        ],
      ),
    );
  }
}
