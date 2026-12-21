import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/main.dart';

import 'test_topic.dart';

/// Opens the app and goes to the Searching topic path.
Future<void> openSearchingTopic(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FlipTapCodeApp());
  await tester.tap(find.byKey(const Key('splash'))); // skip the splash
  await tester.pumpAndSettle();
  await tester.tap(find.text('Searching and sorting'));
  await tester.pumpAndSettle();
}

void main() {
  // every screen test starts with an empty in-memory store (no database)
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('searching bug drill: all correct taps reach Passed', (
    tester,
  ) async {
    // the bug drill is 4th, so the first three must be passed
    await savePassedDrills(appTopics.firstWhere((t) => t.id == 'searching'), 3);
    await openSearchingTopic(tester);
    await tester.tap(find.text('Find the search bug'));
    await tester.pumpAndSettle();

    // the buggy line of each step
    const buggyLines = [
      '    if (a[i] == target) return a[i];',
      '  if (a[mid] < target) low = mid;',
      '  if (a[j] < a[j + 1]) {',
      'a[j + 1] = a[j];',
    ];
    for (final line in buggyLines) {
      await tester.tap(find.text(line));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Correct!'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    expect(find.text('Drill passed!'), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget);
  });

  testWidgets('searching lesson: step through card 2 to its last note', (
    tester,
  ) async {
    await openSearchingTopic(tester);
    await tester.tap(find.text('Learn first'));
    await tester.pumpAndSettle();
    expect(find.text('Linear search'), findsOneWidget);

    await tester.tap(find.text('Next card'));
    await tester.pumpAndSettle();
    expect(find.text('Binary search'), findsOneWidget);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.text('Next step'));
      await tester.pumpAndSettle();
    }
    expect(find.text('a[5] is 15, the target. Return 5'), findsOneWidget);
    expect(find.text('answer = 5'), findsOneWidget); // the variable chip
  });

  testWidgets('a hand-made coming soon topic still shows Soon', (tester) async {
    await openSoonTopic(tester);

    expect(find.text('Soon'), findsNWidgets(5)); // Learn + 4 drills
  });
}
