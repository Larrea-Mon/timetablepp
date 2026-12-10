import 'package:objectbox/objectbox.dart';
import 'package:timetablepp/Models/subject.dart';

//The event class corresponds to one-time events. They can have an associated subject, or they can be standalone
//TODO notifs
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

  EventStatus getStatus() =>
      status ? EventStatus.completed : EventStatus.uncompleted;

  void setStatus(EventStatus status) {
    this.status = status == EventStatus.completed;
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
