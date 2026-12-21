import 'drill.dart';
import 'lesson.dart';

/// A group of four drills about one subject.
class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.description,
    required this.drills,
    this.lesson,
    this.shortLabel,
  });

  /// Short unique id, e.g. "loops".
  final String id;

  /// Name shown on the Home card.
  final String title;

  /// One line under the name on the Home card.
  final String description;

  /// The four drills (one per drill type).
  final List<Drill> drills;

  /// The lesson shown before the drills. null = not written yet ("Soon").
  final Lesson? lesson;

  /// A short name for the radar chart, e.g. "Loops". null = use the title.
  final String? shortLabel;

  String get label => shortLabel ?? title;
}
