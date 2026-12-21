/// How one step of a drill went (used for the "weakest skills" list).
class StepResult {
  const StepResult({required this.skill, required this.correct});

  /// Skill tag of the step, e.g. "Loop condition".
  final String skill;

  /// True if the student answered the step correctly.
  final bool correct;
}

/// One finished drill attempt, as it is saved on the phone.
class AttemptRecord {
  const AttemptRecord({
    required this.drillId,
    required this.topicId,
    required this.passed,
    required this.correct,
    required this.wrong,
    required this.seconds,
    required this.xp,
    required this.createdAt,
    this.steps = const [],
  });

  /// Which drill was played, e.g. "loops_flip".
  final String drillId;

  /// Which topic the drill belongs to, e.g. "loops".
  final String topicId;

  /// True if the drill was passed (finished with hearts left).
  final bool passed;

  /// How many steps were answered correctly.
  final int correct;

  /// How many steps were answered wrongly.
  final int wrong;

  /// How many seconds the attempt took.
  final int seconds;

  /// XP earned: 10 for a pass, +5 for a pass with no mistakes, else 0.
  final int xp;

  /// When the attempt ended (local time).
  final DateTime createdAt;

  /// The result of every answered step, in order.
  final List<StepResult> steps;
}
