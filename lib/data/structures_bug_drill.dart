import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Each step has its own code. correctIndex is the 0-based line with the bug.
const Drill structuresBugDrill = Drill(
  id: 'structures_bug',
  topicId: 'structures',
  type: DrillType.bug,
  title: 'Find the structure bug',
  timeLimitSeconds: 60,
  codeLines: [], // every step has its own code
  steps: [
    DrillStep(
      instruction: 'Goal: find a value in a binary search tree.',
      codeLines: [
        'Node? find(Node? node, int target) {',
        '  if (node == null) return null;',
        '  if (node.value == target) return node;',
        '  if (target < node.value) return find(node.right, target);',
        '  return find(node.right, target);',
        '}',
      ],
      correctIndex: 3,
      explanation:
          'Smaller values must go left, not right. It should be node.left.',
      skill: 'Tree navigation',
    ),
    DrillStep(
      instruction:
          'Goal: print all the values of a search tree from smallest to '
          'biggest.',
      codeLines: [
        'void inorder(Node? node) {',
        '  if (node == null) return;',
        '  inorder(node.left);',
        '  print(node.value);',
        '  inorder(node.left);',
        '}',
      ],
      correctIndex: 4,
      explanation:
          'The last call must go right. Otherwise the right side is never '
          'visited.',
      skill: 'Traversal order',
    ),
    DrillStep(
      instruction:
          'Goal: insert into a min-heap so the smallest value stays on top.',
      codeLines: [
        'heap.add(value);',
        'int i = heap.length - 1;',
        'while (i > 0 && heap[i] > heap[(i - 1) ~/ 2]) {',
        '  swap(heap, i, (i - 1) ~/ 2);',
        '  i = (i - 1) ~/ 2;',
        '}',
      ],
      correctIndex: 2,
      explanation:
          'It must swap when the value is SMALLER than its parent, so use <.',
      skill: 'Heap order',
    ),
    DrillStep(
      instruction:
          'Goal: always give a position from 0 to 4 in a table of size 5.',
      codeLines: [
        'int size = 5;',
        'int index(int key) {',
        '  return key ~/ size;',
        '}',
      ],
      correctIndex: 2,
      explanation:
          '~/ divides, for example 27 ~/ 5 = 5. The remainder operator % is '
          'needed.',
      skill: 'Hash index',
    ),
  ],
);
