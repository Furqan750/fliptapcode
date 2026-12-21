import '../models/lesson.dart';
import '../models/lesson_card.dart';
import '../models/trace_step.dart';

// Short helper so every trace step fits on one line below.
// line = 0-based code line, vars = variable values AFTER the step.
TraceStep _t(int line, String note, Map<String, String> vars) {
  return TraceStep(line: line, note: note, variables: vars);
}

final Lesson loopsLesson = Lesson(
  id: 'loops_lesson',
  topicId: 'loops',
  title: 'Loops and termination',
  cards: [
    LessonCard(
      title: 'What is a loop?',
      text:
          'A loop repeats some code again and again. Before every round, it '
          'checks a condition. If the condition is true, the code runs again. '
          'If it is false, the loop ends.',
      codeLines: const [
        'int i = 0;',
        'while (i < 3) {',
        '  print(i);',
        '  i++;',
        '}',
      ],
      trace: [
        _t(0, 'Start with i = 0', {'i': '0'}),
        _t(1, 'Check 0 < 3: true, so go into the loop', {'i': '0'}),
        _t(2, 'Print 0', {'i': '0'}),
        _t(3, 'i++ makes i equal 1', {'i': '1'}),
        _t(1, 'Check 1 < 3: true', {'i': '1'}),
        _t(2, 'Print 1', {'i': '1'}),
        _t(3, 'i++ makes i equal 2', {'i': '2'}),
        _t(1, 'Check 2 < 3: true', {'i': '2'}),
        _t(2, 'Print 2', {'i': '2'}),
        _t(3, 'i++ makes i equal 3', {'i': '3'}),
        _t(1, 'Check 3 < 3: false, so the loop ends', {'i': '3'}),
      ],
    ),
    LessonCard(
      title: 'Why loops must end',
      text:
          'Something inside the loop must change so that the condition '
          'becomes false one day. Here n goes down by one each round until '
          'n > 0 is false. If n-- was missing, n would stay 3 forever. '
          'That is an infinite loop.',
      codeLines: const [
        'int n = 3;',
        'while (n > 0) {',
        '  print(n);',
        '  n--;',
        '}',
      ],
      trace: [
        _t(0, 'Start with n = 3', {'n': '3'}),
        _t(1, 'Check 3 > 0: true', {'n': '3'}),
        _t(2, 'Print 3', {'n': '3'}),
        _t(3, 'n-- makes n equal 2', {'n': '2'}),
        _t(1, 'Check 2 > 0: true', {'n': '2'}),
        _t(2, 'Print 2', {'n': '2'}),
        _t(3, 'n-- makes n equal 1', {'n': '1'}),
        _t(1, 'Check 1 > 0: true', {'n': '1'}),
        _t(2, 'Print 1', {'n': '1'}),
        _t(3, 'n-- makes n equal 0', {'n': '0'}),
        _t(1, 'Check 0 > 0: false, so the loop ends', {'n': '0'}),
      ],
    ),
    LessonCard(
      title: 'Tracing a sum',
      text:
          'To trace a loop, write down every variable after every line. '
          'This loop adds 0 + 1 + 2. Watch how sum grows.',
      codeLines: const [
        'int i = 0;',
        'int sum = 0;',
        'while (i < 3) {',
        '  sum = sum + i;',
        '  i++;',
        '}',
      ],
      trace: [
        _t(0, 'Start with i = 0', {'i': '0'}),
        _t(1, 'Start with sum = 0', {'i': '0', 'sum': '0'}),
        _t(2, 'Check 0 < 3: true', {'i': '0', 'sum': '0'}),
        _t(3, 'sum = 0 + 0 = 0', {'i': '0', 'sum': '0'}),
        _t(4, 'i++ makes i equal 1', {'i': '1', 'sum': '0'}),
        _t(2, 'Check 1 < 3: true', {'i': '1', 'sum': '0'}),
        _t(3, 'sum = 0 + 1 = 1', {'i': '1', 'sum': '1'}),
        _t(4, 'i++ makes i equal 2', {'i': '2', 'sum': '1'}),
        _t(2, 'Check 2 < 3: true', {'i': '2', 'sum': '1'}),
        _t(3, 'sum = 1 + 2 = 3', {'i': '2', 'sum': '3'}),
        _t(4, 'i++ makes i equal 3', {'i': '3', 'sum': '3'}),
        _t(2, 'Check 3 < 3: false, so the loop ends. The final sum is 3', {
          'i': '3',
          'sum': '3',
        }),
      ],
    ),
    LessonCard(
      title: 'The off-by-one mistake',
      text:
          'A list with 3 items has valid positions 0, 1 and 2. Using <= '
          'instead of < makes the loop run one time too many. This is the '
          'most common loop bug in exams.',
      codeLines: const [
        'for (int i = 0; i <= items.length; i++) {',
        '  print(items[i]);',
        '}',
      ],
      trace: [
        _t(1, 'i = 0: prints items[0], fine', {'i': '0'}),
        _t(1, 'i = 1: prints items[1], fine', {'i': '1'}),
        _t(1, 'i = 2: prints items[2], fine', {'i': '2'}),
        _t(
          1,
          'i = 3: 3 <= 3 is true, but items[3] does not exist. '
          'The program crashes',
          {'i': '3'},
        ),
        _t(
          0,
          'Fix: write i < items.length, so the loop stops when i becomes 3',
          {'i': '3'},
        ),
      ],
    ),
  ],
);
