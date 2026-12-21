import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Each step has its own code. correctIndex is the 0-based line with the bug.
const Drill searchingBugDrill = Drill(
  id: 'searching_bug',
  topicId: 'searching',
  type: DrillType.bug,
  title: 'Find the search bug',
  timeLimitSeconds: 60,
  codeLines: [], // every step has its own code
  steps: [
    DrillStep(
      instruction:
          'Goal: return the position of the target, or -1 if it is missing.',
      codeLines: [
        'int linearSearch(List<int> a, int target) {',
        '  for (int i = 0; i < a.length; i++) {',
        '    if (a[i] == target) return a[i];',
        '  }',
        '  return -1;',
        '}',
      ],
      correctIndex: 2,
      explanation:
          'It returns the value a[i], but it must return the position i.',
      skill: 'Linear scan',
    ),
    DrillStep(
      instruction: 'Goal: binary search on a sorted list.',
      codeLines: [
        'while (low <= high) {',
        '  int mid = (low + high) ~/ 2;',
        '  if (a[mid] == target) return mid;',
        '  if (a[mid] < target) low = mid;',
        '  else high = mid - 1;',
        '}',
      ],
      correctIndex: 3,
      explanation: 'low = mid can get stuck forever. It must be low = mid + 1.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Goal: one pass of bubble sort that moves the biggest value to the end.',
      codeLines: [
        'for (int j = 0; j < a.length - 1; j++) {',
        '  if (a[j] < a[j + 1]) {',
        '    swap(a, j, j + 1);',
        '  }',
        '}',
      ],
      correctIndex: 1,
      explanation:
          'It must compare with >. With < the smallest value moves to the end.',
      skill: 'Swap and compare',
    ),
    DrillStep(
      instruction: 'Goal: swap a[j] and a[j + 1] without losing a value.',
      codeLines: ['int temp = a[j];', 'a[j] = a[j + 1];', 'a[j + 1] = a[j];'],
      correctIndex: 2,
      explanation:
          'a[j] was already overwritten, so it must be a[j + 1] = temp.',
      skill: 'Swap and compare',
    ),
  ],
);
