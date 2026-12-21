import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/structures_drag_drill.dart';
import 'package:fliptapcode/data/structures_flip_drill.dart';
import 'package:fliptapcode/data/structures_lesson.dart';

// A small tree node for recomputing the in-order walk and the search path.
class _Node {
  _Node(this.value, [this.left, this.right]);
  final int value;
  final _Node? left;
  final _Node? right;
}

// The example tree: 8 on top, 3 and 10 below it, 1 and 6 below 3.
final _root = _Node(8, _Node(3, _Node(1), _Node(6)), _Node(10));

void _inorder(_Node? node, List<int> out) {
  if (node == null) return;
  _inorder(node.left, out);
  out.add(node.value);
  _inorder(node.right, out);
}

/// The values visited while looking for [target].
List<int> _searchPath(_Node? node, int target) {
  final visited = <int>[];
  while (node != null) {
    visited.add(node.value);
    if (node.value == target) break;
    node = target < node.value ? node.left : node.right;
  }
  return visited;
}

/// Min-heap insert with the same steps as the lesson card.
List<int> _heapInsert(List<int> input, int value) {
  final heap = List.of(input)..add(value);
  var i = heap.length - 1;
  while (i > 0 && heap[i] < heap[(i - 1) ~/ 2]) {
    final parent = (i - 1) ~/ 2;
    final temp = heap[i];
    heap[i] = heap[parent];
    heap[parent] = temp;
    i = parent;
  }
  return heap;
}

void main() {
  test('the structures topic has its lesson and four real drills', () {
    final topic = appTopics.firstWhere((t) => t.id == 'structures');
    expect(topic.lesson, same(structuresLesson));
    expect(topic.drills.length, 4);
    expect(topic.drills.every((d) => !d.comingSoon), isTrue);
    expect(topic.drills.every((d) => d.topicId == 'structures'), isTrue);
  });

  group('structures lesson', () {
    test('has id, topic and 4 cards', () {
      expect(structuresLesson.id, 'structures_lesson');
      expect(structuresLesson.topicId, 'structures');
      expect(structuresLesson.cards.length, 4);
    });

    test('every card has a title, text and code', () {
      for (final card in structuresLesson.cards) {
        expect(card.title.trim(), isNotEmpty);
        expect(card.text.trim(), isNotEmpty);
        expect(card.codeLines, isNotEmpty);
      }
    });

    test('every trace line is a valid line of its card', () {
      for (final card in structuresLesson.cards) {
        for (final step in card.trace) {
          expect(step.line, inInclusiveRange(0, card.codeLines.length - 1));
          expect(step.note.trim(), isNotEmpty);
          expect(step.variables, isNotEmpty);
        }
      }
    });

    test('traces have the expected lengths', () {
      final lengths = structuresLesson.cards
          .map((c) => c.trace.length)
          .toList();
      expect(lengths, [9, 10, 9, 6]);
    });

    test('values with colons, commas and spaces are kept', () {
      final buckets = structuresLesson.cards[3].trace.last.variables;
      expect(buckets['buckets'], '2:[12, 17] 3:[8]');
      expect(buckets['key'], '17');
      expect(structuresLesson.cards[1].trace.first.variables, {
        'node': '8',
        'printed': 'none',
      });
    });
  });

  test('hash positions are key % size', () {
    expect([12 % 5, 8 % 5, 17 % 5], [2, 3, 2]); // lesson card 4
    expect(23 % 5, 3); // flip step 4: stored at 3, not 4
    const keys = [15, 20, 49, 38];
    for (var i = 0; i < 4; i++) {
      expect(structuresDragDrill.steps[i].correctIndex, keys[i] % 7);
    }
  });

  test('heap insert of 2 into [3, 5, 8, 9] gives [2, 3, 8, 9, 5]', () {
    expect(_heapInsert([3, 5, 8, 9], 2), [2, 3, 8, 9, 5]);
  });

  test('in-order walk of the example tree gives 1 3 6 8 10', () {
    final out = <int>[];
    _inorder(_root, out);
    expect(out, [1, 3, 6, 8, 10]);
  });

  test('flip answers match a real run', () {
    final steps = structuresFlipDrill.steps;
    int answerFor(bool statementIsTrue) => statementIsTrue ? 0 : 1;

    // 1. to find 6 we go 8 -> 3 -> 6
    expect(
      steps[0].correctIndex,
      answerFor(_searchPath(_root, 6).join() == '836'),
    );
    // 2. to find 10 we visit node 3 before node 10
    final path = _searchPath(_root, 10);
    expect(steps[1].correctIndex, answerFor(path.contains(3)));
    // 3. inserting 3 into [2, 5, 4, 9]: 3 swaps with 5 and then stops
    expect(_heapInsert([2, 5, 4, 9], 3), [2, 3, 4, 9, 5]);
    expect(steps[2].correctIndex, answerFor(true));
    // 4. key 23 is stored at position 4
    expect(steps[3].correctIndex, answerFor(23 % 5 == 4));
  });
}
