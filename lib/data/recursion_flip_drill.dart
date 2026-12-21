import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import 'shared_code.dart';

// Options are always ['True', 'False'], so correctIndex 0 = True, 1 = False.
const Drill recursionFlipDrill = Drill(
  id: 'recursion_flip',
  topicId: 'recursion',
  type: DrillType.flip,
  title: 'True or false call?',
  timeLimitSeconds: 45,
  codeLines: factCodeLines,
  steps: [
    DrillStep(
      instruction: 'fact(3) will call fact(2).',
      variables: {'n': '3'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: '3 <= 1 is false, so fact(3) returns 3 * fact(2).',
      skill: 'Call stack',
    ),
    DrillStep(
      instruction: 'fact(1) will call fact(0).',
      variables: {'n': '1'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: '1 <= 1 is the base case, so fact(1) returns 1 at once.',
      skill: 'Recursive base case',
    ),
    DrillStep(
      instruction:
          'While fact(1) is running, fact(3) and fact(2) are both still '
          'waiting on the stack.',
      variables: {'n': '3'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation:
          'fact(3) called fact(2), which called fact(1). Both below it '
          'wait for its answer.',
      skill: 'Call stack',
    ),
    DrillStep(
      instruction: 'fact(4) returns 12.',
      variables: {'n': '4'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: '4 * 3 * 2 * 1 = 24, not 12.',
      skill: 'Return value',
    ),
  ],
);
