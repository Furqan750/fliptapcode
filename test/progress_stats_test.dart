import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/data/app_topics.dart';
import 'package:fliptapcode/data/loops_flip_drill.dart';
import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/models/topic.dart';
import 'package:fliptapcode/services/progress_stats.dart';

import 'test_topic.dart';

// A fixed "today", so the tests give the same result on every day.
final DateTime _now = DateTime(2026, 12, 20, 15, 30);

AttemptRecord _attempt({
  String drillId = 'loops_flip',
  String topicId = 'loops',
  bool passed = true,
  int correct = 4,
  int wrong = 0,
  int xp = 15,
  DateTime? createdAt,
}) {
  return AttemptRecord(
    drillId: drillId,
    topicId: topicId,
    passed: passed,
    correct: correct,
    wrong: wrong,
    seconds: 20,
    xp: xp,
    createdAt: createdAt ?? _now,
  );
}

ProgressStats _stats(List<AttemptRecord> attempts, [DateTime? now]) {
  return ProgressStats.fromAttempts(attempts, now ?? _now);
}

DateTime _daysAgo(int days, {int hour = 10}) {
  return DateTime(2026, 12, 20 - days, hour);
}

void main() {
  unlockTests();
  group('xpFor', () {
    test('10 for a pass, 15 for a perfect pass, 0 for a fail', () {
      expect(xpFor(true, 2), 10);
      expect(xpFor(true, 0), 15);
      expect(xpFor(false, 0), 0);
      expect(xpFor(false, 3), 0);
    });
  });

  group('totalXp', () {
    test('adds the xp of all attempts', () {
      final stats = _stats([
        _attempt(xp: 15),
        _attempt(xp: 10),
        _attempt(xp: 0),
      ]);
      expect(stats.totalXp, 25);
    });

    test('is 0 without attempts', () {
      expect(_stats([]).totalXp, 0);
    });
  });

  group('streakDays', () {
    test('passes today and yesterday give 2', () {
      final stats = _stats([_attempt(), _attempt(createdAt: _daysAgo(1))]);
      expect(stats.streakDays, 2);
    });

    test('three days in a row give 3', () {
      final stats = _stats([
        _attempt(),
        _attempt(createdAt: _daysAgo(1)),
        _attempt(createdAt: _daysAgo(2)),
      ]);
      expect(stats.streakDays, 3);
    });

    test('only yesterday still counts (streak is alive)', () {
      expect(_stats([_attempt(createdAt: _daysAgo(1))]).streakDays, 1);
    });

    test('a gap of two days stops the streak', () {
      final stats = _stats([_attempt(), _attempt(createdAt: _daysAgo(2))]);
      expect(stats.streakDays, 1);
    });

    test('no pass today or yesterday gives 0', () {
      expect(_stats([_attempt(createdAt: _daysAgo(2))]).streakDays, 0);
    });

    test('no attempts give 0', () {
      expect(_stats([]).streakDays, 0);
    });

    test('failed attempts do not count', () {
      final stats = _stats([_attempt(passed: false, xp: 0)]);
      expect(stats.streakDays, 0);
    });

    test('several passes on one day count once', () {
      final stats = _stats([
        _attempt(createdAt: _daysAgo(0, hour: 8)),
        _attempt(createdAt: _daysAgo(0, hour: 9)),
        _attempt(createdAt: _daysAgo(0, hour: 22)),
      ]);
      expect(stats.streakDays, 1);
    });

    test('works across the end of a month', () {
      final now = DateTime(2026, 3, 1, 12);
      final stats = _stats([
        _attempt(createdAt: DateTime(2026, 3, 1, 9)),
        _attempt(createdAt: DateTime(2026, 2, 28, 9)),
      ], now);
      expect(stats.streakDays, 2);
    });
  });

  group('accuracy', () {
    test('topic accuracy is correct / (correct + wrong)', () {
      final stats = _stats([
        _attempt(correct: 3, wrong: 1),
        _attempt(drillId: 'loops_drag', correct: 1, wrong: 3),
        _attempt(topicId: 'pointers', drillId: 'pointers_flip', wrong: 0),
      ]);
      expect(stats.accuracyOfTopic('loops'), 0.5);
      expect(stats.accuracyOfTopic('pointers'), 1.0);
    });

    test('drill accuracy only uses that drill', () {
      final stats = _stats([
        _attempt(correct: 3, wrong: 1),
        _attempt(drillId: 'loops_drag', correct: 1, wrong: 3),
      ]);
      expect(stats.accuracyOfDrill('loops_flip'), 0.75);
      expect(stats.accuracyOfDrill('loops_drag'), 0.25);
    });

    test('null when nothing was answered', () {
      final stats = _stats([_attempt(correct: 0, wrong: 0)]);
      expect(stats.accuracyOfTopic('loops'), isNull);
      expect(stats.accuracyOfDrill('loops_flip'), isNull);
      expect(stats.accuracyOfTopic('recursion'), isNull);
    });

    test('attempts with zero answers are ignored', () {
      final stats = _stats([
        _attempt(correct: 0, wrong: 0, passed: false, xp: 0),
        _attempt(correct: 2, wrong: 2),
      ]);
      expect(stats.accuracyOfTopic('loops'), 0.5);
    });
  });

  group('weakestTopicId', () {
    const order = ['loops', 'pointers', 'recursion'];

    test('is the topic with the lowest accuracy', () {
      final stats = _stats([
        _attempt(correct: 4, wrong: 0),
        _attempt(
          topicId: 'pointers',
          drillId: 'pointers_flip',
          correct: 1,
          wrong: 3,
        ),
        _attempt(
          topicId: 'recursion',
          drillId: 'recursion_flip',
          correct: 3,
          wrong: 1,
        ),
      ]);
      expect(stats.weakestTopicId(order), 'pointers');
    });

    test('on a tie the first topic in the list wins', () {
      final stats = _stats([
        _attempt(
          topicId: 'recursion',
          drillId: 'recursion_flip',
          correct: 2,
          wrong: 2,
        ),
        _attempt(
          topicId: 'pointers',
          drillId: 'pointers_flip',
          correct: 2,
          wrong: 2,
        ),
      ]);
      expect(stats.weakestTopicId(order), 'pointers');
    });

    test('topics without data are skipped', () {
      final stats = _stats([
        _attempt(
          topicId: 'recursion',
          drillId: 'recursion_flip',
          correct: 3,
          wrong: 1,
        ),
      ]);
      expect(stats.weakestTopicId(order), 'recursion');
    });

    test('is null when no topic has data', () {
      expect(_stats([]).weakestTopicId(order), isNull);
      expect(
        _stats([_attempt(correct: 0, wrong: 0)]).weakestTopicId(order),
        isNull,
      );
    });
  });

  group('weakestDrill', () {
    final loops = appTopics.first;

    test('is the drill with the lowest accuracy', () {
      final stats = _stats([
        _attempt(drillId: 'loops_flip', correct: 4, wrong: 0),
        _attempt(drillId: 'loops_order', correct: 1, wrong: 3),
        _attempt(drillId: 'loops_bug', correct: 2, wrong: 2),
      ]);
      expect(stats.weakestDrill(loops)?.id, 'loops_order');
    });

    test('on a tie the first drill in the topic wins', () {
      final stats = _stats([
        _attempt(drillId: 'loops_bug', correct: 2, wrong: 2),
        _attempt(drillId: 'loops_drag', correct: 2, wrong: 2),
      ]);
      expect(stats.weakestDrill(loops)?.id, 'loops_drag');
    });

    test('without data it is the first drill of the topic', () {
      expect(_stats([]).weakestDrill(loops)?.id, 'loops_flip');
    });

    test('coming soon drills are skipped', () {
      final soonDrill = soonTopic.drills.first; // comingSoon: true
      final topic = Topic(
        id: 'mixed',
        title: 'Mixed',
        description: '',
        drills: [soonDrill, loopsFlipDrill],
      );
      final stats = _stats([
        _attempt(drillId: soonDrill.id, correct: 0, wrong: 4),
        _attempt(drillId: 'loops_flip', correct: 3, wrong: 1),
      ]);
      expect(stats.weakestDrill(topic)?.id, 'loops_flip');
    });
  });
}

// ---- drill unlocking ----
void unlockTests() {
  final loops = appTopics.first;

  group('passedDrillIds, passedCount and isUnlocked', () {
    test('fresh: nothing passed, only drill 1 is open', () {
      final stats = _stats([]);
      expect(stats.passedDrillIds, isEmpty);
      expect(stats.passedCount(loops), 0);
      expect(stats.isUnlocked(loops, 0), isTrue);
      expect(stats.isUnlocked(loops, 1), isFalse);
      expect(stats.isUnlocked(loops, 3), isFalse);
    });

    test('failed attempts do not unlock', () {
      final stats = _stats([_attempt(passed: false, xp: 0)]);
      expect(stats.passedCount(loops), 0);
      expect(stats.isUnlocked(loops, 1), isFalse);
    });

    test('passing drill 1 opens drill 2 only', () {
      final stats = _stats([_attempt(), _attempt()]); // passed twice
      expect(stats.passedDrillIds, {'loops_flip'});
      expect(stats.passedCount(loops), 1);
      expect(stats.isUnlocked(loops, 1), isTrue);
      expect(stats.isUnlocked(loops, 2), isFalse);
    });

    test('a pass counts even after a later fail', () {
      final stats = _stats([_attempt(), _attempt(passed: false, xp: 0)]);
      expect(stats.isUnlocked(loops, 1), isTrue);
    });

    test('passes of other topics are not counted', () {
      final stats = _stats([
        _attempt(topicId: 'pointers', drillId: 'pointers_flip'),
      ]);
      expect(stats.passedCount(loops), 0);
    });
  });
}
