import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import 'shared_code.dart';

// Options are always ['True', 'False'], so correctIndex 0 = True, 1 = False.
// The example tree: 8 on top, 3 and 10 below it, 1 and 6 below 3.
const Drill structuresFlipDrill = Drill(
  id: 'structures_flip',
  topicId: 'structures',
  type: DrillType.flip,
  title: 'True or false structure?',
  timeLimitSeconds: 45,
  codeLines: bstFindCodeLines,
  steps: [
    DrillStep(
      instruction: 'To find 6, we go left from 8 to 3, and then right to 6.',
      variables: {'target': '6', 'node': '8'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation:
          '6 < 8 goes left to 3. Then 6 < 3 is false, so we go right to 6.',
      skill: 'Tree navigation',
    ),
    DrillStep(
      instruction: 'To find 10, we visit node 3 before node 10.',
      variables: {'target': '10', 'node': '8'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation:
          '10 > 8, so we go right straight to 10. Node 3 is never visited.',
      skill: 'Tree navigation',
    ),
    DrillStep(
      instruction:
          'After 3 is added at the end, it swaps with its parent 5 and then '
          'stops.',
      codeLines: heapInsertCodeLines,
      variables: {'heap': '[2, 5, 4, 9]', 'value': '3'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation:
          '3 < 5 swaps. Then its parent is 2, and 3 < 2 is false, so it '
          'stops.',
      skill: 'Heap order',
    ),
    DrillStep(
      instruction: 'Key 23 is stored at position 4.',
      codeLines: [
        'int size = 5;',
        'int index(int key) {',
        '  return key % size;',
        '}',
      ],
      variables: {'size': '5', 'key': '23'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: '23 % 5 = 3, so the key is stored at position 3, not 4.',
      skill: 'Hash index',
    ),
  ],
);
