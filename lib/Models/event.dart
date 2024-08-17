import 'package:flutter/material.dart';
import 'package:objectbox/objectbox.dart';
import 'package:timetablepp/Models/subject.dart';

//The event class corresponds to one-time events. They can have an associated subject, or they can be standalone
//TODO notifs
//@Sync()
@Entity()
class Event {
  @Id()
  int id = 0;
  String name;
  String notes;
  //FALSE = NO ESTÁ HECHO, TRUE = ESTÁ HECHO
  bool status = false;
  String type;
  @Property(type: PropertyType.date)
  DateTime date;
  final subject = ToOne<Subject>();

  Event(
      {required this.name,
      required this.date,
      required this.notes,
      required this.status,
      required this.type});

  @override
  String toString() {
    return '[Event]: id: $id, name: $name, date: $date, status: $status ,type: $type, subject: ${subject.target?.name}. \n notes: $notes';
  }

  EventStatus getStatus() {
    switch (status) {
      case true:
        return EventStatus.completed;
      case false:
        return EventStatus.uncompleted;
      default:
        debugPrint(
            '[Event getstatus]: not True or False. How did this happen?');
        return EventStatus.uncompleted;
    }
  }

  void setStatus(EventStatus status) {
    switch (status) {
      case EventStatus.completed:
        this.status = true;
        break;
      case EventStatus.uncompleted:
        this.status = false;
        break;
      default:
        debugPrint(
            '[Event setStatus($EventStatus)]: not uncompleted or completed.');
        this.status = false;
    }
  }

  setType(EventTypes type) {
    this.type = type.name;
  }

  EventTypes getType() {
    if (type == EventTypes.exam.name) {
      return EventTypes.exam;
    } else if (type == EventTypes.homework.name) {
      return EventTypes.homework;
    } else {
      return EventTypes.other;
    }
  }
}

enum EventTypes { exam, homework, other }

enum EventStatus { completed, uncompleted }
