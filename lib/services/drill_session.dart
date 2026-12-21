import '../models/drill.dart';
import '../models/drill_step.dart';

// ---------------------------------------------------------------------------
// Answer checking. Pure functions: same input, same output, no widgets.
// ---------------------------------------------------------------------------

/// Flip: [chosenIndex] is the index of the face the student picked.
bool checkFlip(DrillStep step, int chosenIndex) {
  return chosenIndex == step.correctIndex;
}

/// Drag: [droppedIndex] is the array cell the marker was dropped on.
bool checkDrag(DrillStep step, int droppedIndex) {
  return droppedIndex == step.correctIndex;
}

/// Order: [userOrder] holds option indexes in the order the student chose.
bool checkOrder(DrillStep step, List<int> userOrder) {
  if (userOrder.length != step.correctOrder.length) return false;
  for (var i = 0; i < userOrder.length; i++) {
    if (userOrder[i] != step.correctOrder[i]) return false;
  }
  return true;
}

/// Bug: [tappedLine] is the 0-based index of the code line that was tapped.
bool checkBug(DrillStep step, int tappedLine) {
  return tappedLine == step.correctIndex;
}

// ---------------------------------------------------------------------------
// The rules of one attempt.
// ---------------------------------------------------------------------------

/// What happened on one step; used later for the "weakest skills" list.
class StepRecord {
  const StepRecord({required this.skill, required this.correct});

  final String skill;
  final bool correct;
}

/// Hearts, score and current step of one drill attempt.
/// Plain Dart (no widgets) so it is easy to unit test. The countdown clock
/// lives in the screen, which calls [markTimedOut] when it reaches 0.
class DrillSession {
  DrillSession(this.drill, {this.maxHearts = 3}) : hearts = maxHearts;

  final Drill drill;
  final int maxHearts;

  int hearts;
  int stepIndex = 0;
  int correctCount = 0;
  int wrongCount = 0;

  /// One record per answered step, in order.
  final List<StepRecord> records = [];

  /// True after the current step was answered, until [moveToNext].
  bool answered = false;

  /// True when the clock ran out.
  bool timedOut = false;

  DrillStep get currentStep => drill.steps[stepIndex];

  /// All steps were answered and continued.
  bool get isFinished => stepIndex >= drill.steps.length;

  bool get isFailedByHearts => hearts <= 0;

  /// The attempt cannot go on (finished, no hearts or no time).
  bool get isOver => isFinished || isFailedByHearts || timedOut;

  /// Passed = finished with hearts left (and in time).
  bool get passed => isFinished && hearts > 0 && !timedOut;

  /// 0.0 to 1.0, for the progress bar.
  double get progress {
    final done = isFinished
        ? drill.steps.length
        : stepIndex + (answered ? 1 : 0);
    return done / drill.steps.length;
  }

  /// Records the result of the current step. Extra calls are ignored.
  void submitAnswer(bool correct) {
    if (answered || isOver) return;
    answered = true;
    records.add(StepRecord(skill: currentStep.skill, correct: correct));
    if (correct) {
      correctCount++;
    } else {
      wrongCount++;
      hearts--;
    }
  }

  /// Goes to the next step. Does nothing before an answer or when failed.
  void moveToNext() {
    if (!answered || isFailedByHearts || timedOut) return;
    stepIndex++;
    answered = false;
  }

  /// The screen calls this when the countdown reaches 0.
  void markTimedOut() {
    timedOut = true;
  }
}
