import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/recursion_drag_drill.dart';
import 'package:fliptapcode/data/recursion_flip_drill.dart';
import 'package:fliptapcode/data/recursion_lesson.dart';

// Plain Dart versions of the code in the drills, to check the hand trace.
final List<int> _calls = []; // every n that fact was called with
final List<List<int>> _stackAtBase = []; // the stack when n reached 1

int _fact(int n, [List<int>? stack]) {
  final s = stack ?? [];
  s.add(n);
  _calls.add(n);
  if (n <= 1) {
    _stackAtBase.add(List.of(s));
    s.removeLast();
    return 1;
  }
  final result = n * _fact(n - 1, s);
  s.removeLast();
  return result;
}

int _f(int n, int limit) => n >= limit ? n : _f(n + 2, limit);

void main() {
  test('the recursion topic has its lesson and four real drills', () {
    final topic = appTopics.firstWhere((t) => t.id == 'recursion');
    expect(topic.lesson, same(recursionLesson));
    expect(topic.drills.length, 4);
    expect(topic.drills.every((d) => !d.comingSoon), isTrue);
    expect(topic.drills.every((d) => d.topicId == 'recursion'), isTrue);
  });

  group('recursion lesson', () {
    test('has id, topic and 4 cards', () {
      expect(recursionLesson.id, 'recursion_lesson');
      expect(recursionLesson.topicId, 'recursion');
      expect(recursionLesson.cards.length, 4);
    });

    test('every card has a title, text and code', () {
      for (final card in recursionLesson.cards) {
        expect(card.title.trim(), isNotEmpty);
        expect(card.text.trim(), isNotEmpty);
        expect(card.codeLines, isNotEmpty);
      }
    });

    test('every trace line is a valid line of its card', () {
      for (final card in recursionLesson.cards) {
        for (final step in card.trace) {
          expect(step.line, inInclusiveRange(0, card.codeLines.length - 1));
          expect(step.note.trim(), isNotEmpty);
          expect(step.variables, isNotEmpty);
        }
      }
    });

    test('traces have the expected lengths', () {
      final lengths = recursionLesson.cards.map((c) => c.trace.length).toList();
      expect(lengths, [10, 5, 4, 6]);
    });

    test('variables are split at ";" and keep their commas', () {
      final step = recursionLesson.cards[1].trace.last;
      expect(step.variables, {'stack': 'fact(3), fact(2), fact(1)'});
      final printed = recursionLesson.cards[0].trace[4].variables;
      expect(printed, {'n': '2', 'printed': '3 2'});
    });
  });

  test('factorial values used in the lesson and drills', () {
    expect(_fact(3), 6);
    expect(_fact(4), 24);
  });

  test('flip answers match a real run of fact', () {
    final steps = recursionFlipDrill.steps;
    // correctIndex 0 means True, 1 means False
    int answerFor(bool statementIsTrue) => statementIsTrue ? 0 : 1;

    _calls.clear();
    _fact(3);
    expect(steps[0].correctIndex, answerFor(_calls.contains(2))); // 3 calls 2

    _calls.clear();
    _fact(1);
    expect(steps[1].correctIndex, answerFor(_calls.contains(0))); // 1 calls 0?

    _stackAtBase.clear();
    _fact(3);
    // when n is 1 the stack holds 3, 2 and 1, so 3 and 2 are waiting
    final waiting =
        _stackAtBase.single.contains(3) && _stackAtBase.single.contains(2);
    expect(steps[2].correctIndex, answerFor(waiting));

    expect(steps[3].correctIndex, answerFor(_fact(4) == 12));
  });

  test('drag answers match a real run of f', () {
    const starts = [0, 1, 2, 0];
    const limits = [5, 5, 2, 3];
    for (var i = 0; i < 4; i++) {
      expect(
        recursionDragDrill.steps[i].correctIndex,
        _f(starts[i], limits[i]),
      );
    }
  });
}
