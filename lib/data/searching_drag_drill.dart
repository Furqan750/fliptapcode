import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import 'shared_code.dart';

const List<String> _array = ['2', '4', '7', '9', '12', '15', '20'];
const String _list = '[2, 4, 7, 9, 12, 15, 20]';

const Drill searchingDragDrill = Drill(
  id: 'searching_drag',
  topicId: 'searching',
  type: DrillType.drag,
  title: 'Which position is checked?',
  timeLimitSeconds: 45,
  codeLines: binarySearchCodeLines,
  steps: [
    DrillStep(
      instruction: 'Drag mid to the 3rd position that binary search checks.',
      array: _array,
      pointers: {'mid': 0},
      variables: {'a': _list, 'target': '20'},
      correctIndex: 6,
      explanation:
          'It checks 3 (9 < 20), then 5 (15 < 20), then 6. The 3rd check is '
          'position 6.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Drag mid to the 3rd position that binary search checks.',
      array: _array,
      pointers: {'mid': 0},
      variables: {'a': _list, 'target': '2'},
      correctIndex: 0,
      explanation:
          'It checks 3 (9 > 2), then 1 (4 > 2), then 0. The 3rd check is '
          'position 0.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Drag mid to the 3rd position that binary search checks.',
      array: _array,
      pointers: {'mid': 0},
      variables: {'a': _list, 'target': '7'},
      correctIndex: 2,
      explanation:
          'It checks 3 (9 > 7), then 1 (4 < 7), then 2. The 3rd check is '
          'position 2.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Drag mid to the 3rd position that binary search checks.',
      array: _array,
      pointers: {'mid': 0},
      variables: {'a': _list, 'target': '12'},
      correctIndex: 4,
      explanation:
          'It checks 3 (9 < 12), then 5 (15 > 12), then 4. The 3rd check is '
          'position 4.',
      skill: 'Binary search',
    ),
  ],
);
