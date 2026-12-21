import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';

/// Opens the app and goes to the Pointers topic path.
Future<void> openPointersTopic(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.text('Start'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pointers and references'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pointers flip drill: all correct answers reach Passed', (
    tester,
  ) async {
    await openPointersTopic(tester);
    await tester.tap(find.text('True or false pointer?'));
    await tester.pumpAndSettle();

    for (final answer in ['True', 'False', 'True', 'False']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    expect(find.text('Drill passed!'), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget);
    expect(find.text('Next drill'), findsOneWidget);
  });

  testWidgets('pointers lesson: step through card 3 to its last note', (
    tester,
  ) async {
    await openPointersTopic(tester);
    await tester.tap(find.text('Learn first'));
    await tester.pumpAndSettle();
    expect(find.text('What is a pointer?'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Next card'));
      await tester.pumpAndSettle();
    }
    expect(find.text('References and linked nodes'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text('Next step'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Print 2'), findsOneWidget);
    expect(find.text('p = node 2'), findsOneWidget); // the variable chip
  });

  testWidgets('the Recursion topic still shows Soon', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recursion and call stack'));
    await tester.pumpAndSettle();

    expect(find.text('Soon'), findsNWidgets(5)); // Learn + 4 drills
  });
}
