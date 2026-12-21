import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/models/drill.dart';
import 'package:fliptapcode/models/drill_type.dart';

void main() {
  final realDrills = <Drill>[
    for (final topic in appTopics)
      for (final drill in topic.drills)
        if (!drill.comingSoon) drill,
  ];

  test('all five topics have their four real drills each', () {
    final ids = realDrills.map((d) => d.id).toList();
    expect(ids, [
      'loops_flip',
      'loops_drag',
      'loops_order',
      'loops_bug',
      'pointers_flip',
      'pointers_drag',
      'pointers_order',
      'pointers_bug',
      'recursion_flip',
      'recursion_drag',
      'recursion_order',
      'recursion_bug',
      'searching_flip',
      'searching_drag',
      'searching_order',
      'searching_bug',
      'structures_flip',
      'structures_drag',
      'structures_order',
      'structures_bug',
    ]);
  });

  test('every topic has a lesson and four real drills', () {
    for (final topic in appTopics) {
      expect(topic.lesson, isNotNull);
      expect(topic.drills.length, 4);
      expect(topic.drills.every((d) => !d.comingSoon), isTrue);
    }
  });

  for (final drill in realDrills) {
    group(drill.id, () {
      test('every step has instruction, explanation and skill', () {
        for (final step in drill.steps) {
          expect(step.instruction.trim(), isNotEmpty);
          expect(step.explanation.trim(), isNotEmpty);
          expect(step.skill.trim(), isNotEmpty);
        }
      });

      test('skill tags come from the allowed list', () {
        const allowed = {
          'Loop condition',
          'Loop termination',
          'Loop variable update',
          'Off-by-one',
          'Pointer movement',
          'Pointer re-linking',
          'Null check',
          'Reference vs copy',
          'Recursive base case',
          'Recursive step',
          'Call stack',
          'Return value',
          'Linear scan',
          'Binary search',
          'Swap and compare',
          'Sorted requirement',
          'Tree navigation',
          'Traversal order',
          'Heap order',
          'Hash index',
        };
        for (final step in drill.steps) {
          expect(allowed, contains(step.skill));
        }
      });

      test('answers are inside their range', () {
        for (final step in drill.steps) {
          switch (drill.type) {
            case DrillType.flip:
              expect(step.options.length, 2);
              expect(step.correctIndex, inInclusiveRange(0, 1));
            case DrillType.drag:
              expect(step.pointers, isNotEmpty);
              expect(
                step.correctIndex,
                inInclusiveRange(0, step.array.length - 1),
              );
            case DrillType.order:
              final sorted = [...step.correctOrder]..sort();
              final expected = List.generate(step.options.length, (i) => i);
              // correctOrder must be a permutation of the option indexes
              expect(sorted, expected);
            case DrillType.bug:
              final lines = step.codeLines ?? drill.codeLines;
              expect(step.correctIndex, inInclusiveRange(0, lines.length - 1));
          }
        }
      });
    });
  }

  test('time limits are 45 s (flip, drag) and 60 s (order, bug)', () {
    for (final drill in realDrills) {
      final isQuick =
          drill.type == DrillType.flip || drill.type == DrillType.drag;
      expect(drill.timeLimitSeconds, isQuick ? 45 : 60);
    }
  });
}
