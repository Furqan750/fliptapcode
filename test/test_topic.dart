import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/models/drill.dart';
import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/models/drill_step.dart';
import 'package:fliptapcode/models/drill_type.dart';
import 'package:fliptapcode/models/topic.dart';
import 'package:fliptapcode/screens/topic_path_screen.dart';

/// A topic built by hand for tests: no lesson and four coming-soon drills.
/// (All real topics are finished, so tests cannot use them for this.)
final Topic soonTopic = Topic(
  id: 'soon',
  title: 'Soon topic',
  description: 'Not written yet.',
  drills: [
    for (final type in DrillType.values)
      Drill(
        id: 'soon_${type.name}',
        topicId: 'soon',
        type: type,
        title: '${type.label} drill',
        codeLines: const [],
        steps: const [
          DrillStep(
            instruction: 'Placeholder question',
            explanation: 'Placeholder explanation',
            skill: 'Placeholder skill',
          ),
        ],
        comingSoon: true,
      ),
  ],
);

/// Shows the topic path of [soonTopic] directly.
Future<void> openSoonTopic(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: TopicPathScreen(topic: soonTopic)));
  await tester.pumpAndSettle();
}

/// Saves one passed attempt for each drill of [topic] (so all are unlocked
/// and shown as passed).
Future<void> savePassedDrills(Topic topic, [int count = 99]) async {
  for (final drill in topic.drills.take(count)) {
    await attemptStore.saveAttempt(
      AttemptRecord(
        drillId: drill.id,
        topicId: topic.id,
        passed: true,
        correct: 4,
        wrong: 0,
        seconds: 10,
        xp: 15,
        createdAt: DateTime.now(),
      ),
    );
  }
}
