import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';
import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/services/attempt_store.dart';

AttemptRecord _seed(String topicId, String drillId, int correct, int wrong) {
  return AttemptRecord(
    drillId: drillId,
    topicId: topicId,
    passed: wrong < 3,
    correct: correct,
    wrong: wrong,
    seconds: 20,
    xp: 0,
    createdAt: DateTime.now(),
  );
}

/// Starts the app and goes to Home, on a tall test screen.
Future<void> openHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.byKey(const Key('splash'))); // skip the splash
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('a fresh Home shows 0 streak, 0 XP and Not started yet', (
    tester,
  ) async {
    await openHome(tester);

    expect(find.text('0 day streak'), findsOneWidget);
    expect(find.text('0 XP'), findsOneWidget);
    expect(find.text('Not started yet'), findsNWidgets(5));
  });

  testWidgets('Practice weak topic on a fresh store shows a hint', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.text('Practice weak topic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Finish a drill first, then I can find your weak topic.'),
      findsOneWidget,
    );
  });

  testWidgets('Practice weak topic opens the weakest drill', (tester) async {
    // Loops 100%. Recursion 57% (order drill 25% is its weakest drill).
    await attemptStore.saveAttempt(_seed('loops', 'loops_flip', 4, 0));
    // drills must be passed to unlock the next one (drag passed, no answers)
    await attemptStore.saveAttempt(_seed('recursion', 'recursion_drag', 0, 0));
    await attemptStore.saveAttempt(_seed('recursion', 'recursion_order', 1, 2));
    await attemptStore.saveAttempt(_seed('recursion', 'recursion_flip', 3, 1));
    await openHome(tester);

    expect(find.textContaining('Accuracy: 100%'), findsOneWidget);
    expect(find.textContaining('Accuracy: 57%'), findsOneWidget);

    await tester.tap(find.text('Practice weak topic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Weakest topic: Recursion and call stack (57% accuracy)'),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(find.text('Put these events of fact(3) in order.'), findsOneWidget);
  });

  testWidgets('finishing a flip drill saves one attempt and Home shows XP', (
    tester,
  ) async {
    await openHome(tester);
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
    expect(find.text('Drill passed!'), findsOneWidget);

    final saved = await attemptStore.loadAttempts();
    expect(saved.length, 1);
    expect(saved.first.drillId, 'loops_flip');
    expect(saved.first.passed, isTrue);
    expect(saved.first.xp, 15);
    expect(saved.first.steps.length, 4);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('15 XP'), findsOneWidget);
    expect(find.text('1 day streak'), findsOneWidget);
    expect(find.textContaining('Accuracy: 100%'), findsOneWidget);
  });

  testWidgets('a failed drill is saved with 0 XP', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    for (final answer in ['False', 'False', 'True']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    final saved = await attemptStore.loadAttempts();
    expect(saved.length, 1);
    expect(saved.first.passed, isFalse);
    expect(saved.first.xp, 0);
    expect(saved.first.wrong, 3);
  });

  testWidgets('quitting a drill saves nothing', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();

    expect(await attemptStore.loadAttempts(), isEmpty);
  });
}
