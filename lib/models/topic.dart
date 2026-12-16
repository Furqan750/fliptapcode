import 'drill.dart';

/// A group of four drills about one subject.
class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.description,
    required this.drills,
  });

  /// Short unique id, e.g. "loops".
  final String id;

  /// Name shown on the Home card.
  final String title;

  /// One line under the name on the Home card.
  final String description;

  /// The four drills (one per drill type).
  final List<Drill> drills;
}
