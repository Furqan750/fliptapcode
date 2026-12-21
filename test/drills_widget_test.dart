import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/data/loops_bug_drill.dart';
import 'package:fliptapcode/data/loops_drag_drill.dart';
import 'package:fliptapcode/data/loops_order_drill.dart';
import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/models/drill.dart';
import 'package:fliptapcode/screens/drill_screen.dart';

Future<void> openDrill(WidgetTester tester, Drill drill) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: DrillScreen(drill: drill, topic: appTopics.first),
    ),
  );
}

void main() {
  // every screen test starts with an empty in-memory store (no database)
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('drag drill: dropping i on the right cell is correct', (
    tester,
  ) async {
    await openDrill(tester, loopsDragDrill);

    final from = tester.getCenter(find.text('i'));
    final to = tester.getCenter(find.text('9')); // target 9 is at index 3
    await tester.dragFrom(from, to - from);
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('drag drill: dropping on the wrong cell costs a heart', (
    tester,
  ) async {
    await openDrill(tester, loopsDragDrill);

    final from = tester.getCenter(find.text('i'));
    final to = tester.getCenter(find.text('7'));
    await tester.dragFrom(from, to - from);
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('drag drill: dropping outside the cells does nothing', (
    tester,
  ) async {
    await openDrill(tester, loopsDragDrill);

    final from = tester.getCenter(find.text('i'));
    await tester.dragFrom(from, const Offset(0, 200)); // empty space
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Not quite'), findsNothing);
    expect(find.text('Correct!'), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
  });

  testWidgets('order drill: Check on the shuffled order is wrong', (
    tester,
  ) async {
    await openDrill(tester, loopsOrderDrill);

    await tester.tap(find.text('Check'));
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct order:'), findsOneWidget);
    expect(find.text('1. int i = 0'), findsOneWidget);
  });

  testWidgets('bug drill: tapping the buggy line is correct', (tester) async {
    await openDrill(tester, loopsBugDrill);

    await tester.tap(find.text('  n++;'));
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('BUG'), findsOneWidget);
  });

  testWidgets('bug drill: tapping another line is wrong and marked', (
    tester,
  ) async {
    await openDrill(tester, loopsBugDrill);

    await tester.tap(find.text('int n = 3;'));
    await tester.pump(); // starts the animations
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('BUG'), findsOneWidget);
    expect(find.text('your tap'), findsOneWidget);
  });

  testWidgets('order drill: dragging into the right order is correct', (
    tester,
  ) async {
    await openDrill(tester, loopsOrderDrill);

    // Moves one handle by dragging it up in small steps, like a finger.
    Future<void> dragUp(int handle, double pixels) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_handle).at(handle)),
      );
      for (var i = 0; i < pixels ~/ 12; i++) {
        await gesture.moveBy(const Offset(0, -12));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    // Shown: Check i < 3, i++, int i = 0, print(i).
    // Wanted: int i = 0, Check i < 3, print(i), i++.
    await dragUp(2, 144); // int i = 0 goes up two places
    await dragUp(3, 72); // print(i) goes up one place

    await tester.tap(find.text('Check'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Correct!'), findsOneWidget);
  });
}
