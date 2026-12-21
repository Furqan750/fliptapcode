import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/loops_lesson.dart';
import 'package:fliptapcode/data/app_topics.dart';

void main() {
  test('the loops lesson has 4 cards and belongs to the loops topic', () {
    expect(loopsLesson.id, 'loops_lesson');
    expect(loopsLesson.topicId, 'loops');
    expect(loopsLesson.cards.length, 4);
    expect(appTopics.first.lesson, same(loopsLesson));
  });

  test('every topic has a lesson with 4 cards', () {
    for (final topic in appTopics) {
      expect(topic.lesson, isNotNull);
      expect(topic.lesson!.topicId, topic.id);
      expect(topic.lesson!.cards.length, 4);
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
