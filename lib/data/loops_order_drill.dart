import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are stored shuffled. correctOrder lists option indexes in the
// order they should end up.
const Drill loopsOrderDrill = Drill(
  id: 'loops_order',
  topicId: 'loops',
  type: DrillType.order,
  title: 'Order the steps',
  timeLimitSeconds: 60,
  codeLines: [], // every step shows its own code
  steps: [
    DrillStep(
      instruction: 'Put one full pass of for (int i = 0; i < 3; i++) { print(i); } in order.',
      codeLines: ['for (int i = 0; i < 3; i++) {', '  print(i);', '}'],
      options: ['Check i < 3', 'i++', 'int i = 0', 'print(i)'],
      correctOrder: [2, 0, 3, 1],
      explanation:
          'The start (i = 0) runs once. Then check, print, and i++ last.',
      skill: 'Loop variable update',
    ),
    DrillStep(
      instruction:
          'Put what happens when the last pass ends (i was 2) in order.',
      codeLines: ['for (int i = 0; i < 3; i++) {', '  print(i);', '}'],
      options: [
        'Continue after the loop',
        'i++ makes i equal 3',
        'Check i < 3 is false',
        'Last pass ends',
      ],
      correctOrder: [3, 1, 2, 0],
      explanation: 'i becomes 3, then 3 < 3 is false, so the loop is left.',
      skill: 'Loop termination',
    ),
    DrillStep(
      instruction: 'Put the steps that add 1 + 2 + 3 in order.',
      codeLines: [
        'int sum = 0;',
        'for (int i = 1; i <= 3; i++) {',
        '  sum = sum + i;',
        '}',
        'print(sum);',
      ],
      options: [
        'Print sum',
        'Add i to sum',
        'Start with sum = 0',
        'Loop i from 1 to 3',
      ],
      correctOrder: [2, 3, 1, 0],
      explanation:
          'Start sum at 0, loop, add i each pass, and print at the end.',
      skill: 'Loop variable update',
    ),
    DrillStep(
      instruction: 'Put the steps of a countdown loop in order.',
      codeLines: ['int n = 3;', 'while (n > 0) {', '  work(n);', '  n--;', '}'],
      options: [
        'Decrease n by 1',
        'Set n = 3',
        'Do work with n',
        'Check n > 0',
      ],
      correctOrder: [1, 3, 2, 0],
      explanation:
          'Set n, check it, do the work, then decrease n and check again.',
      skill: 'Loop condition',
    ),
  ],
);
