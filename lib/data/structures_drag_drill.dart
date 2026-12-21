import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// The cell index equals the position in the table (0 to 6).
const List<String> _array = ['0', '1', '2', '3', '4', '5', '6'];

const Drill structuresDragDrill = Drill(
  id: 'structures_drag',
  topicId: 'structures',
  type: DrillType.drag,
  title: 'Which position?',
  timeLimitSeconds: 45,
  codeLines: ['int index(int key) {', '  return key % size;', '}'],
  steps: [
    DrillStep(
      instruction: 'Drag index to the position where the key is stored.',
      array: _array,
      pointers: {'index': 0},
      variables: {'size': '7', 'key': '15'},
      correctIndex: 1,
      explanation: '15 % 7 = 1, because 2 * 7 = 14 and 1 is left over.',
      skill: 'Hash index',
    ),
    DrillStep(
      instruction: 'Drag index to the position where the key is stored.',
      array: _array,
      pointers: {'index': 0},
      variables: {'size': '7', 'key': '20'},
      correctIndex: 6,
      explanation: '20 % 7 = 6, because 2 * 7 = 14 and 6 is left over.',
      skill: 'Hash index',
    ),
    DrillStep(
      instruction: 'Drag index to the position where the key is stored.',
      array: _array,
      pointers: {'index': 0},
      variables: {'size': '7', 'key': '49'},
      correctIndex: 0,
      explanation: '49 % 7 = 0, because 7 * 7 = 49 with nothing left over.',
      skill: 'Hash index',
    ),
    DrillStep(
      instruction: 'Drag index to the position where the key is stored.',
      array: _array,
      pointers: {'index': 0},
      variables: {'size': '7', 'key': '38'},
      correctIndex: 3,
      explanation: '38 % 7 = 3, because 5 * 7 = 35 and 3 is left over.',
      skill: 'Hash index',
    ),
  ],
);
