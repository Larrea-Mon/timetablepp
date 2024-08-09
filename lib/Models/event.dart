import 'package:objectbox/objectbox.dart';

//The event class corresponds to one-time events. They can have an associated subject, or they can be standalone
//TODO notifs
@Entity()
class Event {
  @Id()
  int id = 0;
  String name;
  String notes;
  String type;
  @Property(type: PropertyType.date)
  DateTime date;

  Event(
      {required this.name,
      required this.date,
      required this.notes,
      required this.type});
  @override
  String toString() {
    return '[Event]: id: $id, name: $name, date: $date, type: $type. \n notes: $notes';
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
