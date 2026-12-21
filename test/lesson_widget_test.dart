import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';

/// Opens the app and goes to the Loops topic path.
Future<void> openLoopsTopic(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.text('Start'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Loops and termination'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Learn: step through card 1 and finish the lesson', (
    tester,
  ) async {
    await openLoopsTopic(tester);
    await tester.tap(find.text('Learn first'));
    await tester.pumpAndSettle();

    expect(find.text('What is a loop?'), findsOneWidget);
    expect(find.text('Press Next step to run the code'), findsOneWidget);

    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Start with i = 0'), findsOneWidget);
    expect(find.text('i = 0'), findsOneWidget); // the variable chip

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text('Next step'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Check 3 < 3: false, so the loop ends'), findsOneWidget);

    // Next step is now disabled; Restart goes back to the start.
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    expect(find.text('Press Next step to run the code'), findsOneWidget);

    // Go through the other cards to the end.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next card'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ready to practise?'), findsOneWidget);

    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();
    expect(find.text('Learn first'), findsOneWidget); // back on the topic path
    expect(find.text('Ready to practise?'), findsNothing);
  });

  testWidgets('Learn: swiping moves to the next card', (tester) async {
    await openLoopsTopic(tester);
    await tester.tap(find.text('Learn first'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Why loops must end'), findsOneWidget);
  });

  testWidgets('topics without a lesson show Learn as Soon', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recursion and call stack'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn first')); // does nothing
    await tester.pumpAndSettle();
    expect(find.text('Learn first'), findsOneWidget);
  });

  testWidgets('a failed drill offers Review lesson', (tester) async {
    await openLoopsTopic(tester);
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    // three wrong answers (right ones are True, True, False)
    for (final answer in ['False', 'False', 'True']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    expect(find.text('Drill failed'), findsOneWidget);
    await tester.tap(find.text('Review lesson'));
    await tester.pumpAndSettle();
    expect(find.text('What is a loop?'), findsOneWidget);
  });

  testWidgets('Review lesson is hidden after a passed drill', (tester) async {
    await openLoopsTopic(tester);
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

    expect(find.text('Drill passed!'), findsOneWidget);
    expect(find.text('Review lesson'), findsNothing);
  });
}
