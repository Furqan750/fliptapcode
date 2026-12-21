import '../models/lesson.dart';
import '../models/lesson_card.dart';
import 'shared_code.dart';
import 'trace_helper.dart';

final Lesson searchingLesson = Lesson(
  id: 'searching_lesson',
  topicId: 'searching',
  title: 'Searching and sorting',
  cards: [
    LessonCard(
      title: 'Linear search',
      text:
          'Linear search checks the items one by one from the start until it '
          'finds the target or reaches the end. It works on any list, but it '
          'can be slow on long lists.',
      codeLines: const [
        'int linearSearch(List<int> a, int target) {',
        '  for (int i = 0; i < a.length; i++) {',
        '    if (a[i] == target) return i;',
        '  }',
        '  return -1;',
        '}',
      ],
      // a = [6, 2, 9, 4], target = 9
      trace: [
        traceStep(
          1,
          'Look for 9 in [6, 2, 9, 4]. Start with i = 0',
          'a=[6, 2, 9, 4]; target=9; i=0',
        ),
        traceStep(2, 'a[0] is 6, not 9', 'a=[6, 2, 9, 4]; target=9; i=0'),
        traceStep(1, 'i++ makes i equal 1', 'a=[6, 2, 9, 4]; target=9; i=1'),
        traceStep(2, 'a[1] is 2, not 9', 'a=[6, 2, 9, 4]; target=9; i=1'),
        traceStep(1, 'i++ makes i equal 2', 'a=[6, 2, 9, 4]; target=9; i=2'),
        traceStep(
          2,
          'a[2] is 9, the target, so return 2',
          'a=[6, 2, 9, 4]; target=9; i=2; answer=2',
        ),
      ],
    ),
    LessonCard(
      title: 'Binary search',
      text:
          'Binary search needs a sorted list. It checks the middle item and '
          'throws away the half that cannot hold the target. It is much '
          'faster than linear search.',
      codeLines: binarySearchCodeLines,
      // a = [2, 4, 7, 9, 12, 15, 20], target = 15
      trace: [
        traceStep(
          0,
          'The sorted list is [2, 4, 7, 9, 12, 15, 20]. low starts at 0',
          'low=0; target=15',
        ),
        traceStep(
          1,
          'high starts at the last position, 6',
          'low=0; high=6; target=15',
        ),
        traceStep(2, 'Check 0 <= 6: true', 'low=0; high=6; target=15'),
        traceStep(
          3,
          'mid = (0 + 6) ~/ 2 = 3. The symbol ~/ divides and drops the '
              'decimals',
          'low=0; high=6; mid=3; target=15',
        ),
        traceStep(
          4,
          'a[3] is 9, not 15, so keep searching',
          'low=0; high=6; mid=3; target=15',
        ),
        traceStep(
          5,
          '9 < 15, so the target must be on the right. low = mid + 1 = 4',
          'low=4; high=6; mid=3; target=15',
        ),
        traceStep(2, 'Check 4 <= 6: true', 'low=4; high=6; mid=3; target=15'),
        traceStep(
          3,
          'mid = (4 + 6) ~/ 2 = 5',
          'low=4; high=6; mid=5; target=15',
        ),
        traceStep(
          4,
          'a[5] is 15, the target. Return 5',
          'low=4; high=6; mid=5; target=15; answer=5',
        ),
      ],
    ),
    LessonCard(
      title: 'Bubble sort',
      text:
          'Bubble sort compares neighbours and swaps them when they are in '
          'the wrong order. After every full pass, the biggest value has '
          'bubbled to the end.',
      codeLines: const [
        'for (int pass = 0; pass < a.length - 1; pass++) {',
        '  for (int j = 0; j < a.length - 1 - pass; j++) {',
        '    if (a[j] > a[j + 1]) {',
        '      swap(a, j, j + 1);',
        '    }',
        '  }',
        '}',
      ],
      // a = [5, 2, 4]
      trace: [
        traceStep(0, 'Pass 0 starts', 'a=[5, 2, 4]; pass=0'),
        traceStep(
          1,
          'j = 0: look at the neighbours a[0] and a[1]',
          'a=[5, 2, 4]; pass=0; j=0',
        ),
        traceStep(2, '5 > 2 is true', 'a=[5, 2, 4]; pass=0; j=0'),
        traceStep(3, 'Swap them', 'a=[2, 5, 4]; pass=0; j=0'),
        traceStep(
          1,
          'j = 1: look at the neighbours a[1] and a[2]',
          'a=[2, 5, 4]; pass=0; j=1',
        ),
        traceStep(2, '5 > 4 is true', 'a=[2, 5, 4]; pass=0; j=1'),
        traceStep(
          3,
          'Swap them. The biggest value, 5, is now at the end',
          'a=[2, 4, 5]; pass=0; j=1',
        ),
        traceStep(0, 'Pass 1 starts', 'a=[2, 4, 5]; pass=1'),
        traceStep(
          1,
          'j = 0: look at the neighbours a[0] and a[1]',
          'a=[2, 4, 5]; pass=1; j=0',
        ),
        traceStep(2, '2 > 4 is false, so no swap', 'a=[2, 4, 5]; pass=1; j=0'),
        traceStep(
          0,
          'pass becomes 2 and 2 < 2 is false. The list is sorted',
          'a=[2, 4, 5]; pass=2',
        ),
      ],
    ),
    LessonCard(
      title: 'Sorted lists only',
      text:
          'Binary search only works on a sorted list, because it uses the '
          'order to throw half the list away. On an unsorted list it can '
          'throw away the very item you want. Linear search never has this '
          'problem.',
      codeLines: binarySearchCodeLines,
      // a = [9, 2, 15, 4] is NOT sorted, target = 9
      trace: [
        traceStep(
          0,
          'The list [9, 2, 15, 4] is not sorted. The target is 9',
          'a=[9, 2, 15, 4]; low=0; target=9',
        ),
        traceStep(
          1,
          'high starts at the last position, 3',
          'a=[9, 2, 15, 4]; low=0; high=3; target=9',
        ),
        traceStep(
          3,
          'mid = (0 + 3) ~/ 2 = 1',
          'a=[9, 2, 15, 4]; low=0; high=3; mid=1; target=9',
        ),
        traceStep(
          5,
          'a[1] is 2 and 2 < 9, so the left half is thrown away, including '
              'the 9. low = 2',
          'a=[9, 2, 15, 4]; low=2; high=3; mid=1; target=9',
        ),
        traceStep(
          3,
          'mid = (2 + 3) ~/ 2 = 2',
          'a=[9, 2, 15, 4]; low=2; high=3; mid=2; target=9',
        ),
        traceStep(
          6,
          'a[2] is 15 and 15 > 9, so high = mid - 1 = 1',
          'a=[9, 2, 15, 4]; low=2; high=1; mid=2; target=9',
        ),
        traceStep(
          2,
          'Check 2 <= 1: false, the loop ends',
          'a=[9, 2, 15, 4]; low=2; high=1; target=9',
        ),
        traceStep(
          8,
          'It returns -1, but 9 was in the list. The list had to be sorted',
          'a=[9, 2, 15, 4]; answer=-1',
        ),
      ],
    ),
  ],
);
