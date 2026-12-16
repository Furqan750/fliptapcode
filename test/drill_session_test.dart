import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/services/drill_session.dart';

void main() {
  // The right answers for the four steps: True, True, False, False.
  const rightAnswers = [0, 0, 1, 1];

  /// Answers the current step and moves on.
  void play(DrillSession s, int choice) {
    s.answer(choice);
    s.next();
  }

  test('drill data matches the hand trace', () {
    final answers = loopsFlipDrill.steps.map((s) => s.correctIndex).toList();
    expect(answers, rightAnswers);
  });

  test('all correct answers pass with no heart lost', () {
    final s = DrillSession(loopsFlipDrill);
    for (final a in rightAnswers) {
      expect(s.answer(a), isTrue);
      s.next();
    }
    expect(s.status, DrillStatus.passed);
    expect(s.correctCount, 4);
    expect(s.hearts, 3);
    expect(s.progress, 1.0);
  });

  test('a wrong answer costs one heart and the drill goes on', () {
    final s = DrillSession(loopsFlipDrill);
    expect(s.answer(1), isFalse); // step 1 is True
    expect(s.hearts, 2);
    expect(s.wrongCount, 1);
    expect(s.isOver, isFalse);
    s.next();
    expect(s.stepIndex, 1);
    expect(s.lastWasCorrect, isNull);
  });

  test('three wrong answers fail the drill (no hearts)', () {
    final s = DrillSession(loopsFlipDrill);
    play(s, 1);
    play(s, 1);
    s.answer(0); // third mistake
    expect(s.hearts, 0);
    expect(s.status, DrillStatus.failed);
    expect(s.failReason, FailReason.noHearts);
  });

  test('can still pass with mistakes if a heart is left', () {
    final s = DrillSession(loopsFlipDrill);
    play(s, 1); // wrong
    play(s, 0);
    play(s, 1);
    s.answer(1);
    expect(s.status, DrillStatus.passed);
    expect(s.hearts, 2);
  });

  test('extra taps after an answer are ignored', () {
    final s = DrillSession(loopsFlipDrill);
    s.answer(1); // wrong
    expect(s.answer(1), isFalse);
    expect(s.answer(0), isFalse);
    expect(s.wrongCount, 1);
    expect(s.hearts, 2);
    expect(s.correctCount, 0);
  });

  test('next does nothing before the step is answered', () {
    final s = DrillSession(loopsFlipDrill);
    s.next();
    expect(s.stepIndex, 0);
  });

  test('timer counts down and fails at 0 seconds', () {
    final s = DrillSession(loopsFlipDrill);
    for (var i = 0; i < 44; i++) {
      s.tick();
    }
    expect(s.secondsLeft, 1);
    expect(s.isOver, isFalse);
    s.tick();
    expect(s.secondsLeft, 0);
    expect(s.status, DrillStatus.failed);
    expect(s.failReason, FailReason.timeUp);
    expect(s.secondsUsed, 45);
    expect(s.answer(0), isFalse); // too late
  });

  test('timer is paused while the feedback panel is showing', () {
    final s = DrillSession(loopsFlipDrill);
    s.tick();
    s.answer(0);
    expect(s.tick(), isFalse);
    expect(s.secondsLeft, 44);
    s.next();
    expect(s.tick(), isTrue);
    expect(s.secondsLeft, 43);
  });
}
