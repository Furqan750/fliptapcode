import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/screens/topic_path_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';

import 'test_topic.dart';

final _loops = appTopics.first;

Future<void> openLoops(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: TopicPathScreen(topic: _loops)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('fresh store: drill 1 open, drills 2 to 4 locked', (
    tester,
  ) async {
    await openLoops(tester);

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsNWidgets(3));
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('tapping a locked drill shows a SnackBar and stays', (
    tester,
  ) async {
    await openLoops(tester);

    await tester.tap(find.text(_loops.drills[1].title));
    await tester.pump();
    expect(
      find.text("Pass '${_loops.drills[0].title}' first."),
      findsOneWidget,
    );
    expect(find.byType(TopicPathScreen), findsOneWidget);
    expect(find.text('Quit drill?'), findsNothing);
  });

  testWidgets('a passed drill 1 shows a check and opens drill 2', (
    tester,
  ) async {
    await savePassedDrills(_loops, 1);
    await openLoops(tester);

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget); // drill 2
    expect(find.byIcon(Icons.lock), findsNWidgets(2));
  });

  testWidgets('the Learn node is never locked', (tester) async {
    await openLoops(tester);
    expect(find.byIcon(Icons.menu_book), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsNWidgets(3));
  });
}
