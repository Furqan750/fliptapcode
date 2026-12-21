import '../models/lesson.dart';
import '../models/lesson_card.dart';
import 'shared_code.dart';
import 'trace_helper.dart';

// Example tree used everywhere: 8 is the root, its children are 3 (left) and
// 10 (right), and the children of 3 are 1 (left) and 6 (right).
final Lesson structuresLesson = Lesson(
  id: 'structures_lesson',
  topicId: 'structures',
  title: 'Data structures',
  cards: [
    LessonCard(
      title: 'Binary search tree',
      text:
          'In a binary search tree, smaller values go left and bigger values '
          'go right. To search, compare with a node and go left or right, '
          'never both. Example tree: 8 on top, 3 and 10 below it, and 1 and '
          '6 below 3.',
      codeLines: bstFindCodeLines,
      // we call find(root, 6)
      trace: [
        traceStep(
          1,
          'Start at the root, node 8. It is not null',
          'node=8; target=6',
        ),
        traceStep(2, '8 is not 6', 'node=8; target=6'),
        traceStep(3, '6 < 8 is true, so go left to node 3', 'node=8; target=6'),
        traceStep(1, 'Now the node is 3. It is not null', 'node=3; target=6'),
        traceStep(2, '3 is not 6', 'node=3; target=6'),
        traceStep(
          3,
          '6 < 3 is false, so we do not go left',
          'node=3; target=6',
        ),
        traceStep(4, 'Go right to node 6', 'node=3; target=6'),
        traceStep(1, 'Now the node is 6. It is not null', 'node=6; target=6'),
        traceStep(
          2,
          '6 == 6, so return this node. We only visited 8, 3 and 6',
          'node=6; target=6; answer=found 6',
        ),
      ],
    ),
    LessonCard(
      title: 'Walking a tree in order',
      text:
          'To visit a tree in order, go left first, then visit the node, '
          'then go right. On a search tree this prints the values from '
          'smallest to biggest. It is recursion again, with two recursive '
          'calls.',
      codeLines: const [
        'void inorder(Node? node) {',
        '  if (node == null) return;',
        '  inorder(node.left);',
        '  print(node.value);',
        '  inorder(node.right);',
        '}',
      ],
      // we call inorder(root)
      trace: [
        traceStep(2, 'inorder(8) goes left to node 3', 'node=8; printed=none'),
        traceStep(2, 'inorder(3) goes left to node 1', 'node=3; printed=none'),
        traceStep(
          2,
          'inorder(1) goes left, but there is nothing there (null), so that '
              'call returns at once',
          'node=1; printed=none',
        ),
        traceStep(3, 'Now inorder(1) prints 1', 'node=1; printed=1'),
        traceStep(
          3,
          'Node 1 has no right child, so it is done. Back in node 3 the left '
              'side is finished, so it prints 3',
          'node=3; printed=1 3',
        ),
        traceStep(4, 'Node 3 now goes right to node 6', 'node=3; printed=1 3'),
        traceStep(
          3,
          'Node 6 has no left child, so it prints 6',
          'node=6; printed=1 3 6',
        ),
        traceStep(
          3,
          'Node 6 is done, so node 3 is done. Back in node 8 the left side is '
              'finished, so it prints 8',
          'node=8; printed=1 3 6 8',
        ),
        traceStep(
          4,
          'Node 8 now goes right to node 10',
          'node=8; printed=1 3 6 8',
        ),
        traceStep(
          3,
          'Node 10 has no left child, so it prints 10. The values came out '
              'sorted',
          'node=10; printed=1 3 6 8 10',
        ),
      ],
    ),
    LessonCard(
      title: 'Min-heap',
      text:
          'A min-heap is a tree stored in a list where every parent is '
          'smaller than its children, so the smallest value is always at the '
          'top. To add a value, put it at the end and swap it upwards while '
          'it is smaller than its parent. The parent of position i is at '
          '(i - 1) ~/ 2.',
      codeLines: heapInsertCodeLines,
      // heap = [3, 5, 8, 9], we insert 2
      trace: [
        traceStep(
          1,
          'Add 2 at the end of the heap',
          'heap=[3, 5, 8, 9, 2]; value=2',
        ),
        traceStep(
          2,
          'i is the position of 2, which is 4',
          'heap=[3, 5, 8, 9, 2]; i=4',
        ),
        traceStep(
          3,
          'The parent position is (4 - 1) ~/ 2 = 1 and it holds 5. '
              '2 < 5 is true',
          'heap=[3, 5, 8, 9, 2]; i=4',
        ),
        traceStep(4, 'Swap 2 with its parent 5', 'heap=[3, 2, 8, 9, 5]; i=4'),
        traceStep(
          5,
          'i becomes the parent position, 1',
          'heap=[3, 2, 8, 9, 5]; i=1',
        ),
        traceStep(
          3,
          'The parent position is 0 and it holds 3. 2 < 3 is true',
          'heap=[3, 2, 8, 9, 5]; i=1',
        ),
        traceStep(4, 'Swap 2 with its parent 3', 'heap=[2, 3, 8, 9, 5]; i=1'),
        traceStep(5, 'i becomes 0', 'heap=[2, 3, 8, 9, 5]; i=0'),
        traceStep(
          3,
          'i > 0 is false, so we stop. The smallest value, 2, is on top',
          'heap=[2, 3, 8, 9, 5]; i=0',
        ),
      ],
    ),
    LessonCard(
      title: 'Hash table',
      text:
          'A hash table stores a value at a position found by a calculation, '
          'such as key % size. This makes finding a key very fast. If two '
          'keys land in the same position, that is a collision, and we keep '
          'them together in a small list.',
      codeLines: const [
        'int size = 5;',
        'int index(int key) {',
        '  return key % size;',
        '}',
        '// buckets: one small list for each position',
      ],
      // we insert the keys 12, 8 and 17
      trace: [
        traceStep(
          0,
          'The table has 5 positions, 0 to 4, and all are empty',
          'size=5; buckets=empty',
        ),
        traceStep(
          2,
          'Insert 12: 12 % 5 = 2, so it goes to position 2',
          'key=12; index=2; buckets=2:[12]',
        ),
        traceStep(
          2,
          'Insert 8: 8 % 5 = 3, so it goes to position 3',
          'key=8; index=3; buckets=2:[12] 3:[8]',
        ),
        traceStep(
          2,
          'Insert 17: 17 % 5 = 2. Position 2 is already used. This is a '
              'collision',
          'key=17; index=2; buckets=2:[12] 3:[8]',
        ),
        traceStep(
          4,
          'Both 12 and 17 are kept together in the list at position 2',
          'key=17; index=2; buckets=2:[12, 17] 3:[8]',
        ),
        traceStep(
          2,
          'To find 17 later, calculate 17 % 5 = 2 and look only at position 2',
          'key=17; index=2; buckets=2:[12, 17] 3:[8]',
        ),
      ],
    ),
  ],
);
