import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Same array in every step. The loop stops at the first cell where
// arr[i] == target (or at the end of the array).
const List<String> _array = ['4', '7', '2', '9', '5'];

const Drill loopsDragDrill = Drill(
  id: 'loops_drag',
  topicId: 'loops',
  type: DrillType.drag,
  title: 'Where does it stop?',
  timeLimitSeconds: 45,
  codeLines: [
    'int i = 0;',
    'while (i < arr.length && arr[i] != target) {',
    '  i++;',
    '}',
  ],
  steps: [
    DrillStep(
      instruction: 'Drag i to where the loop stops.',
      array: _array,
      pointers: {'i': 0},
      variables: {'target': '9'},
      correctIndex: 3,
      explanation:
          'i passes 4, 7 and 2. At index 3 the value is 9, so it stops.',
      skill: 'Loop termination',
    ),
    DrillStep(
      instruction: 'Drag i to where the loop stops.',
      array: _array,
      pointers: {'i': 0},
      variables: {'target': '4'},
      correctIndex: 0,
      explanation:
          'arr[0] is already 4, so the condition is false at once. '
          'The body never runs.',
      skill: 'Loop condition',
    ),
    DrillStep(
      instruction: 'Drag i to where the loop stops.',
      array: _array,
      pointers: {'i': 0},
      variables: {'target': '5'},
      correctIndex: 4,
      explanation:
          'i passes 4, 7, 2 and 9. At index 4 the value is 5, so it stops.',
      skill: 'Loop termination',
    ),
    DrillStep(
      instruction: 'Drag i to where the loop stops.',
      array: _array,
      pointers: {'i': 0},
      variables: {'target': '2'},
      correctIndex: 2,
      explanation: 'i passes 4 and 7. At index 2 the value is 2, so it stops.',
      skill: 'Loop termination',
    ),
  ],
);
