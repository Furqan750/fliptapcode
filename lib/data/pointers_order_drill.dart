import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Options are stored shuffled. correctOrder lists option indexes in the
// order they should end up.
const Drill pointersOrderDrill = Drill(
  id: 'pointers_order',
  topicId: 'pointers',
  type: DrillType.order,
  title: 'Order the pointer steps',
  timeLimitSeconds: 60,
  codeLines: [], // every step shows its own context
  steps: [
    DrillStep(
      instruction:
          'Put the steps to walk a linked list and print every value in order.',
      codeLines: ['// chain: head → 4 → 9 → null', '// goal: print 4, then 9'],
      options: [
        'Move p = p.next',
        'Start with p = head',
        'Check p is not null',
        'print(p.value)',
      ],
      correctOrder: [1, 2, 3, 0],
      explanation:
          'Start at the head, check there is a node, print it, then move on. '
          'Then the check runs again.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction:
          'Put the steps to add a new node at the front of a chain in order.',
      codeLines: ['// chain: head → 5 → 7 → null', '// goal: head → 3 → 5 → 7'],
      options: [
        'Set head = newNode',
        'Set newNode.next = head',
        'Create newNode',
        'Print head.value to check',
      ],
      correctOrder: [2, 1, 0, 3],
      explanation:
          'Link newNode to the old chain first. If head is moved first, the '
          'old chain is lost.',
      skill: 'Pointer re-linking',
    ),
    DrillStep(
      instruction: 'Put the steps of the two-pointer loop in order.',
      codeLines: [
        'List<int> a = [1, 3, 5, 7, 9];',
        '// goal: scan from both ends',
      ],
      options: [
        'Check left < right',
        'Move right back by 1',
        'Set left = 0 and right = last position',
        'Move left forward by 1',
      ],
      correctOrder: [2, 0, 3, 1],
      explanation:
          'Set both pointers first, check they have not met, then move left '
          'and right towards each other.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'Put the steps to remove the node after p in order.',
      codeLines: [
        '// chain: head → 1 → 2 → 3 → null',
        '// goal: remove node 2',
      ],
      options: [
        'Set p.next = p.next.next',
        'Check p.next is not null',
        'Point p at the node before the one to remove',
        'The chain now skips the removed node',
      ],
      correctOrder: [2, 1, 0, 3],
      explanation:
          'Find the node before, check p.next is not null so p.next.next '
          'cannot crash, then re-link.',
      skill: 'Pointer re-linking',
    ),
  ],
);
