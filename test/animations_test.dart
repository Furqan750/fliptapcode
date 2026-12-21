import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/screens/result_screen.dart';
import 'package:fliptapcode/screens/topic_path_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/services/drill_session.dart';
import 'package:fliptapcode/widgets/app_logo.dart';
import 'package:fliptapcode/widgets/drill_header.dart';
import 'package:fliptapcode/widgets/topic_card.dart';

/// All Hero tags that are on screen.
List<Object> heroTags(WidgetTester tester) {
  return [for (final h in tester.widgetList<Hero>(find.byType(Hero))) h.tag];
}

DrillSession finishedSession({required int wrongAnswers}) {
  final session = DrillSession(loopsFlipDrill);
  for (var i = 0; i < loopsFlipDrill.steps.length; i++) {
    if (session.isOver) break;
    session.submitAnswer(i >= wrongAnswers);
    session.moveToNext();
  }
  return session;
}

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  group('Hero', () {
    testWidgets('TopicCard has a Hero with the topic tag', (tester) async {
      final topic = appTopics.first;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TopicCard(topic: topic, onTap: () {}),
          ),
        ),
      );
      expect(heroTags(tester), ['topic-${topic.id}']);
    });

    testWidgets('TopicPathScreen has a Hero with the same tag', (tester) async {
      final topic = appTopics.first;
      await tester.pumpWidget(MaterialApp(home: TopicPathScreen(topic: topic)));
      await tester.pumpAndSettle();
      expect(heroTags(tester), ['topic-${topic.id}']);
    });

    testWidgets('opening a topic from Home flies the icon without errors', (
      tester,
    ) async {
      final topic = appTopics.first;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TopicCard(
                topic: topic,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TopicPathScreen(topic: topic),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TopicCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150)); // mid flight
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text(topic.description), findsOneWidget);
    });
  });

  group('Result screen', () {
    Future<void> openResult(WidgetTester tester, DrillSession session) {
      return tester.pumpWidget(
        MaterialApp(
          home: ResultScreen(
            drill: loopsFlipDrill,
            topic: appTopics.first,
            session: session,
            secondsUsed: 10,
          ),
        ),
      );
    }

    testWidgets('+N XP counts up to 15 after a perfect pass', (tester) async {
      await openResult(tester, finishedSession(wrongAnswers: 0));
      expect(find.text('+0 XP'), findsOneWidget); // starts at 0

      await tester.pumpAndSettle();
      expect(find.text('+15 XP'), findsOneWidget);
    });

    testWidgets('a pass with a mistake ends at +10 XP', (tester) async {
      await openResult(tester, finishedSession(wrongAnswers: 1));
      await tester.pumpAndSettle();
      expect(find.text('+10 XP'), findsOneWidget);
    });

    testWidgets('a failed drill shows +0 XP', (tester) async {
      await openResult(tester, finishedSession(wrongAnswers: 3));
      await tester.pumpAndSettle();
      expect(find.text('Drill failed'), findsOneWidget);
      expect(find.text('+0 XP'), findsOneWidget);
    });
  });

  group('AppLogo', () {
    for (final mono in [false, true]) {
      testWidgets('draws without errors (monochrome: $mono)', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(child: AppLogo(size: 120, monochrome: mono)),
          ),
        );
        expect(find.byType(AppLogo), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('draws the splash ripple at several moments', (tester) async {
      for (final ripple in [0.0, 0.3, 0.6, 1.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(child: AppLogo(ripple: ripple)),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('a lost heart swaps to an outlined heart', (tester) async {
    Future<void> show(int hearts) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DrillHeader(
              progress: 0,
              hearts: hearts,
              maxHearts: 3,
              totalSeconds: 30,
              paused: false,
              onSecondChanged: (_) {},
              onTimeUp: () {},
              onClose: () {},
            ),
          ),
        ),
      );
    }

    await show(3);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    await show(2);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
