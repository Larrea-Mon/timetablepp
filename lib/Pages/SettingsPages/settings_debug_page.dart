// ignore_for_file: prefer_const_constructors
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/Notifications/notifications_controller.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Models/holidayperiod.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Models/subject.dart';

class SettingsDebugPage extends StatefulWidget {
  const SettingsDebugPage({super.key});

  @override
  State<SettingsDebugPage> createState() => _SettingsDebugPageState();
}

class _SettingsDebugPageState extends State<SettingsDebugPage> {
  AppBar _buildDebugAppbar() {
    return AppBar(
      title: Text('Debug'),
      actions: <Widget>[
        IconButton(
          icon: Icon(Icons.info),
          onPressed: () async {
            _checkPendingNotificationRequests();
          },
        ),
      ],
    );
  }

  Future<void> _checkPendingNotificationRequests() async {
    final List<PendingNotificationRequest> pendingNotificationRequests =
        await NotificationsController().getPendingNotificationRequests();
    return showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              content: Text(
                  '${pendingNotificationRequests.length} notificaciones pendientes.'),
              actions: <Widget>[
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('Ok'))
              ],
            ));
  }

  ListTile _buildAddHolidaysTile() {
    return ListTile(
      title: Text('Añade Vacaciones'),
      enabled: true,
      onTap: () {
        debugAddHolidays();
        List<HolidayPeriod> holidays =
            DatabaseController().getAllHolidayPeriods();
        for (var i = 0; i < holidays.length; i++) {
          debugPrint('$i');
          debugPrint(holidays[i].toString());
        }
        Fluttertoast.showToast(
          msg: 'Añadidas',
        );
      },
    );
  }

  ListTile _buildRemoveHolidaysTile() {
    return ListTile(
      title: Text('Borra todas las vacaciones'),
      enabled: true,
      onTap: () {
        int i = DatabaseController().deleteHolidays();

        Fluttertoast.showToast(
          msg: 'Eliminadas $i vacaciones',
        );
      },
    );
  }

  ListTile _buildAddSubjectsTile() {
    return ListTile(
      title: Text('Añade Asignaturas'),
      enabled: true,
      onTap: () {
        DatabaseController().deleteAllSubjects();
        debugAddSubjects();
        Fluttertoast.showToast(
          msg: 'Añadidas Asignaturas',
        );
      },
    );
  }

  ListTile _buildRemoveSubjectsTile() {
    return ListTile(
      title: Text('Borra todas las Asignaturas'),
      enabled: true,
      onTap: () {
        int i = DatabaseController().deleteAllSubjects();

        Fluttertoast.showToast(
          msg: 'Eliminadas $i asignaturas',
        );
      },
    );
  }

  ListTile _buildViewAllSettingsTile() {
    return ListTile(
      title: Text('Ver todas las opciones'),
      enabled: true,
      onTap: () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('settingsbatch'),
              content: Text(SettingsController().getAllSettings().toString()),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('ok'))
              ],
            );
          },
        );
      },
    );
  }

  ListTile _buildRemoveLessonsTile() {
    return ListTile(
      title: Text('Borra todas las Lessons'),
      enabled: true,
      onTap: () {
        int i = DatabaseController().deleteAllLessons();

        Fluttertoast.showToast(
          msg: 'Eliminadas $i Lessons',
        );
      },
    );
  }

  _buildViewLessonsTile() {
    return ListTile(
      title: Text('Ver todas las Lessons'),
      enabled: true,
      onTap: () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('lessons'),
              content: Text(DatabaseController().getAllLessons().toString()),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('ok'))
              ],
            );
          },
        );
      },
    );
  }

  _buildAddEventsTile() {
    return ListTile(
      title: Text('Añade Eventos'),
      enabled: true,
      onTap: () async {
        debugAddEvents();
        Fluttertoast.showToast(msg: 'Añadidos Events');
      },
    );
  }

  _buildRemoveEventsTile() {
    return ListTile(
      title: Text('Borra todas los Eventos'),
      enabled: true,
      onTap: () {
        int i = DatabaseController().removeAllEvents();

        Fluttertoast.showToast(
          msg: 'Eliminadas $i eventos',
        );
      },
    );
  }

  _buildAddLessonsTile() {
    return ListTile(
      title: Text('Reiniciar Lessons'),
      enabled: true,
      onTap: () {
        DatabaseController().deleteAllLessons();
        debugAddLessons();
        Fluttertoast.showToast(msg: 'Añadidas Lessons');
      },
    );
  }

  _buildViewAllEventsTile() {
    return ListTile(
      title: Text('Ver todas las Events'),
      enabled: true,
      onTap: () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Eventos'),
              content: Text(DatabaseController().getAllEvents().toString()),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('ok'))
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildDebugAppbar(),
      body: ListView(
        children: <Widget>[
          _buildViewAllSettingsTile(),
          //holidays
          _buildAddHolidaysTile(),
          _buildRemoveHolidaysTile(),
          //subjects
          _buildAddSubjectsTile(),
          _buildRemoveSubjectsTile(),
          //lessons
          _buildAddLessonsTile(),
          _buildRemoveLessonsTile(),
          _buildViewLessonsTile(),
          //events
          _buildAddEventsTile(),
          _buildRemoveEventsTile(),
          _buildViewAllEventsTile(),
        ],
      ),
    );
  }
}

void debugAddHolidays() {
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 12, 18),
      end: DateTime.utc(2025, 01, 20),
      name: 'Vacaciones de Navidad'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 01, 06),
      end: DateTime.utc(2024, 01, 07),
      name: 'Reyes Magos'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 01, 01),
      end: DateTime.utc(2024, 01, 01),
      name: 'Año Nuevo'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 02, 14),
      end: DateTime.utc(2024, 02, 14),
      name: 'San Valentin'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 03, 23),
      end: DateTime.utc(2024, 03, 23),
      name: 'Viernes Santo'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 05, 01),
      end: DateTime.utc(2024, 05, 01),
      name: 'Dia del trabajador'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 10, 12),
      end: DateTime.utc(2024, 10, 12),
      name: 'Fiesta Nacional de españa'));
  DatabaseController().putHolidayPeriod(HolidayPeriod(
      start: DateTime.utc(2024, 11, 14),
      end: DateTime.utc(2024, 11, 15),
      name: 'Dia de la Constitución'));
}

void debugAddSubjects() {
  Subject a = Subject(
      name: 'Reinforcement Learning',
      abv: 'ReL',
      teacher: 'Dr Juan Ignacio Vázquez',
      place: "E110",
      color: SubjectColors.sun.name);
  debugPrint(a.toString());

  DatabaseController().putSubject(a);
  DatabaseController().putSubject(
    Subject(
        name: 'Robótica y automatización',
        abv: 'ROBO',
        teacher: 'Ignacio Fidalgo',
        place: "Lab E019",
        color: SubjectColors.grass.name),
  );
  DatabaseController().putSubject(
    Subject(
        name: 'Arquitectura tecnológica para Big Data',
        abv: 'ATB',
        teacher: 'Dr. Mikel Emaldi',
        place: "E110",
        color: SubjectColors.chocolate.name),
  );
  DatabaseController().putSubject(
    Subject(
        name: 'Computación Cloud',
        abv: 'CC',
        teacher: 'Dr. Diego López de Ipiña',
        place: 'E110',
        color: SubjectColors.pink.name),
  );
  DatabaseController().putSubject(
    Subject(
        name: 'Visión por Computador',
        abv: 'Vis',
        teacher: 'Dr. Iker Pastor',
        place: 'E110',
        color: SubjectColors.sky.name),
  );
  DatabaseController().putSubject(Subject(
      name: 'Machine Learning',
      abv: 'ML',
      teacher: 'Dra. Jenny Fajardo',
      place: 'E110',
      color: SubjectColors.apple.name));
}

void debugAddLessons() {
  List<Subject> subjects = DatabaseController().getAllSubjects();
  for (var subject in subjects) {
    _addByName(subject);
  }
}

_addByName(Subject subj) {
  switch (subj.name) {
    case 'Reinforcement Learning':
      Lesson les = Lesson(
          day: 1, startHour: 15, startMinute: 0, endHour: 16, endMinute: 50);
      Lesson les2 = Lesson(
          day: 4, startHour: 17, startMinute: 0, endHour: 18, endMinute: 50);
      les.subject.target = subj;
      les2.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
      break;
    case 'Robótica y automatización':
      Lesson les = Lesson(
          day: 1, startHour: 17, startMinute: 0, endHour: 18, endMinute: 50);
      Lesson les2 = Lesson(
          day: 4, startHour: 19, startMinute: 10, endHour: 21, endMinute: 00);
      les.subject.target = subj;
      les2.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
    case 'Arquitectura tecnológica para Big Data':
      Lesson les = Lesson(
          day: 1, startHour: 19, startMinute: 10, endHour: 21, endMinute: 00);
      Lesson les2 = Lesson(
          day: 3, startHour: 19, startMinute: 10, endHour: 21, endMinute: 00);
      les.subject.target = subj;
      les2.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
    case 'Computación Cloud':
      Lesson les = Lesson(
          day: 2, startHour: 15, startMinute: 00, endHour: 16, endMinute: 00);
      Lesson les2 = Lesson(
          day: 3, startHour: 15, startMinute: 00, endHour: 16, endMinute: 00);
      Lesson les3 = Lesson(
          day: 5, startHour: 15, startMinute: 00, endHour: 16, endMinute: 50);
      les.subject.target = subj;
      les2.subject.target = subj;
      les3.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
      DatabaseController().putLesson(les3);

    case 'Visión por Computador':
      Lesson les = Lesson(
          day: 2, startHour: 16, startMinute: 00, endHour: 17, endMinute: 50);
      Lesson les2 = Lesson(
          day: 4, startHour: 15, startMinute: 00, endHour: 16, endMinute: 50);
      les.subject.target = subj;
      les2.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
    case 'Machine Learning':
       Lesson les = Lesson(
          day: 2, startHour: 18, startMinute: 00, endHour: 18, endMinute: 50);
      Lesson les2 = Lesson(
          day: 3, startHour: 16, startMinute: 00, endHour: 18, endMinute: 50);
      les.subject.target = subj;
      les2.subject.target = subj;
      DatabaseController().putLesson(les);
      DatabaseController().putLesson(les2);
    default:
      debugPrint('[DEBUG][ADDBYNAME]: DEFAULT: Subject Name is: ${subj.name}');
  }
}

void debugAddEvents() {
  Event exam1 = Event(
    name: 'Examen',
    date: DateTime(DateTime.april),
    notes: 'Notas 1',
    type: EventTypes.exam.name,
    status: false,
  );
  exam1.subject.target = DatabaseController().getAllSubjects().first;

  Event exam2 = Event(
      name: 'Entrega Final',
      date: DateTime(2024, 09, 25),
      notes: 'Muerte',
      status: false,
      type: EventTypes.exam.name);
  exam2.subject.target = DatabaseController().getAllSubjects()[1];

  DatabaseController().putEvent(exam1);
  DatabaseController().putEvent(exam2);

  Event homework1 = Event(
    name: 'entrega de mates',
    date: DateTime(DateTime.april),
    notes: 'Notas 3',
    type: EventTypes.homework.name,
    status: false,
  );
  homework1.subject.target = DatabaseController().getAllSubjects()[2];

  DatabaseController().putEvent(homework1);
}
