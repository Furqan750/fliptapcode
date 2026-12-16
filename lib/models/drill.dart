import 'drill_step.dart';
import 'drill_type.dart';

/// One short drill (about 45 seconds) made of a few steps.
class Drill {
  const Drill({
    required this.id,
    required this.topicId,
    required this.type,
    required this.title,
    required this.codeLines,
    required this.steps,
  });

  /// Unique id, also used later as the key in the database, e.g. "loops_flip".
  final String id;

  /// Which topic this drill belongs to (matches [Topic.id]).
  final String topicId;

  /// Flip, drag, order or bug. Decides which drill widget is shown.
  final DrillType type;

  /// Name shown on the topic path.
  final String title;

  /// The code the student is tracing, one string per line.
  final List<String> codeLines;

  /// The questions, asked one after another.
  final List<DrillStep> steps;
}
