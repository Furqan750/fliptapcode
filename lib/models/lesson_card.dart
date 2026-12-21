import 'trace_step.dart';

/// One page of a lesson: a short explanation plus code the student can step through.
class LessonCard {
  const LessonCard({
    required this.title,
    required this.text,
    required this.codeLines,
    this.trace = const [],
  });

  /// Heading of the card, e.g. "What is a loop?".
  final String title;

  /// 2-3 short sentences that explain the idea.
  final String text;

  /// The example code, one string per line.
  final List<String> codeLines;

  /// The steps of running the code. May be empty (then only the code is shown).
  final List<TraceStep> trace;
}
