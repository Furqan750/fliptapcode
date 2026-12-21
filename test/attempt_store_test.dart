import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/services/attempt_builder.dart';
import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/services/drill_session.dart';

AttemptRecord _attempt(String drillId) {
  return AttemptRecord(
    drillId: drillId,
    topicId: 'loops',
    passed: true,
    correct: 4,
    wrong: 0,
    seconds: 12,
    xp: 15,
    createdAt: DateTime(2026, 12, 20),
    steps: const [StepResult(skill: 'Loop condition', correct: true)],
  );
}

void main() {
  group('InMemoryAttemptStore', () {
    test('starts empty', () async {
      expect(await InMemoryAttemptStore().loadAttempts(), isEmpty);
    });

    test('saves attempts and loads them in order', () async {
      final store = InMemoryAttemptStore();
      await store.saveAttempt(_attempt('a'));
      await store.saveAttempt(_attempt('b'));

      final loaded = await store.loadAttempts();
      expect(loaded.map((a) => a.drillId).toList(), ['a', 'b']);
      expect(loaded.first.steps.single.skill, 'Loop condition');
    });

    test('clearAll removes everything', () async {
      final store = InMemoryAttemptStore();
      await store.saveAttempt(_attempt('a'));
      await store.clearAll();
      expect(await store.loadAttempts(), isEmpty);
    });

    test('the loaded list is a copy', () async {
      final store = InMemoryAttemptStore();
      await store.saveAttempt(_attempt('a'));
      (await store.loadAttempts()).clear();
      expect((await store.loadAttempts()).length, 1);
    });
  });

  group('buildAttempt', () {
    final now = DateTime(2026, 12, 20, 9);

    test('a perfect pass earns 15 xp and keeps every step', () {
      final s = DrillSession(loopsFlipDrill);
      for (var i = 0; i < 4; i++) {
        s.submitAnswer(true);
        s.moveToNext();
      }
      final a = buildAttempt(s, 30, now);
      expect(a.drillId, 'loops_flip');
      expect(a.topicId, 'loops');
      expect(a.passed, isTrue);
      expect(a.correct, 4);
      expect(a.wrong, 0);
      expect(a.seconds, 30);
      expect(a.xp, 15);
      expect(a.createdAt, now);
      expect(a.steps.length, 4);
      expect(a.steps.first.skill, 'Loop condition');
    });

    test('a pass with a mistake earns 10 xp', () {
      final s = DrillSession(loopsFlipDrill);
      s.submitAnswer(false);
      s.moveToNext();
      for (var i = 0; i < 3; i++) {
        s.submitAnswer(true);
        s.moveToNext();
      }
      final a = buildAttempt(s, 40, now);
      expect(a.passed, isTrue);
      expect(a.wrong, 1);
      expect(a.xp, 10);
      expect(a.steps.first.correct, isFalse);
    });

    test('a failed drill earns 0 xp', () {
      final s = DrillSession(loopsFlipDrill);
      s.submitAnswer(true);
      s.moveToNext();
      s.markTimedOut();
      final a = buildAttempt(s, 45, now);
      expect(a.passed, isFalse);
      expect(a.xp, 0);
      expect(a.correct, 1);
    });
  });
}
