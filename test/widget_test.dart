import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/main.dart';

import 'test_topic.dart';

/// Makes the test screen tall, so nothing needs scrolling.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Opens the app and goes to a drill of the Loops topic by its title.
Future<void> openLoopsDrill(WidgetTester tester, String title) async {
  useTallScreen(tester);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.byKey(const Key('splash'))); // skip the splash
  await tester.pumpAndSettle();
  await tester.tap(find.text('Loops and termination'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

/// Taps True or False, then Continue.
Future<void> answerFlip(WidgetTester tester, String answer) async {
  await tester.tap(find.widgetWithText(FilledButton, answer));
  await tester.pump(); // starts the animations
  await tester.pump(const Duration(milliseconds: 600));
  await tester.tap(find.text('Continue'));
  await tester.pump(); // starts the animations
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  // every screen test starts with an empty in-memory store (no database)
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('App starts on the splash and reaches Home', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    expect(find.text('Flip Tap Code'), findsOneWidget);

    await tester.tap(find.byKey(const Key('splash'))); // skip the splash
    await tester.pumpAndSettle();

    expect(find.text('Pick a topic'), findsOneWidget);
    expect(find.text('Loops and termination'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('flip drill: all correct answers reach Passed', (tester) async {
    await openLoopsDrill(tester, 'Will it loop again?');
    expect(find.text('while (i < 3) {'), findsOneWidget);

    for (final answer in ['True', 'True', 'False', 'False']) {
      await answerFlip(tester, answer);
    }
    await tester.pumpAndSettle();

    expect(find.text('Drill passed!'), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget);
    expect(find.text('Next drill'), findsOneWidget);
  });

  testWidgets('flip drill: three wrong answers reach Failed', (tester) async {
    await openLoopsDrill(tester, 'Will it loop again?');

    for (final answer in ['False', 'False', 'True']) {
      await answerFlip(tester, answer);
    }
    await tester.pumpAndSettle();

    expect(find.text('Drill failed'), findsOneWidget);
    expect(find.text('You ran out of hearts.'), findsOneWidget);
    expect(find.text('Next drill'), findsNothing);
  });

  testWidgets('flip drill: swiping the card right answers True', (
    tester,
  ) async {
    await openLoopsDrill(tester, 'Will it loop again?');

    await tester.drag(find.byKey(const Key('flip-card')), const Offset(300, 0));
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('flip drill: a short swipe springs back with no answer', (
    tester,
  ) async {
    await openLoopsDrill(tester, 'Will it loop again?');

    await tester.drag(find.byKey(const Key('flip-card')), const Offset(40, 0));
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsNothing);
    expect(find.text('Not quite'), findsNothing);
  });

  testWidgets('drill fails when the time runs out', (tester) async {
    await openLoopsDrill(tester, 'Will it loop again?');

    await tester.pump(const Duration(seconds: 46));
    await tester.pumpAndSettle();

    expect(find.text('Drill failed'), findsOneWidget);
    expect(find.text('Time is up.'), findsOneWidget);
  });

  testWidgets('the close button asks Quit drill?', (tester) async {
    await openLoopsDrill(tester, 'Will it loop again?');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Quit drill?'), findsOneWidget);

    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();
    expect(find.text('Find the bug'), findsOneWidget); // back on the topic path
  });

  testWidgets('a coming soon drill shows the Coming soon page', (tester) async {
    await openSoonTopic(tester);
    expect(find.text('Soon'), findsNWidgets(5)); // Learn + 4 drills

    await tester.tap(find.text('Flip drill'));
    await tester.pumpAndSettle();
    expect(find.textContaining('coming soon'), findsOneWidget);
  });
}
