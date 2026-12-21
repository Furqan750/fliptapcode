import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Each step has its own code. correctIndex is the 0-based line with the bug.
const Drill recursionBugDrill = Drill(
  id: 'recursion_bug',
  topicId: 'recursion',
  type: DrillType.bug,
  title: 'Find the recursion bug',
  timeLimitSeconds: 60,
  codeLines: [], // every step has its own code
  steps: [
    DrillStep(
      instruction: 'Goal: sumTo(3) should return 3 + 2 + 1 = 6.',
      codeLines: [
        'int sumTo(int n) {',
        '  if (n == 0) return 1;',
        '  return n + sumTo(n - 1);',
        '}',
      ],
      correctIndex: 1,
      explanation:
          'The base case must return 0. Returning 1 makes the result 7.',
      skill: 'Recursive base case',
    ),
    DrillStep(
      instruction: 'Goal: count down from n to 1, then stop.',
      codeLines: [
        'void countdown(int n) {',
        '  if (n == 0) return;',
        '  print(n);',
        '  countdown(n + 1);',
        '}',
      ],
      correctIndex: 3,
      explanation:
          'n + 1 moves away from the base case, so it never stops. '
          'It should be n - 1.',
      skill: 'Recursive step',
    ),
    DrillStep(
      instruction: 'Goal: fact(n) should return n * (n - 1) * ... * 1.',
      codeLines: [
        'int fact(int n) {',
        '  if (n <= 1) return 1;',
        '  return n + fact(n - 1);',
        '}',
      ],
      correctIndex: 2,
      explanation: 'It must multiply (n * fact(n - 1)), not add.',
      skill: 'Return value',
    ),
    DrillStep(
      instruction: 'Goal: add up all the items of the list a from position i to the end.',
      codeLines: [
        'int total(List<int> a, int i) {',
        '  if (i == a.length) return 0;',
        '  return a[i] + total(a, i);',
        '}',
      ],
      correctIndex: 2,
      explanation:
          'It must call total(a, i + 1). With i unchanged, the base case is '
          'never reached.',
      skill: 'Recursive step',
    ),
  ],
);
