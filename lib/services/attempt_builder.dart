import '../models/attempt_record.dart';
import 'drill_session.dart';
import 'progress_stats.dart';

/// Turns a finished [DrillSession] into the record that is saved.
/// Plain Dart, so it can be tested without any screen.
AttemptRecord buildAttempt(DrillSession session, int seconds, DateTime now) {
  return AttemptRecord(
    drillId: session.drill.id,
    topicId: session.drill.topicId,
    passed: session.passed,
    correct: session.correctCount,
    wrong: session.wrongCount,
    seconds: seconds,
    xp: xpFor(session.passed, session.wrongCount),
    createdAt: now,
    steps: [
      for (final r in session.records)
        StepResult(skill: r.skill, correct: r.correct),
    ],
  );
}
