import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Each step has its own code. correctIndex is the 0-based line with the bug.
const Drill loopsBugDrill = Drill(
  id: 'loops_bug',
  topicId: 'loops',
  type: DrillType.bug,
  title: 'Find the bug',
  timeLimitSeconds: 60,
  codeLines: [], // every step has its own code
  steps: [
    DrillStep(
      instruction: 'Goal: print 3, 2, 1 and then stop.',
      codeLines: [
        'int n = 3;',
        'while (n > 0) {',
        '  print(n);',
        '  n++;',
        '}',
      ],
      correctIndex: 3,
      explanation:
          'n++ makes n bigger, so n > 0 is always true. It should be n--.',
      skill: 'Loop termination',
    ),
    DrillStep(
      instruction: 'Goal: add the numbers 1 to 4.',
      codeLines: [
        'int sum = 0;',
        'for (int i = 1; i < 4; i++) {',
        '  sum = sum + i;',
        '}',
      ],
      correctIndex: 1,
      explanation:
          'i < 4 stops before 4, so sum is 6 instead of 10. Use i <= 4.',
      skill: 'Off-by-one',
    ),
    DrillStep(
      instruction: 'Goal: print every item of a list that has 5 items.',
      codeLines: [
        'for (int i = 0; i <= items.length; i++) {',
        '  print(items[i]);',
        '}',
      ],
      correctIndex: 0,
      explanation: 'i <= 5 reaches index 5, but the last index is 4. Use i < items.length.',
      skill: 'Off-by-one',
    ),
    DrillStep(
      instruction: 'Goal: add only the even numbers from 0 to 4.',
      codeLines: [
        'int total = 0;',
        'for (int i = 0; i < 5; i++) {',
        '  if (i % 2 == 1) {',
        '    total += i;',
        '  }',
        '}',
      ],
      correctIndex: 2,
      explanation: 'i % 2 == 1 picks the odd numbers. Even numbers need == 0.',
      skill: 'Loop condition',
    ),
  ],
);
