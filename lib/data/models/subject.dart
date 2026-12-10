import 'dart:ui' show Color;

import 'package:objectbox/objectbox.dart';

/// The fixed palette subjects can use. Stored in the database by [name], so
/// values can be reordered safely, but never renamed.
enum SubjectColor {
  sky(Color(0xFF90CAF9)),
  river(Color(0xFF1976D2)),
  grass(Color(0xFFA5D6A7)),
  forest(Color(0xFF388E3C)),
  sun(Color(0xFFFDD835)),
  orange(Color(0xFFFB8C00)),
  pink(Color(0xFFF06292)),
  apple(Color(0xFFE53935)),
  lila(Color(0xFFAB47BC)),
  purple(Color(0xFF8E24AA)),
  chocolate(Color(0xFF8D6E63)),
  wood(Color(0xFF5D4037));

  const SubjectColor(this.color);

  final Color color;

  /// Black or white, whichever is more readable on top of [color]. Uses the
  /// same threshold as Flutter's `ThemeData.estimateBrightnessForColor`.
  Color get onColor {
    final double l = color.computeLuminance();
    return (l + 0.05) * (l + 0.05) > 0.15
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }
}

@Entity()
class Subject {
  Subject({
    this.id = 0,
    required this.name,
    this.abbreviation = '',
    this.teacher = '',
    this.place = '',
    this.color = SubjectColor.sky,
  });

  @Id()
  int id;

  String name;

  /// Short label shown in the week view (at most 4 characters in the form).
  String abbreviation;

  String teacher;
  String place;

  @Transient()
  SubjectColor color;

  /// Database representation of [color].
  String get dbColor => color.name;
  set dbColor(String value) =>
      color = SubjectColor.values.asNameMap()[value] ?? SubjectColor.sky;
}
