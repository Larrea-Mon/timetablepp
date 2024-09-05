// ignore_for_file: prefer_const_constructors,unused_import, unnecessary_import

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/subject.dart';
import 'package:timetablepp/Pages/SettingsPages/settings_a_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Events/events_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Holidays/holidays_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Subjects/add_subject_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/weekview_page.dart';
import 'package:timetablepp/objectbox.g.dart';

import 'Subjects/edit_subject_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    AppBar dashboardAppBar = AppBar(
      title: Text('Panel Principal'),
    );

    buildUpcomingCard() {
      return Card(
        margin: const EdgeInsets.all(20.0),
        elevation: 2.0,
        child: ListTile(
          isThreeLine: true,
          title: Text("Próximamente:"),
          subtitle: Text(MainController().getUpcomingEventsText()
              //"0 Tareas atrasadas\n 1 Tareas hoy, 0 mañana\n5 Tareas futuras.\n3 Exámenes futuros",
              ),
        ),
      );
    }

    buildNewSubjectIconButton() {
      return IconButton(
          onPressed: () => {
                MainController().resetCurrentSubject(),
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddSubjectPage(),
                  ),
                ).then((_) => setState(() {}))
              },
          icon: Icon(Icons.add_box));
    }

    buildSubjectsAppbar() {
      return AppBar(
        title: Text("Asignaturas"),
        actions: <Widget>[
          buildNewSubjectIconButton(),
        ],
      );
    }

    buildSubjectsTile(Subject subject) {
      return ListTile(
        onTap: () {
          debugPrint('Soy una Tile y mi Subject es [$subject]');
          MainController().setCurrentSubject(subject);
          Navigator.push(context,
                  MaterialPageRoute(builder: (context) => EditSubjectPage()))
              .then((_) => setState(() {}));
        },
        title: Text(subject.name.toString()),
        subtitle: Text(
          '${subject.place} - ${subject.teacher}',
        ),
      );
    }

    buildSubjectsRow(Subject subject) {
      return Row(
        children: [
          SizedBox(
            height: 72,
            width: 30,
            child: ColoredBox(
              color: MainController().subjectColorsMap[subject.color]!,
            ),
          ),
          //Container(height: 88, width: 50, color: Colors.green,),
          Expanded(
            child: buildSubjectsTile(subject),
          ),
        ],
      );
    }
    

    Drawer buildMyDrawer() {
      return Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Text('Timetable++'),
            ),
            Divider(
              color: Colors.grey,
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Principal'),
              onTap: (){

                /*Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DashboardPage(),
                  ),
                );*/
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.calendar_today),
              title: Text('Semanal'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WeekViewPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.school_outlined),
              title: Text('Exámenes y Deberes'),
              onTap: () {

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EventsPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.flight),
              title: Text('Vacaciones'),
              onTap: () {

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HolidaysPage(),
                  ),
                );
              },
            ),
            Divider(color: Colors.grey,),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Opciones'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsPage(),
                  ),
                );
              },
            ),
            
          ],
        ),
      );
    }

    buildSubjectsCardNew() {
      var subjs = DatabaseController().getAllSubjects();

      Card subjectsCard = Card(
        margin: const EdgeInsets.all(20.0),
        elevation: 2.0,
        child: Scaffold(
          appBar: buildSubjectsAppbar(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                for (int i = 0; i < subjs.length; i++)
                  buildSubjectsRow(subjs[i]),
                //Divider(height: 1,),
              ],
            ),
          ),
        ),
      );
      return subjectsCard;
    }

    return Scaffold(
      drawer: buildMyDrawer(),
      appBar: dashboardAppBar,
      body: Column(
        children: [
          buildUpcomingCard(),
          Expanded(
            child: buildSubjectsCardNew(),
          ),
        ],
      ),
    );
  }
}
