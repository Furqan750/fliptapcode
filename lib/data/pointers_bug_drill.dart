import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';

// Each step has its own code. correctIndex is the 0-based line with the bug.
const Drill pointersBugDrill = Drill(
  id: 'pointers_bug',
  topicId: 'pointers',
  type: DrillType.bug,
  title: 'Find the pointer bug',
  timeLimitSeconds: 60,
  codeLines: [], // every step has its own code
  steps: [
    DrillStep(
      instruction: 'Goal: print every value of a linked list.',
      codeLines: [
        'Node? p = head;',
        'while (p != null) {',
        '  print(p.value);',
        '  p = p;',
        '}',
      ],
      correctIndex: 3,
      explanation:
          'p never moves, so the loop runs forever. It should be p = p.next.',
      skill: 'Pointer movement',
    ),
    DrillStep(
      instruction: 'Goal: remove node 2 from the chain 1 → 2 → 3.',
      codeLines: [
        'Node p = head;',
        'p.next = p.next;',
        '// the chain should now be 1 → 3',
      ],
      correctIndex: 1,
      explanation:
          'p.next = p.next changes nothing. It should be p.next = p.next.next.',
      skill: 'Pointer re-linking',
    ),
    DrillStep(
      instruction:
          'Goal: find the node that holds 3, even if the chain has no 3.',
      codeLines: [
        'Node? p = head;',
        'while (p.value != 3) {',
        '  p = p.next;',
        '}',
      ],
      correctIndex: 1,
      explanation:
          'If 3 is missing, p becomes null and p.value crashes. '
          'Check p != null first.',
      skill: 'Null check',
    ),
    DrillStep(
      instruction: 'Goal: swap the first and last values of the list a.',
      codeLines: [
        'int left = 0;',
        'int right = a.length;',
        'int temp = a[left];',
        'a[left] = a[right];',
        'a[right] = temp;',
      ],
      correctIndex: 1,
      explanation:
          'The last position is a.length - 1. a[a.length] does not exist.',
      skill: 'Pointer movement',
    ),
  ],
);
