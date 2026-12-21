import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/pointers_drag_drill.dart';
import 'package:fliptapcode/data/pointers_flip_drill.dart';
import 'package:fliptapcode/data/pointers_lesson.dart';

void main() {
  test('the pointers topic has its lesson and four real drills', () {
    final topic = appTopics.firstWhere((t) => t.id == 'pointers');
    expect(topic.lesson, same(pointersLesson));
    expect(topic.drills.length, 4);
    expect(topic.drills.every((d) => !d.comingSoon), isTrue);
    expect(topic.drills.every((d) => d.topicId == 'pointers'), isTrue);
  });

  group('pointers lesson', () {
    test('has id, topic and 4 cards', () {
      expect(pointersLesson.id, 'pointers_lesson');
      expect(pointersLesson.topicId, 'pointers');
      expect(pointersLesson.cards.length, 4);
    });

    test('every card has a title, text and code', () {
      for (final card in pointersLesson.cards) {
        expect(card.title.trim(), isNotEmpty);
        expect(card.text.trim(), isNotEmpty);
        expect(card.codeLines, isNotEmpty);
      }
    });

    test('every trace line is a valid line of its card', () {
      for (final card in pointersLesson.cards) {
        for (final step in card.trace) {
          expect(step.line, inInclusiveRange(0, card.codeLines.length - 1));
          expect(step.note.trim(), isNotEmpty);
          expect(step.variables, isNotEmpty);
        }
      }
    });

    test('traces have the expected lengths', () {
      final lengths = pointersLesson.cards.map((c) => c.trace.length).toList();
      expect(lengths, [4, 10, 6, 4]);
    });
  });

  // The drill data is also checked by drill_data_test.dart. These two tests
  // recompute the answers in plain Dart to double-check the hand trace.
  test('flip answers match a real run of the code', () {
    const a = [4, 6, 1, 8, 3];
    // starting p and the change from each statement in the questions
    const starts = [0, 2, 1, 4];
    const changes = [2, -1, 3, 1];
    const wantedValues = [1, 4, 3, null]; // step 4 asks "inside the list?"

    for (var i = 0; i < 4; i++) {
      final p = starts[i] + changes[i];
      final inside = p >= 0 && p < a.length;
      final isTrue = i < 3 ? (inside && a[p] == wantedValues[i]) : inside;
      final expectedIndex = isTrue ? 0 : 1;
      expect(pointersFlipDrill.steps[i].correctIndex, expectedIndex);
    }
  });

  test('drag answers match a real run of the loop', () {
    const a = [3, 5, 2, 8, 4, 9];
    const limits = [4, 5, 2, 8];

    for (var i = 0; i < 4; i++) {
      var p = 0;
      while (a[p] <= limits[i]) {
        p++;
      }
      expect(pointersDragDrill.steps[i].correctIndex, p);
    }
  });
}
