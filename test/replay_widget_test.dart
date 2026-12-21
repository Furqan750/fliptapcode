import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/data/loops_bug_drill.dart';
import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/data/loops_order_drill.dart';
import 'package:fliptapcode/data/structures_drag_drill.dart';
import 'package:fliptapcode/main.dart';
import 'package:fliptapcode/models/drill.dart';
import 'package:fliptapcode/screens/replay_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';

/// Opens the replay on top of a first page, so "Done" has somewhere to go.
Future<void> openReplay(
  WidgetTester tester,
  Drill drill,
  List<bool> results, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReplayScreen(drill: drill, results: results),
              ),
            ),
            child: const Text('open replay'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open replay'));
  // (without settling, a test can watch an animation)
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(); // builds the page
    await tester.pump(const Duration(milliseconds: 350)); // page slid in
  }
}

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('starts on the first mistake', (tester) async {
    await openReplay(tester, loopsFlipDrill, [true, false, true, false]);

    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Mistake'), findsOneWidget);
    expect(find.text('You went wrong at step 2 of 4.'), findsOneWidget);
    expect(
      find.text('Skill to review: ${loopsFlipDrill.steps[1].skill}'),
      findsOneWidget,
    );
    expect(find.text('Correct answer'), findsOneWidget);
  });

  testWidgets('a perfect run starts on step 1 with no Jump to mistake', (
    tester,
  ) async {
    await openReplay(tester, loopsFlipDrill, [true, true, true, true]);

    expect(find.text('Perfect run! Every step was correct.'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Jump to mistake'), findsNothing);
  });

  testWidgets('steps after the last answered one are Not reached', (
    tester,
  ) async {
    await openReplay(tester, loopsFlipDrill, [true, false]);

    expect(find.text('Steps 3 to 4 were not reached.'), findsOneWidget);
    await tester.tap(find.text('Next step'));
    await tester.pump();
    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('Not reached'), findsOneWidget);
  });

  testWidgets('Back, Next, Restart and Jump to mistake work', (tester) async {
    await openReplay(tester, loopsFlipDrill, [true, true, false, true]);
    expect(find.text('Step 3 of 4'), findsOneWidget);

    await tester.tap(find.text('Next step'));
    await tester.pump();
    expect(find.text('Step 4 of 4'), findsOneWidget);
    // Next is disabled on the last step
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Next step'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Back step'));
    await tester.pump();
    expect(find.text('Step 3 of 4'), findsOneWidget);

    await tester.tap(find.text('Restart'));
    await tester.pump();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    // Back is disabled on step 1
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Back step'),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Jump to mistake'));
    await tester.pump();
    expect(find.text('Step 3 of 4'), findsOneWidget);
  });

  testWidgets('tapping a timeline circle jumps to that step', (tester) async {
    await openReplay(tester, loopsFlipDrill, [true, true, true, true]);

    await tester.tap(find.byKey(const Key('timeline_2')));
    await tester.pump();
    expect(find.text('Step 3 of 4'), findsOneWidget);
  });

  testWidgets('Done closes the screen', (tester) async {
    await openReplay(tester, loopsFlipDrill, [true, true, true, true]);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(ReplayScreen), findsNothing);
    expect(find.text('open replay'), findsOneWidget);
  });

  testWidgets('order drill lists the correct order', (tester) async {
    await openReplay(tester, loopsOrderDrill, [false, true, true, true]);

    final step = loopsOrderDrill.steps[0];
    final first = step.options[step.correctOrder[0]];
    expect(find.text('1. $first'), findsOneWidget);
  });

  testWidgets('bug drill marks the buggy line with BUG', (tester) async {
    await openReplay(tester, loopsBugDrill, [false, true, true, true]);

    expect(find.text('BUG'), findsOneWidget);
    final step = loopsBugDrill.steps[0];
    expect(
      find.textContaining('Line ${step.correctIndex + 1}: '),
      findsOneWidget,
    );
  });

  testWidgets('drag drill: the marker slides to the correct cell', (
    tester,
  ) async {
    await openReplay(tester, structuresDragDrill, [
      false,
      true,
      true,
      true,
    ], settle: false);
    expect(find.text('Cell 1 (value 1)'), findsOneWidget);

    final before = tester.getCenter(find.text('index')).dx;
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 600));
    final after = tester.getCenter(find.text('index')).dx;
    expect(after, greaterThan(before)); // start cell 0, correct cell 1
  });

  testWidgets('changed variables get an amber chip', (tester) async {
    await openReplay(tester, loopsFlipDrill, [true, true, true, true]);
    await tester.tap(find.byKey(const Key('timeline_1')));
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedContainer), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Replay opens from the Result screen after a failed drill', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.byKey(const Key('splash'))); // skip the splash
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    // three wrong answers: False, False, True
    for (final answer in ['False', 'False', 'True']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();
    expect(find.text('Drill failed'), findsOneWidget);

    await tester.tap(find.text('Replay'));
    await tester.pumpAndSettle();
    expect(find.text('You went wrong at step 1 of 4.'), findsOneWidget);
    expect(find.text('Step 4 was not reached.'), findsOneWidget);
  });

  testWidgets('Replay is also offered after a perfect run', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.byKey(const Key('splash'))); // skip the splash
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    for (final answer in ['True', 'True', 'False', 'False']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replay'));
    await tester.pumpAndSettle();
    expect(find.text('Perfect run! Every step was correct.'), findsOneWidget);
  });
}
