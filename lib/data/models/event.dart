import 'package:objectbox/objectbox.dart';

import 'subject.dart';

/// Stored in the database by [name], so values must never be renamed.
enum EventType { exam, homework }

/// A one-off exam or homework deadline for a [subject].
@Entity()
class Event {
  Event({
    this.id = 0,
    required this.name,
    required this.date,
    this.notes = '',
    this.completed = false,
    this.type = EventType.exam,
  });

  @Id()
  int id;

  String name;
  String notes;
  bool completed;

  @Property(type: PropertyType.date)
  DateTime date;

  @Transient()
  EventType type;

  /// Database representation of [type].
  String get dbType => type.name;
  set dbType(String value) =>
      type = EventType.values.asNameMap()[value] ?? EventType.exam;

  final subject = ToOne<Subject>();
}
