import '../models/drill.dart';
import '../models/drill_step.dart';

/// Where a drill is right now.
enum DrillStatus { inProgress, passed, failed }

/// Why a drill was failed (none while it is not failed).
enum FailReason { none, noHearts, timeUp }

/// The rules of one drill attempt: hearts, score, current step and clock.
/// Plain Dart (no widgets) so it is easy to unit test.
class DrillSession {
  DrillSession(this.drill, {this.totalSeconds = 45, this.maxHearts = 3})
    : hearts = maxHearts,
      secondsLeft = totalSeconds;

  final Drill drill;
  final int totalSeconds;
  final int maxHearts;

  int hearts;
  int secondsLeft;
  int stepIndex = 0;
  int correctCount = 0;
  int wrongCount = 0;

  /// True after the current step was answered, until [next] is called.
  bool answered = false;

  /// Result of the last answer (null before the first answer of a step).
  bool? lastWasCorrect;

  DrillStatus status = DrillStatus.inProgress;
  FailReason failReason = FailReason.none;

  DrillStep get currentStep => drill.steps[stepIndex];
  bool get isLastStep => stepIndex == drill.steps.length - 1;
  bool get isOver => status != DrillStatus.inProgress;
  bool get canAnswer => !isOver && !answered;
  int get secondsUsed => totalSeconds - secondsLeft;

  /// 0.0 to 1.0, for the progress bar.
  double get progress {
    final done = stepIndex + (answered ? 1 : 0);
    return done / drill.steps.length;
  }

  /// Checks the student's choice. Returns true if it was right.
  /// Extra taps after the first answer are ignored (return false).
  bool answer(int choiceIndex) {
    if (!canAnswer) return false;
    answered = true;
    final correct = choiceIndex == currentStep.correctIndex;
    lastWasCorrect = correct;

    if (correct) {
      correctCount++;
    } else {
      wrongCount++;
      hearts--;
    }

    if (hearts == 0) {
      status = DrillStatus.failed;
      failReason = FailReason.noHearts;
    } else if (isLastStep) {
      status = DrillStatus.passed;
    }
    return correct;
  }

  /// Moves to the next step. Does nothing before an answer or when over.
  void next() {
    if (!answered || isOver) return;
    stepIndex++;
    answered = false;
    lastWasCorrect = null;
  }

  /// Called once per second. Returns false if the clock is paused
  /// (feedback panel showing) or the drill is already over.
  bool tick() {
    if (!canAnswer) return false;
    secondsLeft--;
    if (secondsLeft <= 0) {
      secondsLeft = 0;
      status = DrillStatus.failed;
      failReason = FailReason.timeUp;
    }
    return true;
  }
}
