import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/services/progress_stats.dart';
import 'package:fliptapcode/services/progress_stats_extra.dart';

final DateTime _now = DateTime(2026, 12, 20, 15); // a Sunday

AttemptRecord _a({
  String drillId = 'loops_flip',
  bool passed = true,
  int correct = 2,
  int wrong = 0,
  int seconds = 10,
  DateTime? at,
  List<StepResult> steps = const [],
}) {
  return AttemptRecord(
    drillId: drillId,
    topicId: 'loops',
    passed: passed,
    correct: correct,
    wrong: wrong,
    seconds: seconds,
    xp: 0,
    createdAt: at ?? _now,
    steps: steps,
  );
}

StepResult _s(String skill, bool ok) => StepResult(skill: skill, correct: ok);

ProgressStats _stats(List<AttemptRecord> list) =>
    ProgressStats.fromAttempts(list, _now);

void main() {
  group('overallAccuracy', () {
    test('null without answers', () {
      expect(_stats([]).overallAccuracy, isNull);
      expect(_stats([_a(correct: 0)]).overallAccuracy, isNull);
    });

    test('correct / answered over all attempts', () {
      final stats = _stats([
        _a(correct: 3, wrong: 1),
        _a(correct: 1, wrong: 3),
      ]);
      expect(stats.overallAccuracy, 0.5);
    });
  });

  group('averageSecondsPerStep', () {
    test('null without answers', () {
      expect(_stats([]).averageSecondsPerStep, isNull);
    });

    test('sums seconds and answers, ignoring empty attempts', () {
      final stats = _stats([
        _a(correct: 3, wrong: 1, seconds: 20), // 4 answers
        _a(correct: 4, wrong: 0, seconds: 20), // 4 answers
        _a(correct: 0, wrong: 0, seconds: 100), // ignored
      ]);
      expect(stats.averageSecondsPerStep, 5.0);
    });
  });

  test('passedDrillTotal counts different drills', () {
    final stats = _stats([
      _a(),
      _a(),
      _a(drillId: 'loops_drag'),
      _a(drillId: 'loops_bug', passed: false),
    ]);
    expect(stats.passedDrillTotal, 2);
    expect(_stats([]).passedDrillTotal, 0);
  });

  group('skillStats', () {
    test('empty without data', () {
      expect(_stats([]).skillStats(), isEmpty);
    });

    test('sorts lowest accuracy first and respects the limit', () {
      final stats = _stats([
        _a(steps: [_s('A', true), _s('A', true), _s('A', true)]), // 100%
        _a(steps: [_s('B', false), _s('B', true)]), // 50%
        _a(steps: [_s('C', false), _s('C', false), _s('C', true)]), // 33%
        _a(
          steps: [_s('D', true), _s('D', false), _s('D', true), _s('D', true)],
        ),
      ]);
      final list = stats.skillStats();
      expect(list.map((s) => s.skill).toList(), ['C', 'B', 'D']);
      expect(list.first.accuracy, closeTo(1 / 3, 0.0001));
      expect(list.first.answered, 3);
      expect(stats.skillStats(limit: 1).length, 1);
    });

    test('minAnswered leaves out skills with too few answers', () {
      final stats = _stats([
        _a(steps: [_s('Rare', false)]),
        _a(steps: [_s('Common', true), _s('Common', true)]),
      ]);
      expect(stats.skillStats().map((s) => s.skill), ['Common']);
      expect(stats.skillStats(minAnswered: 1).first.skill, 'Rare');
    });

    test('ties: more answered first, then name', () {
      final stats = _stats([
        _a(steps: [_s('B', true), _s('B', false)]), // 50%, 2 answers
        _a(steps: [_s('A', true), _s('A', false)]), // 50%, 2 answers
        _a(
          steps: [_s('C', true), _s('C', false), _s('C', true), _s('C', false)],
        ), // 50%, 4 answers
      ]);
      expect(stats.skillStats().map((s) => s.skill).toList(), ['C', 'A', 'B']);
    });
  });

  group('daysWithPass', () {
    DateTime ago(int days) => DateTime(2026, 12, 20 - days, 9);

    test('all false without data', () {
      expect(_stats([]).daysWithPass(_now, 7), List.filled(7, false));
    });

    test('oldest first, last item is today', () {
      final stats = _stats([_a(at: _now), _a(at: ago(1)), _a(at: ago(6))]);
      expect(stats.daysWithPass(_now, 7), [
        true, // 6 days ago
        false,
        false,
        false,
        false,
        true, // yesterday
        true, // today
      ]);
    });

    test('failed attempts and older days do not count', () {
      final stats = _stats([_a(passed: false, at: _now), _a(at: ago(7))]);
      expect(stats.daysWithPass(_now, 7), List.filled(7, false));
    });

    test('several passes on one day count once', () {
      final stats = _stats([_a(at: ago(2)), _a(at: ago(2))]);
      expect(stats.daysWithPass(_now, 3), [true, false, false]);
    });
  });
}
