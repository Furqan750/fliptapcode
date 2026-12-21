import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are stored shuffled. correctOrder lists option indexes in the
// order they should end up.
const Drill structuresOrderDrill = Drill(
  id: 'structures_order',
  topicId: 'structures',
  type: DrillType.order,
  title: 'Order the structure steps',
  timeLimitSeconds: 60,
  codeLines: [], // every step shows its own context
  steps: [
    DrillStep(
      instruction:
          'Put these steps of searching for 6 in the example tree in order.',
      codeLines: [
        '// tree: 8 on top, 3 and 10 below it,',
        '// and 1 and 6 below 3',
        '// goal: find 6',
      ],
      options: [
        'Visit node 3',
        'Return the node 6',
        'Visit node 6',
        'Visit node 8',
      ],
      correctOrder: [3, 0, 2, 1],
      explanation:
          'The search starts at the root 8, goes left to 3, then right to 6.',
      skill: 'Tree navigation',
    ),
    DrillStep(
      instruction:
          'Put the first four values printed by an in-order walk of the '
          'example tree in order.',
      codeLines: [
        '// tree: 8 on top, 3 and 10 below it,',
        '// and 1 and 6 below 3',
        '// walk: left, node, right',
      ],
      options: ['6', '3', '1', '8'],
      correctOrder: [2, 1, 0, 3],
      explanation:
          'An in-order walk of a search tree prints the values from smallest '
          'to biggest: 1, 3, 6, 8 (and then 10).',
      skill: 'Traversal order',
    ),
    DrillStep(
      instruction: 'Put the steps of adding a value to a min-heap in order.',
      codeLines: ['// min-heap: [3, 5, 8, 9]', '// goal: add the value 2'],
      options: [
        'Swap with the parent while it is smaller',
        'Add the value at the end',
        'Compare with the parent',
        'Stop when the parent is smaller or you reach the top',
      ],
      correctOrder: [1, 2, 0, 3],
      explanation:
          'Add at the end, compare with the parent, swap while smaller, and '
          'stop at the top or when the parent is smaller.',
      skill: 'Heap order',
    ),
    DrillStep(
      instruction:
          'Put the steps of storing key 17 in a hash table of size 5 in '
          'order.',
      codeLines: ['// table size = 5', '// goal: store the key 17'],
      options: [
        'Store 17 in the list at that position',
        'Calculate 17 % 5',
        'Take the key 17',
        'Go to position 2',
      ],
      correctOrder: [2, 1, 3, 0],
      explanation:
          'Take the key, calculate 17 % 5 = 2, go to position 2 and store it '
          'there.',
      skill: 'Hash index',
    ),
  ],
);
