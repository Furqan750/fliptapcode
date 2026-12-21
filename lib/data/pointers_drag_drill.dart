import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Same array in every step. p stops at the first cell where a[p] > limit.
const List<String> _array = ['3', '5', '2', '8', '4', '9'];

const Drill pointersDragDrill = Drill(
  id: 'pointers_drag',
  topicId: 'pointers',
  type: DrillType.drag,
  title: 'Where does p land?',
  timeLimitSeconds: 45,
  codeLines: ['int p = 0;', 'while (a[p] <= limit) {', '  p++;', '}'],
  steps: [
    DrillStep(
      instruction: 'Drag p to where the loop stops.',
      array: _array,
      pointers: {'p': 0},
      variables: {'limit': '4'},
      correctIndex: 1,
      explanation:
          '3 <= 4 so p moves on. At index 1 the value is 5, and 5 > 4.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'Drag p to where the loop stops.',
      array: _array,
      pointers: {'p': 0},
      variables: {'limit': '5'},
      correctIndex: 3,
      explanation:
          '3, 5 and 2 are all <= 5. At index 3 the value is 8, and 8 > 5.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'Drag p to where the loop stops.',
      array: _array,
      pointers: {'p': 0},
      variables: {'limit': '2'},
      correctIndex: 0,
      explanation:
          'a[0] is 3 and 3 > 2, so the loop body never runs. p stays at 0.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'Drag p to where the loop stops.',
      array: _array,
      pointers: {'p': 0},
      variables: {'limit': '8'},
      correctIndex: 5,
      explanation: '3, 5, 2, 8 and 4 are all <= 8. At index 5 the value is 9, and 9 > 8.',
      skill: 'Pointer movement',
    ),
  ],
);
