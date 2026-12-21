import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are always ['True', 'False'], so correctIndex 0 = True, 1 = False.
//
// Hand trace of the code:
//   pass 1: i=0 -> sum = 0 + 0 = 0, i = 1
//   pass 2: i=1 -> sum = 0 + 1 = 1, i = 2
//   pass 3: i=2 -> sum = 1 + 2 = 3, i = 3
//   i < 3 is now false, so the loop ends with sum = 3.
const Drill loopsFlipDrill = Drill(
  id: 'loops_flip',
  topicId: 'loops',
  type: DrillType.flip,
  title: 'Will it loop again?',
  timeLimitSeconds: 45,
  codeLines: [
    'int i = 0;',
    'int sum = 0;',
    'while (i < 3) {',
    '  sum = sum + i;',
    '  i++;',
    '}',
  ],
  steps: [
    DrillStep(
      instruction: 'The loop body will run.',
      variables: {'i': '0', 'sum': '0'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: 'i is 0 and 0 < 3 is true, so the body runs.',
      skill: 'Loop condition',
    ),
    DrillStep(
      instruction: 'After this pass, sum will be 3.',
      variables: {'i': '2', 'sum': '1'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: 'sum = sum + i = 1 + 2 = 3.',
      skill: 'Loop variable update',
    ),
    DrillStep(
      instruction: 'The loop body will run again.',
      variables: {'i': '3', 'sum': '3'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: 'i is 3 and 3 < 3 is false, so the loop stops.',
      skill: 'Loop termination',
    ),
    DrillStep(
      instruction: 'The final value of sum is 6.',
      variables: {'i': '3', 'sum': '3', 'loop': 'ended'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation: 'The passes added 0, 1 and 2. So sum is 3, not 6.',
      skill: 'Loop variable update',
    ),
  ],
);
