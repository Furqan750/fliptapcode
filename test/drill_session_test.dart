import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/loops_bug_drill.dart';
import 'package:fliptapcode/data/loops_drag_drill.dart';
import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/data/loops_order_drill.dart';
import 'package:fliptapcode/services/drill_session.dart';

void main() {
  /// Answers the current step and moves on.
  void play(DrillSession s, bool correct) {
    s.submitAnswer(correct);
    s.moveToNext();
  }

  group('DrillSession', () {
    test('starts with 3 hearts, step 0 and no progress', () {
      final s = DrillSession(loopsFlipDrill);
      expect(s.hearts, 3);
      expect(s.stepIndex, 0);
      expect(s.progress, 0.0);
      expect(s.isOver, isFalse);
    });

    test('four right answers pass with all hearts', () {
      final s = DrillSession(loopsFlipDrill);
      for (var i = 0; i < 4; i++) {
        play(s, true);
      }
      expect(s.isFinished, isTrue);
      expect(s.passed, isTrue);
      expect(s.correctCount, 4);
      expect(s.hearts, 3);
      expect(s.progress, 1.0);
    });

    test('a wrong answer costs a heart and the drill goes on', () {
      final s = DrillSession(loopsFlipDrill);
      s.submitAnswer(false);
      expect(s.hearts, 2);
      expect(s.wrongCount, 1);
      expect(s.isOver, isFalse);
      s.moveToNext();
      expect(s.stepIndex, 1);
    });

    test('can still pass with a mistake if a heart is left', () {
      final s = DrillSession(loopsFlipDrill);
      play(s, false);
      play(s, true);
      play(s, true);
      play(s, true);
      expect(s.passed, isTrue);
      expect(s.hearts, 2);
    });

    test('three wrong answers fail by hearts', () {
      final s = DrillSession(loopsFlipDrill);
      play(s, false);
      play(s, false);
      s.submitAnswer(false);
      expect(s.isFailedByHearts, isTrue);
      expect(s.isOver, isTrue);
      expect(s.passed, isFalse);
      s.moveToNext(); // must not move on after failing
      expect(s.stepIndex, 2);
    });

    test('a second answer for the same step is ignored', () {
      final s = DrillSession(loopsFlipDrill);
      s.submitAnswer(false);
      s.submitAnswer(false);
      s.submitAnswer(true);
      expect(s.wrongCount, 1);
      expect(s.correctCount, 0);
      expect(s.hearts, 2);
      expect(s.records.length, 1);
    });

    test('moveToNext does nothing before an answer', () {
      final s = DrillSession(loopsFlipDrill);
      s.moveToNext();
      expect(s.stepIndex, 0);
    });

    test('progress grows with every answered step', () {
      final s = DrillSession(loopsFlipDrill);
      s.submitAnswer(true);
      expect(s.progress, 0.25);
      s.moveToNext();
      expect(s.progress, 0.25);
      s.submitAnswer(true);
      expect(s.progress, 0.5);
    });

    test('records keep the skill and result of each step', () {
      final s = DrillSession(loopsFlipDrill);
      play(s, true);
      play(s, false);
      expect(s.records[0].skill, 'Loop condition');
      expect(s.records[0].correct, isTrue);
      expect(s.records[1].skill, 'Loop variable update');
      expect(s.records[1].correct, isFalse);
    });

    test('time out fails the drill', () {
      final s = DrillSession(loopsFlipDrill);
      play(s, true);
      s.markTimedOut();
      expect(s.timedOut, isTrue);
      expect(s.isOver, isTrue);
      expect(s.passed, isFalse);
    });
  });

  group('answer checks', () {
    test('checkFlip', () {
      final step = loopsFlipDrill.steps[0]; // True
      expect(checkFlip(step, 0), isTrue);
      expect(checkFlip(step, 1), isFalse);
    });

    test('checkDrag', () {
      final step = loopsDragDrill.steps[0]; // cell 3
      expect(checkDrag(step, 3), isTrue);
      expect(checkDrag(step, 2), isFalse);
    });

    test('checkOrder', () {
      final step = loopsOrderDrill.steps[0]; // [2, 0, 3, 1]
      expect(checkOrder(step, [2, 0, 3, 1]), isTrue);
      expect(checkOrder(step, [0, 1, 2, 3]), isFalse);
      expect(checkOrder(step, [2, 0, 3]), isFalse); // too short
    });

    test('checkBug', () {
      final step = loopsBugDrill.steps[0]; // line 3
      expect(checkBug(step, 3), isTrue);
      expect(checkBug(step, 2), isFalse);
    });
  });
}
