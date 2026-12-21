import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are stored shuffled. correctOrder lists option indexes in the
// order they should end up.
const Drill searchingOrderDrill = Drill(
  id: 'searching_order',
  topicId: 'searching',
  type: DrillType.order,
  title: 'Order the search and sort steps',
  timeLimitSeconds: 60,
  codeLines: [], // every step shows its own context
  steps: [
    DrillStep(
      instruction: 'Put the steps of one round of binary search in order.',
      codeLines: [
        '// a = [2, 4, 7, 9, 12, 15, 20]',
        '// one round of binary search',
      ],
      options: [
        'Compare a[mid] with the target',
        'Find the middle position mid',
        'Move low or high past mid',
        'Check low <= high',
      ],
      correctOrder: [3, 1, 0, 2],
      explanation:
          'Check there is still a range, find the middle, compare it, then '
          'cut the range.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Put the steps of one comparison in bubble sort in order.',
      codeLines: ['// a = [5, 2, 4]', '// one comparison in bubble sort'],
      options: [
        'Swap if the left one is bigger',
        'Compare the neighbours a[j] and a[j + 1]',
        'Move j one step to the right',
        'Start with j = 0',
      ],
      correctOrder: [3, 1, 0, 2],
      explanation:
          'Start at j = 0, compare the neighbours, swap if needed, then '
          'move j along.',
      skill: 'Swap and compare',
    ),
    DrillStep(
      instruction:
          'Put the steps of linear search for 9 in [6, 2, 9, 4] in order.',
      codeLines: ['List<int> a = [6, 2, 9, 4];', '// target = 9'],
      options: [
        'Return 2',
        'Check a[0] = 6: not 9',
        'Check a[2] = 9: found',
        'Check a[1] = 2: not 9',
      ],
      correctOrder: [1, 3, 2, 0],
      explanation:
          'Linear search goes from left to right. It stops as soon as it '
          'finds 9 at position 2.',
      skill: 'Linear scan',
    ),
    DrillStep(
      instruction:
          'Put the steps of swapping a[j] and a[j + 1] in order, so no value '
          'is lost.',
      codeLines: ['// swap a[j] and a[j + 1]', '// no value may be lost'],
      options: [
        'a[j + 1] = temp',
        'temp = a[j]',
        'a[j] = a[j + 1]',
        'Check a[j] > a[j + 1]',
      ],
      correctOrder: [3, 1, 2, 0],
      explanation:
          'Check first. Save a[j] in temp, then overwrite it, then put temp '
          'in the other place. Otherwise a value is lost.',
      skill: 'Swap and compare',
    ),
  ],
);
