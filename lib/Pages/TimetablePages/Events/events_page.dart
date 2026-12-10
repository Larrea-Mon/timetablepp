// ignore_for_file: prefer_const_constructors, unnecessary_string_interpolations, prefer_adjacent_string_concatenation

import 'package:material_ui/material_ui.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/events_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Pages/SettingsPages/settings_a_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Events/add_events_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Events/edit_events_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Holidays/holidays_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/weekview_page.dart';
import 'package:timetablepp/Pages/TimetablePages/dashboard_page.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {

      Drawer _buildMyDrawer() {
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
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DashboardPage(),
                  ),
                );
                //Navigator.of(context).pop();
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
                /*Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EventsPage(),
                  ),
                );*/
                Navigator.of(context).pop();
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
  int currentPageIndex = 0;
  AppBar _buildEventsAppBar() {
    return AppBar(
      title: Text('Tareas y Exámenes'),
      actions: [
        IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEventsPage(),
                ),
              ).then((_) async {
                setState(() {});
              });
            },
            icon: Icon(Icons.add_box))
      ],
    );
  }

  Scaffold _buildMyExamsScaffold() {
    List<Event> exams = EventsController().getAllEventsType(EventTypes.exam);
    return Scaffold(
      body: ListView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: false,
        itemCount: exams.length,
        itemBuilder: (context, index) {
          Event myExam = exams[index];

          return ListTile(
            leading: Icon(
              Icons.circle,
              size: 30,
              color: MainController()
                  .getColorFromName(myExam.subject.target!.color),
            ),
            title: Text(
              myExam.name,
              style: myExam.status
                  ? TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            isThreeLine: true,
            subtitle: Text(
                '${myExam.date.year}/${myExam.date.month}/${myExam.date.day}\n' +
                    '${myExam.notes}'),
            // Completed events are dimmed but stay tappable so they can be edited.
            textColor:
                myExam.status ? Theme.of(context).disabledColor : null,
            trailing: Checkbox(
              value: myExam.status,
              onChanged: (value) {
                myExam.status = value!;
                DatabaseController().putEvent(myExam);
                setState(() {});
              },
            ),
            onTap: () async {
              EventsController().setCurrentEvent(myExam);
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditEventsPage(),
                ),
              ).then((_) => setState(() {}));
            },
          );
        },
      ),
    );
  }

  Scaffold _buildMyHomeworkScaffold() {
    List<Event> homeworks =
        EventsController().getAllEventsType(EventTypes.homework);
    return Scaffold(
      body: ListView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: false,
        itemCount: homeworks.length,
        itemBuilder: (context, index) {
          Event myHomework = homeworks[index];

          return ListTile(
            leading: Icon(
              Icons.circle,
              size: 30,
              color: MainController()
                  .getColorFromName(myHomework.subject.target!.color),
            ),
            title: Text(
              myHomework.name,
              style: myHomework.status
                  ? TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            subtitle: Text(
                '${myHomework.date.year}/${myHomework.date.month}/${myHomework.date.day}\n' +
                    '${myHomework.notes}'),
            // Completed events are dimmed but stay tappable so they can be edited.
            textColor:
                myHomework.status ? Theme.of(context).disabledColor : null,
            trailing: Checkbox(
              value: myHomework.status,
              onChanged: (value) {
                myHomework.status = value!;
                DatabaseController().putEvent(myHomework);
                setState(() {});
              },
            ),
            onTap: () async {
              EventsController().setCurrentEvent(myHomework);
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditEventsPage(),
                ),
              ).then((_) => setState(() {}));
            },
          );
        },
      ),
    );
  }

  _buildSwitcherScaffold() {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        //indicatorColor: Colors.amber,
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(
              icon: Icon(Icons.school_outlined), label: 'Exámenes'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Deberes'),
        ],
      ),
      body: <Widget>[
        _buildMyExamsScaffold(),
        _buildMyHomeworkScaffold()
      ][currentPageIndex],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildMyDrawer(),
      appBar: _buildEventsAppBar(),
      body: _buildSwitcherScaffold(),
    );
  }
}
