import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/screens/progress_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/widgets/radar_chart.dart';

Future<void> openProgress(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: ProgressScreen()));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('empty store: dashes, empty message, no errors', (tester) async {
    await openProgress(tester);

    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('0 / 20'), findsOneWidget);
    expect(find.text('-'), findsNWidgets(2)); // accuracy and speed
    expect(find.text('Not started yet'), findsNWidgets(5));
    expect(
      find.text('Play a few drills and your weakest skills will show up here.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('seeded store shows XP and topic rows', (tester) async {
    await attemptStore.saveAttempt(
      AttemptRecord(
        drillId: 'loops_flip',
        topicId: 'loops',
        passed: true,
        correct: 3,
        wrong: 1,
        seconds: 20,
        xp: 10,
        createdAt: DateTime.now(),
        steps: const [
          StepResult(skill: 'Loop condition', correct: true),
          StepResult(skill: 'Loop condition', correct: false),
        ],
      ),
    );
    await openProgress(tester);

    expect(find.text('10'), findsOneWidget); // XP
    expect(find.text('1 / 20'), findsOneWidget);
    expect(find.text('75%'), findsNWidgets(2)); // accuracy card + topic row
    expect(find.text('5.0 s per step'), findsOneWidget);
    expect(find.text('1/4 drills passed'), findsOneWidget);
    expect(find.text('Loops and termination'), findsOneWidget);
    expect(find.text('Loop condition'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget); // the skill row
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a topic row opens its path', (tester) async {
    await openProgress(tester);
    await tester.tap(find.text('Pointers and references'));
    await tester.pumpAndSettle();
    expect(find.text('Learn first'), findsOneWidget);
  });

  for (final value in [0.0, 1.0]) {
    testWidgets('radar chart draws with all values $value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RadarChart(
              labels: const ['A', 'B', 'C', 'D', 'E'],
              values: List.filled(5, value),
            ),
          ),
        ),
      );
      expect(find.byType(RadarChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('radar chart survives NaN and values above 1', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RadarChart(labels: ['A', 'B', 'C'], values: [double.nan, 5, -1]),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
