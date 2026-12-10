import 'package:objectbox/objectbox.dart';

/// A named period without lessons (both [start] and [end] are inclusive).
@Entity()
class Holiday {
  Holiday({
    this.id = 0,
    required this.name,
    required this.start,
    required this.end,
  });

  @Id()
  int id;

  String name;

  @Property(type: PropertyType.date)
  DateTime start;

  @Property(type: PropertyType.date)
  DateTime end;
}
