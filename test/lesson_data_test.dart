import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/loops_lesson.dart';
import 'package:fliptapcode/data/placeholder_topics.dart';

void main() {
  test('the loops lesson has 4 cards and belongs to the loops topic', () {
    expect(loopsLesson.id, 'loops_lesson');
    expect(loopsLesson.topicId, 'loops');
    expect(loopsLesson.cards.length, 4);
    expect(placeholderTopics.first.lesson, same(loopsLesson));
  });

  test('other topics have no lesson yet', () {
    for (final topic in placeholderTopics.skip(1)) {
      expect(topic.lesson, isNull);
    }
  });

  test('every card has a title, text and code', () {
    for (final card in loopsLesson.cards) {
      expect(card.title.trim(), isNotEmpty);
      expect(card.text.trim(), isNotEmpty);
      expect(card.codeLines, isNotEmpty);
    }
  });

  test('every trace line is a valid line of its card', () {
    for (final card in loopsLesson.cards) {
      for (final step in card.trace) {
        expect(step.line, inInclusiveRange(0, card.codeLines.length - 1));
        expect(step.note.trim(), isNotEmpty);
        expect(step.variables, isNotEmpty);
      }
    }
  });

  test('traces have the expected lengths', () {
    final lengths = loopsLesson.cards.map((c) => c.trace.length).toList();
    expect(lengths, [11, 11, 12, 5]);
  });
}
