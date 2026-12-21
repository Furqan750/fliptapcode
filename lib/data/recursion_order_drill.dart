import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import 'shared_code.dart';

// Options are stored shuffled. correctOrder lists option indexes in the
// order they should end up.
const Drill recursionOrderDrill = Drill(
  id: 'recursion_order',
  topicId: 'recursion',
  type: DrillType.order,
  title: 'Order the recursion steps',
  timeLimitSeconds: 60,
  codeLines: [], // every step shows its own context
  steps: [
    DrillStep(
      instruction: 'Put these events of fact(3) in order.',
      codeLines: factCodeLines,
      options: [
        'fact(1) returns 1',
        'fact(3) calls fact(2)',
        'fact(2) returns 2',
        'fact(2) calls fact(1)',
      ],
      correctOrder: [1, 3, 0, 2],
      explanation:
          'The calls go down first (3, then 2, then 1). The answers come '
          'back up in the opposite order.',
      skill: 'Call stack',
    ),
    DrillStep(
      instruction: 'Put the steps of writing a recursive function in order.',
      codeLines: [
        '// goal: write a recursive function',
        '// example: add 1 + 2 + ... + n',
      ],
      options: [
        'Combine the answer and return it',
        'Decide the base case',
        'Return the answer for the base case',
        'Call yourself with a smaller input',
      ],
      correctOrder: [1, 2, 3, 0],
      explanation:
          'First the base case, so the calls can stop. Then the recursive '
          'call, and last the combined answer.',
      skill: 'Recursive step',
    ),
    DrillStep(
      instruction: 'Put the steps of countdown(2) in order.',
      codeLines: [
        'void countdown(int n) {',
        '  if (n == 0) return;',
        '  print(n);',
        '  countdown(n - 1);',
        '}',
      ],
      options: [
        'Print 1',
        'countdown(0) returns',
        'Print 2',
        'Call countdown(1)',
      ],
      correctOrder: [2, 3, 0, 1],
      explanation:
          'countdown(2) prints 2 and calls countdown(1). That prints 1 and '
          'calls countdown(0), which hits the base case.',
      skill: 'Recursive step',
    ),
    DrillStep(
      instruction:
          'Put what happens to the call stack when fact(2) runs in order.',
      codeLines: factCodeLines,
      options: [
        'fact(1) is removed from the stack',
        'fact(2) is put on the stack',
        'fact(1) is put on the stack',
        'fact(2) is removed from the stack',
      ],
      correctOrder: [1, 2, 0, 3],
      explanation:
          'A call goes on the stack when it starts and is removed when it '
          'returns. The newest call always leaves first.',
      skill: 'Call stack',
    ),
  ],
);
