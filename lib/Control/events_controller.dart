// ignore_for_file: prefer_const_constructors, unused_import, unused_element

import 'package:material_ui/material_ui.dart';
import 'package:time_planner/time_planner.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Models/lesson.dart';
import 'package:timetablepp/Models/subject.dart';
import 'package:timetablepp/Pages/TimetablePages/Weekview_and_Lessons/edit_lesson_page.dart';

class EventsController {
  EventsController._privateConstructor();

  static final EventsController _instance =
      EventsController._privateConstructor();
  factory EventsController() {
    return _instance;
  }

  late Event _currentEvent;

  Event getCurrentEvent() {
    return _currentEvent;
  }
   deleteCurrentEvent() {
    DatabaseController().removeEvent(_currentEvent.id);
   }

  void setCurrentEvent(Event currentEvent) {
    _currentEvent = currentEvent;
  }

  void saveEvent(Event event) {
    DatabaseController().putEvent(event);
  }

  List<Event> getAllEventsType(EventTypes eventType) {
    List<Event> result = DatabaseController().getAllEventsType(eventType);
    result.sort((Event a, Event b) => a.date.compareTo(b.date));

    return result;
  }
}
