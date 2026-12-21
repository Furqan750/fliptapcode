import 'drill_step.dart';
import 'drill_type.dart';

/// One short drill made of a few steps.
class Drill {
  const Drill({
    required this.id,
    required this.topicId,
    required this.type,
    required this.title,
    required this.codeLines,
    required this.steps,
    this.timeLimitSeconds = 45,
    this.comingSoon = false,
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
  /// A step can show its own code instead (see DrillStep.codeLines).
  final List<String> codeLines;

  /// The questions, asked one after another.
  final List<DrillStep> steps;

  /// How many seconds the student has for the whole drill.
  final int timeLimitSeconds;

  /// True for drills that are not written yet; they show a "Coming soon" page.
  final bool comingSoon;
}
