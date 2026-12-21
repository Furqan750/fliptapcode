import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import 'shared_code.dart';

// Options are always ['True', 'False'], so correctIndex 0 = True, 1 = False.
// The variables are the state BEFORE the statement in the question.
// The list is always a = [2, 4, 7, 9, 12, 15, 20].
const String _list = '[2, 4, 7, 9, 12, 15, 20]';

const Drill searchingFlipDrill = Drill(
  id: 'searching_flip',
  topicId: 'searching',
  type: DrillType.flip,
  title: 'True or false search?',
  timeLimitSeconds: 45,
  codeLines: binarySearchCodeLines,
  steps: [
    DrillStep(
      instruction: 'mid will be 3.',
      variables: {'a': _list, 'low': '0', 'high': '6', 'target': '9'},
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: 'mid = (0 + 6) ~/ 2 = 3.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Next, low becomes 4.',
      variables: {
        'a': _list,
        'low': '0',
        'high': '6',
        'mid': '3',
        'target': '4',
      },
      options: ['True', 'False'],
      correctIndex: 1,
      explanation:
          'a[3] is 9, which is bigger than 4. So the target is on the left '
          'and high becomes 2.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'Next, low becomes 4.',
      variables: {
        'a': _list,
        'low': '0',
        'high': '6',
        'mid': '3',
        'target': '15',
      },
      options: ['True', 'False'],
      correctIndex: 0,
      explanation: '9 < 15, so the target is on the right. low = mid + 1 = 4.',
      skill: 'Binary search',
    ),
    DrillStep(
      instruction: 'This check returns 5.',
      variables: {'a': _list, 'low': '4', 'high': '6', 'target': '20'},
      options: ['True', 'False'],
      correctIndex: 1,
      explanation:
          'mid is 5, but a[5] is 15, not 20. So low becomes 6 and the '
          'search goes on.',
      skill: 'Binary search',
    ),
  ],
);
