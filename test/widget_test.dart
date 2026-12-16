import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/main.dart';

/// Opens the app and goes to the Loops flip drill.
Future<void> openFlipDrill(WidgetTester tester) async {
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.text('Start'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Loops and termination'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Will it loop again?'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App starts on the splash and reaches Home', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    expect(find.text('FlipTapCode'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Pick a topic'), findsOneWidget);
    expect(find.text('Loops and termination'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('flip drill: answer all four steps with the buttons', (
    tester,
  ) async {
    await openFlipDrill(tester);
    expect(find.text('while (i < 3) {'), findsOneWidget);
    expect(find.text('The loop body will run.'), findsOneWidget);

    // True, True, False, False are the right answers.
    for (final answer in ['True', 'True', 'False', 'False']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Correct!'), findsOneWidget);
      await tester.tap(find.byType(FilledButton).last); // Continue / See result
      await tester.pumpAndSettle();
    }

    expect(find.text('Drill passed!'), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget);
  });

  testWidgets('flip drill: swiping the card right answers True', (
    tester,
  ) async {
    await openFlipDrill(tester);

    await tester.drag(find.byKey(const Key('flip-card')), const Offset(300, 0));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('flip drill: wrong answer shows red feedback', (tester) async {
    await openFlipDrill(tester);

    await tester.drag(
      find.byKey(const Key('flip-card')),
      const Offset(-300, 0),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Not quite'), findsOneWidget);
    // one heart is now empty
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300)); // let the buzz finish
  });

  testWidgets('flip drill: the close button asks Quit drill?', (tester) async {
    await openFlipDrill(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Quit drill?'), findsOneWidget);

    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();
    expect(find.text('Loops and termination'), findsWidgets); // topic path
  });

  testWidgets('other drill types show Coming soon', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Drag drill'), 100);
    await tester.tap(find.text('Drag drill'));
    await tester.pumpAndSettle();

    expect(find.textContaining('coming soon'), findsOneWidget);
  });
}
