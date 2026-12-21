import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/main.dart';

void main() {
  // every screen test starts with an empty in-memory store (no database)
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('structures flip drill: all correct answers reach Passed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.byKey(const Key('splash'))); // skip the splash
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data structures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('True or false structure?'));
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
}
