import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/main.dart';

/// Opens the app and goes to the Recursion topic path.
Future<void> openRecursionTopic(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.byKey(const Key('splash'))); // skip the splash
  await tester.pumpAndSettle();
  await tester.tap(find.text('Recursion and call stack'));
  await tester.pumpAndSettle();
}

void main() {
  // every screen test starts with an empty in-memory store (no database)
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('recursion flip drill: all correct answers reach Passed', (
    tester,
  ) async {
    await openRecursionTopic(tester);
    await tester.tap(find.text('True or false call?'));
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
  });

  testWidgets('recursion lesson: step through card 2 to its last note', (
    tester,
  ) async {
    await openRecursionTopic(tester);
    await tester.tap(find.text('Learn first'));
    await tester.pumpAndSettle();
    expect(find.text('What is recursion?'), findsOneWidget);

    await tester.tap(find.text('Next card'));
    await tester.pumpAndSettle();
    expect(find.text('The call stack'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Next step'));
      await tester.pumpAndSettle();
    }
    expect(
      find.text('fact(1) starts on top. Check 1 <= 1: true, base case'),
      findsOneWidget,
    );
    expect(find.text('stack = fact(3), fact(2), fact(1)'), findsOneWidget);
  });
}
