import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/searching_drag_drill.dart';
import 'package:fliptapcode/data/searching_flip_drill.dart';
import 'package:fliptapcode/data/searching_lesson.dart';

// Plain Dart versions of the algorithms, to check the hand trace.

/// Binary search that records every middle position it checks.
List<int> _checkedPositions(List<int> a, int target) {
  final checked = <int>[];
  var low = 0;
  var high = a.length - 1;
  while (low <= high) {
    final mid = (low + high) ~/ 2;
    checked.add(mid);
    if (a[mid] == target) break;
    if (a[mid] < target) {
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }
  return checked;
}

/// Bubble sort with the same loops as the lesson card.
List<int> _bubbleSort(List<int> input) {
  final a = List.of(input);
  for (var pass = 0; pass < a.length - 1; pass++) {
    for (var j = 0; j < a.length - 1 - pass; j++) {
      if (a[j] > a[j + 1]) {
        final temp = a[j];
        a[j] = a[j + 1];
        a[j + 1] = temp;
      }
    }
  }
  return a;
}

void main() {
  const sorted = [2, 4, 7, 9, 12, 15, 20];

  test('the searching topic has its lesson and four real drills', () {
    final topic = appTopics.firstWhere((t) => t.id == 'searching');
    expect(topic.lesson, same(searchingLesson));
    expect(topic.drills.length, 4);
    expect(topic.drills.every((d) => !d.comingSoon), isTrue);
    expect(topic.drills.every((d) => d.topicId == 'searching'), isTrue);
  });

  group('searching lesson', () {
    test('has id, topic and 4 cards', () {
      expect(searchingLesson.id, 'searching_lesson');
      expect(searchingLesson.topicId, 'searching');
      expect(searchingLesson.cards.length, 4);
    });

    test('every card has a title, text and code', () {
      for (final card in searchingLesson.cards) {
        expect(card.title.trim(), isNotEmpty);
        expect(card.text.trim(), isNotEmpty);
        expect(card.codeLines, isNotEmpty);
      }
    });

    test('every trace line is a valid line of its card', () {
      for (final card in searchingLesson.cards) {
        for (final step in card.trace) {
          expect(step.line, inInclusiveRange(0, card.codeLines.length - 1));
          expect(step.note.trim(), isNotEmpty);
          expect(step.variables, isNotEmpty);
        }
      }
    });

    test('traces have the expected lengths', () {
      final lengths = searchingLesson.cards.map((c) => c.trace.length).toList();
      expect(lengths, [6, 9, 11, 8]);
    });

    test('list values keep their commas when split at ";"', () {
      final step = searchingLesson.cards[0].trace.first;
      expect(step.variables, {'a': '[6, 2, 9, 4]', 'target': '9', 'i': '0'});
    });
  });

  test('bubble sort of [5, 2, 4] gives [2, 4, 5]', () {
    expect(_bubbleSort([5, 2, 4]), [2, 4, 5]);
  });

  test('binary search on the unsorted list misses the 9 (card 4)', () {
    // the same loop as the lesson, but only to show it returns -1
    const a = [9, 2, 15, 4];
    var low = 0;
    var high = a.length - 1;
    var answer = -1;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      if (a[mid] == 9) {
        answer = mid;
        break;
      }
      if (a[mid] < 9) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    expect(answer, -1);
  });

  test('flip answers match a real run of binary search', () {
    final steps = searchingFlipDrill.steps;
    int answerFor(bool statementIsTrue) => statementIsTrue ? 0 : 1;

    // 1. low=0, high=6: mid is 3
    expect(steps[0].correctIndex, answerFor((0 + 6) ~/ 2 == 3));
    // 2. target 4, mid 3: a[3] = 9 is not smaller than 4, so low stays 0
    expect(steps[1].correctIndex, answerFor(sorted[3] < 4));
    // 3. target 15, mid 3: 9 < 15, so low becomes mid + 1 = 4
    expect(steps[2].correctIndex, answerFor(sorted[3] < 15 && 3 + 1 == 4));
    // 4. low=4, high=6, target 20: mid is 5, and a[5] must equal 20 to return
    final mid = (4 + 6) ~/ 2;
    expect(steps[3].correctIndex, answerFor(sorted[mid] == 20 && mid == 5));
  });

  test('drag answers: the 3rd position that binary search checks', () {
    const targets = [20, 2, 7, 12];
    for (var i = 0; i < 4; i++) {
      final checked = _checkedPositions(sorted, targets[i]);
      expect(checked.length, greaterThanOrEqualTo(3));
      expect(searchingDragDrill.steps[i].correctIndex, checked[2]);
    }
  });
}
