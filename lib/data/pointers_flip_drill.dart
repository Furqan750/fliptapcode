import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are always ['True', 'False'], so correctIndex 0 = True, 1 = False.
// The variables of each step are the state BEFORE the statement in the question.
//
// Hand trace with a = [4, 6, 1, 8, 3]:
//   p = 0 -> p + 2 = 2 -> a[2] = 1
//   p = 2 -> p-- gives 1 -> a[1] = 6
//   p = 1 -> p + 3 = 4 -> a[4] = 3
//   p = 4 -> p++ gives 5, but the last position is 4
const Drill pointersFlipDrill = Drill(
  id: 'pointers_flip',
  topicId: 'pointers',
  type: DrillType.flip,
  title: 'True or false pointer?',
  timeLimitSeconds: 45,
  codeLines: [
    'List<int> a = [4, 6, 1, 8, 3];',
    'int p = 0;',
    'p = p + 2;',
    'p--;',
    'p = p + 3;',
  ],
  steps: [
    DrillStep(
      instruction: 'After p = p + 2, p points at the value 1.',
      variables: {'p': '0'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: 'p becomes 2, and a[2] is 1.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'After p--, p points at the value 4.',
      variables: {'p': '2'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: 'p becomes 1, and a[1] is 6. The value 4 is at position 0.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'After p = p + 3, p points at the value 3.',
      variables: {'p': '1'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: 'p becomes 4, and a[4] is 3.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'After p++, p would still point inside the list.',
      variables: {'p': '4'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation:
          'p would be 5, but the list only has positions 0 to 4. '
          'So p points outside the list.',
      skill: 'Pointer movement',
    ),
  ],
);
