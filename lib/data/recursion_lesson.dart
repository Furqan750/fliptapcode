import '../models/lesson.dart';
import '../models/lesson_card.dart';
import 'shared_code.dart';
import 'trace_helper.dart';

final Lesson recursionLesson = Lesson(
  id: 'recursion_lesson',
  topicId: 'recursion',
  title: 'Recursion and call stack',
  cards: [
    LessonCard(
      title: 'What is recursion?',
      text:
          'A recursive function calls itself to solve a smaller problem. It '
          'needs a base case, which is an answer that needs no more calls. '
          'Without a base case it never stops.',
      codeLines: const [
        'void countdown(int n) {',
        '  if (n == 0) return;',
        '  print(n);',
        '  countdown(n - 1);',
        '}',
      ],
      // we call countdown(3)
      trace: [
        traceStep(1, 'Call countdown(3). Check 3 == 0: false', 'n=3'),
        traceStep(2, 'Print 3', 'n=3; printed=3'),
        traceStep(3, 'Call countdown(2), a smaller problem', 'n=3; printed=3'),
        traceStep(
          1,
          'A new call starts with n = 2. Check 2 == 0: false',
          'n=2; printed=3',
        ),
        traceStep(2, 'Print 2', 'n=2; printed=3 2'),
        traceStep(3, 'Call countdown(1)', 'n=2; printed=3 2'),
        traceStep(
          1,
          'A new call starts with n = 1. Check 1 == 0: false',
          'n=1; printed=3 2',
        ),
        traceStep(2, 'Print 1', 'n=1; printed=3 2 1'),
        traceStep(3, 'Call countdown(0)', 'n=1; printed=3 2 1'),
        traceStep(
          1,
          'A new call starts with n = 0. Check 0 == 0: true, so it returns. '
              'This is the base case',
          'n=0; printed=3 2 1',
        ),
      ],
    ),
    LessonCard(
      title: 'The call stack',
      text:
          'Every call waits on a pile called the call stack. A new call goes '
          'on top. Only the top call is running, and the calls below it '
          'must wait.',
      codeLines: factCodeLines,
      // we call fact(3); the stack is listed from bottom to top
      trace: [
        traceStep(1, 'Call fact(3). Check 3 <= 1: false', 'stack=fact(3)'),
        traceStep(
          2,
          'fact(3) needs fact(2) first, so it waits',
          'stack=fact(3)',
        ),
        traceStep(
          1,
          'fact(2) starts on top. Check 2 <= 1: false',
          'stack=fact(3), fact(2)',
        ),
        traceStep(
          2,
          'fact(2) needs fact(1) first, so it waits',
          'stack=fact(3), fact(2)',
        ),
        traceStep(
          1,
          'fact(1) starts on top. Check 1 <= 1: true, base case',
          'stack=fact(3), fact(2), fact(1)',
        ),
      ],
    ),
    LessonCard(
      title: 'Returning values',
      text:
          'When the base case returns, the answers travel back down the '
          'stack. Each waiting call finishes its calculation, returns, and '
          'is removed from the top.',
      codeLines: factCodeLines,
      trace: [
        traceStep(
          1,
          'fact(1) hits the base case and returns 1',
          'stack=fact(3), fact(2), fact(1); returned=1',
        ),
        traceStep(
          2,
          'fact(1) is removed. fact(2) calculates 2 * 1 = 2 and returns 2',
          'stack=fact(3), fact(2); returned=2',
        ),
        traceStep(
          2,
          'fact(2) is removed. fact(3) calculates 3 * 2 = 6 and returns 6',
          'stack=fact(3); returned=6',
        ),
        traceStep(
          2,
          'fact(3) is removed. The stack is empty and the final answer is 6',
          'stack=empty; answer=6',
        ),
      ],
    ),
    LessonCard(
      title: 'No base case, no end',
      text:
          'If the calls never reach the base case, the stack keeps growing '
          'until the program crashes. This is called a stack overflow. Every '
          'call must move closer to the base case.',
      codeLines: const [
        'int sumTo(int n) {',
        '  if (n == 0) return 0;',
        '  return n + sumTo(n - 1);',
        '}',
      ],
      // we call sumTo(-1)
      trace: [
        traceStep(1, 'Call sumTo(-1). Check -1 == 0: false', 'n=-1'),
        traceStep(
          2,
          'It calls sumTo(-2), which is further away from 0',
          'n=-1',
        ),
        traceStep(1, 'sumTo(-2) starts. Check -2 == 0: false', 'n=-2'),
        traceStep(2, 'It calls sumTo(-3), even further from 0', 'n=-2'),
        traceStep(1, 'sumTo(-3) starts. -3 == 0 is false again', 'n=-3'),
        traceStep(
          2,
          'The calls never reach 0, so the stack overflows and the program '
              'crashes. Fix: use n <= 0',
          'n=-3',
        ),
      ],
    ),
  ],
);
