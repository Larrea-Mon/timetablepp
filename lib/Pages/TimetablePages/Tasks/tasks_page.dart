// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/event.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  int currentPageIndex = 0;
  AppBar _buildTasksAppBar() {
    return AppBar(
      title: Text('Tareas y Exámenes'),
    );
  }

  Scaffold _buildMyExamsScaffold() {
    List<Event> exams = DatabaseController().getAllEventsType(EventTypes.exam);
    return Scaffold(
      body: ListView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: false,
        itemCount: exams.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('exams[name & index]: ${exams[index].name}'),
            subtitle: Text('exams[date]:${exams[index].date.toString()}'),
            onTap: () async {
              todoButton();
            },
          );
        },
      ),
    );
  }

  Scaffold _buildMyHomeworkScaffold() {
    List<Event> homeworks =
        DatabaseController().getAllEventsType(EventTypes.homework);
    return Scaffold(
      body: ListView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: false,
        itemCount: homeworks.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('exams[name & index]: ${homeworks[index].name}'),
            subtitle: Text('exams[date]:${homeworks[index].date.toString()}'),
            onTap: () async {
              todoButton();
            },
          );
        },
      ),
    );
  }

  _buildSwitcherScaffold(){
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index){
          setState(() {
            currentPageIndex = index;
          });
        },
        //indicatorColor: Colors.amber,
        selectedIndex: currentPageIndex,
        destinations: <Widget>[
          NavigationDestination(icon: Icon(Icons.heat_pump), label: 'Exams'),
          NavigationDestination(icon: Icon(Icons.book), label: 'Homework'),
        ],
      ),
      body: <Widget>[_buildMyExamsScaffold(),_buildMyHomeworkScaffold()][currentPageIndex],
    );

      
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildTasksAppBar(),
      body: _buildSwitcherScaffold(),
    );
  }
}
