import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// The cell index equals the value (0 to 6).
const List<String> _array = ['0', '1', '2', '3', '4', '5', '6'];

const Drill recursionDragDrill = Drill(
  id: 'recursion_drag',
  topicId: 'recursion',
  type: DrillType.drag,
  title: 'Where does it return?',
  timeLimitSeconds: 45,
  codeLines: [
    'int f(int n) {',
    '  if (n >= limit) return n;',
    '  return f(n + 2);',
    '}',
    '// we call f(start)',
  ],
  steps: [
    DrillStep(
      instruction: 'Drag n to the value that f returns.',
      array: _array,
      pointers: {'n': 0},
      variables: {'start': '0', 'limit': '5'},
      correctIndex: 6,
      explanation:
          'The calls use n = 0, 2, 4 and 6. At 6, 6 >= 5, so it returns 6.',
      skill: 'Recursive base case',
    ),
    DrillStep(
      instruction: 'Drag n to the value that f returns.',
      array: _array,
      pointers: {'n': 0},
      variables: {'start': '1', 'limit': '5'},
      correctIndex: 5,
      explanation:
          'The calls use n = 1, 3 and 5. At 5, 5 >= 5, so it returns 5.',
      skill: 'Recursive base case',
    ),
    DrillStep(
      instruction: 'Drag n to the value that f returns.',
      array: _array,
      pointers: {'n': 0},
      variables: {'start': '2', 'limit': '2'},
      correctIndex: 2,
      explanation:
          'n = 2 and 2 >= 2 at once. This is the base case, so it returns 2.',
      skill: 'Recursive base case',
    ),
    DrillStep(
      instruction: 'Drag n to the value that f returns.',
      array: _array,
      pointers: {'n': 0},
      variables: {'start': '0', 'limit': '3'},
      correctIndex: 4,
      explanation:
          'The calls use n = 0, 2 and 4. At 4, 4 >= 3, so it returns 4.',
      skill: 'Recursive base case',
    ),
  ],
);
