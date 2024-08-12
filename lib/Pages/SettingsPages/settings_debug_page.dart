// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Models/holidayperiod.dart';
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

      /*actions: <Widget>[
    PopupMenuButton(itemBuilder: itemBuilder)
  ],*/
    );
  }

  ListTile _buildAddHolidaysTile() {
    return ListTile(
      title: Text('Añade Vacaciones'),
      //subtitle: Text('TODO Light'),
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
      //subtitle: Text('TODO Light'),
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
      //subtitle: Text('TODO Light'),
      enabled: true,
      onTap: () {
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
      //subtitle: Text('TODO Light'),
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
      //subtitle: Text('TODO Light'),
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
      //subtitle: Text('TODO Light'),
      enabled: true,
      onTap: () {
        int i = DatabaseController().removeAllEvents();

        Fluttertoast.showToast(
          msg: 'Eliminadas $i eventos',
        );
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
      name: 'Calculo I',
      abv: 'CAL',
      teacher: 'Profe 1',
      place: "E301",
      color: SubjectColors.river.name);
  debugPrint(a.toString());

  DatabaseController().putSubject(a);
  DatabaseController().putSubject(Subject(
      name: 'Estadistica ',
      abv: 'STA',
      teacher: 'Profe 2',
      place: "E302",
      color: SubjectColors.grass.name));
  DatabaseController().putSubject(Subject(
      name: 'Programacion I',
      abv: 'PRO',
      teacher: 'Profe 3',
      place: "E126",
      color: SubjectColors.forest.name));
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
    type:  EventTypes.homework.name,
    status: false,
  );

  DatabaseController().putEvent(homework1);

}
