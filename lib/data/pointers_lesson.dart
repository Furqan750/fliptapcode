import '../models/lesson.dart';
import '../models/lesson_card.dart';
import '../models/trace_step.dart';

// Short helper so every trace step fits on one line below.
// line = 0-based code line, vars = variable values AFTER the step.
TraceStep _t(int line, String note, Map<String, String> vars) {
  return TraceStep(line: line, note: note, variables: vars);
}

final Lesson pointersLesson = Lesson(
  id: 'pointers_lesson',
  topicId: 'pointers',
  title: 'Pointers and references',
  cards: [
    LessonCard(
      title: 'What is a pointer?',
      text:
          'A pointer is a variable that remembers a position, like a place '
          'in a list or a node in a chain. Moving the pointer does not change '
          'the data. It only changes where you are looking.',
      codeLines: const [
        'List<int> a = [5, 8, 2, 9];',
        'int p = 0;',
        'p = p + 2;',
        'print(a[p]);',
      ],
      trace: [
        _t(0, 'Make a list with 4 items at positions 0 to 3', {
          'a': '[5, 8, 2, 9]',
        }),
        _t(1, 'p points at position 0, which holds 5', {
          'a': '[5, 8, 2, 9]',
          'p': '0',
        }),
        _t(2, 'Move p forward by 2, so p = 2', {'a': '[5, 8, 2, 9]', 'p': '2'}),
        _t(3, 'a[2] holds 2, so it prints 2', {'a': '[5, 8, 2, 9]', 'p': '2'}),
      ],
    ),
    LessonCard(
      title: 'Two pointers moving inward',
      text:
          'Two pointers can start at opposite ends of a list and walk '
          'towards each other. The loop ends when they meet. This lets you '
          'scan a list from both sides at the same time.',
      codeLines: const [
        'List<int> a = [1, 3, 5, 7, 9];',
        'int left = 0;',
        'int right = a.length - 1;',
        'while (left < right) {',
        '  left++;',
        '  right--;',
        '}',
      ],
      trace: [
        _t(0, 'Make a list with 5 items', {'a': '[1, 3, 5, 7, 9]'}),
        _t(1, 'left starts at the first position', {'left': '0'}),
        _t(2, 'right starts at the last position, 5 - 1 = 4', {
          'left': '0',
          'right': '4',
        }),
        _t(3, 'Check 0 < 4: true', {'left': '0', 'right': '4'}),
        _t(4, 'left moves forward to 1', {'left': '1', 'right': '4'}),
        _t(5, 'right moves back to 3', {'left': '1', 'right': '3'}),
        _t(3, 'Check 1 < 3: true', {'left': '1', 'right': '3'}),
        _t(4, 'left moves forward to 2', {'left': '2', 'right': '3'}),
        _t(5, 'right moves back to 2', {'left': '2', 'right': '2'}),
        _t(3, 'Check 2 < 2: false. The pointers met, so the loop ends', {
          'left': '2',
          'right': '2',
        }),
      ],
    ),
    LessonCard(
      title: 'References and linked nodes',
      text:
          'A node holds a value and a reference called next that points to '
          'the following node. Following next is how we walk along a chain. '
          'Walking never copies a node: p and a point at the very same node.',
      codeLines: const [
        'Node a = Node(1);',
        'Node b = Node(2);',
        'a.next = b;',
        'Node? p = a;',
        'p = p.next;',
        'print(p.value);',
      ],
      trace: [
        _t(0, 'Make node a holding 1. Its next is null', {'a': '1 → null'}),
        _t(1, 'Make node b holding 2. Its next is null', {
          'a': '1 → null',
          'b': '2 → null',
        }),
        _t(2, 'a.next = b links the chain, so a is now 1 → 2', {
          'a': '1 → 2 → null',
          'b': '2 → null',
        }),
        _t(3, 'p points at the same node as a. No copy is made', {
          'a': '1 → 2 → null',
          'b': '2 → null',
          'p': 'node 1',
        }),
        _t(4, 'p = p.next moves p to node 2', {
          'a': '1 → 2 → null',
          'b': '2 → null',
          'p': 'node 2',
        }),
        _t(5, 'Print 2', {'a': '1 → 2 → null', 'b': '2 → null', 'p': 'node 2'}),
      ],
    ),
    LessonCard(
      title: 'Re-linking to skip a node',
      text:
          'To remove a node, make the node before it skip over it with '
          'p.next = p.next.next. After that, nothing points to the removed '
          'node. If p.next is null, p.next.next would crash, so check for '
          'null first.',
      codeLines: const [
        '// chain: 1 → 2 → 3 → null',
        'Node p = head;',
        'p.next = p.next.next;',
        '// chain is now 1 → 3 → null',
      ],
      trace: [
        _t(0, 'The chain is 1 → 2 → 3 → null', {'head': '1 → 2 → 3 → null'}),
        _t(1, 'p points at the first node, which holds 1', {
          'head': '1 → 2 → 3 → null',
          'p': 'node 1',
        }),
        _t(
          2,
          'p.next is node 2, so p.next.next is node 3. '
          'Set p.next to node 3',
          {'head': '1 → 3 → null', 'p': 'node 1'},
        ),
        _t(3, 'The chain is now 1 → 3. Nothing points to node 2 any more', {
          'head': '1 → 3 → null',
          'p': 'node 1',
        }),
      ],
    ),
  ],
);
