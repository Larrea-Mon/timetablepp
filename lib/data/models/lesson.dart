import 'package:objectbox/objectbox.dart';

import 'subject.dart';

/// A recurring weekly class of a [subject].
@Entity()
class Lesson {
  Lesson({
    this.id = 0,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
  });

  @Id()
  int id;

  /// 1 = Monday ... 7 = Sunday, matching [DateTime.weekday].
  int weekday;

  /// Start and end as minutes since midnight.
  int startMinute;
  int endMinute;

  final subject = ToOne<Subject>();

  int get durationMinutes => endMinute - startMinute;
}
