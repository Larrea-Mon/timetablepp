// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/events_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Pages/TimetablePages/Events/add_events_page.dart';
import 'package:timetablepp/Pages/TimetablePages/Events/edit_events_page.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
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
            // ignore: unnecessary_string_interpolations
            title: Text('${myExam.name}'),
            isThreeLine: true,
            subtitle: Text(
                '${myExam.date.year}/${myExam.date.month}/${myExam.date.day}\n' +
                    '${myExam.notes}'),
            enabled: !myExam.status,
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
            title: Text('${myHomework.name}'),
            subtitle: Text(
                '${myHomework.date.year}/${myHomework.date.month}/${myHomework.date.day}\n' +
                    '${myHomework.notes}'),
            enabled: !myHomework.status,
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
              icon: Icon(Icons.school_outlined), label: 'Exams'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Homework'),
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
      appBar: _buildEventsAppBar(),
      body: _buildSwitcherScaffold(),
    );
  }
}
