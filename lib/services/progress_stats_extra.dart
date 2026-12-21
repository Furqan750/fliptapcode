import 'progress_stats.dart';

/// One skill and how well the student does on it.
class SkillStat {
  const SkillStat({
    required this.skill,
    required this.accuracy,
    required this.answered,
  });

  final String skill;

  /// 0.0 to 1.0
  final double accuracy;

  /// How many steps of this skill were answered.
  final int answered;
}

/// More numbers for the Progress screen. They live in an extension in a
/// second file so progress_stats.dart stays short.
extension ProgressStatsExtra on ProgressStats {
  /// Correct / (correct + wrong) over everything, or null if nothing answered.
  double? get overallAccuracy {
    var correct = 0;
    var wrong = 0;
    for (final a in attempts) {
      correct += a.correct;
      wrong += a.wrong;
    }
    if (correct + wrong == 0) return null;
    return correct / (correct + wrong);
  }

  /// Seconds spent per answered step, or null if nothing answered.
  double? get averageSecondsPerStep {
    var seconds = 0;
    var answered = 0;
    for (final a in attempts) {
      if (a.correct + a.wrong == 0) continue; // ignore empty attempts
      seconds += a.seconds;
      answered += a.correct + a.wrong;
    }
    if (answered == 0) return null;
    return seconds / answered;
  }

  /// How many different drills were passed at least once.
  int get passedDrillTotal => passedDrillIds.length;

  /// The weakest skills: lowest accuracy first. Skills with fewer than
  /// [minAnswered] answers are left out. Ties: more answers first, then name.
  List<SkillStat> skillStats({int limit = 3, int minAnswered = 2}) {
    final correct = <String, int>{};
    final answered = <String, int>{};
    for (final a in attempts) {
      for (final step in a.steps) {
        answered[step.skill] = (answered[step.skill] ?? 0) + 1;
        if (step.correct) correct[step.skill] = (correct[step.skill] ?? 0) + 1;
      }
    }

    final list = <SkillStat>[
      for (final skill in answered.keys)
        if (answered[skill]! >= minAnswered)
          SkillStat(
            skill: skill,
            accuracy: (correct[skill] ?? 0) / answered[skill]!,
            answered: answered[skill]!,
          ),
    ];
    list.sort((a, b) {
      final byAccuracy = a.accuracy.compareTo(b.accuracy);
      if (byAccuracy != 0) return byAccuracy;
      final byAnswered = b.answered.compareTo(a.answered);
      if (byAnswered != 0) return byAnswered;
      return a.skill.compareTo(b.skill);
    });
    return list.take(limit).toList();
  }

  /// One entry per day, oldest first, the last one is today. True when that
  /// calendar day has at least one passed attempt.
  List<bool> daysWithPass(DateTime now, int days) {
    final passDays = <DateTime>{
      for (final a in attempts)
        if (a.passed)
          DateTime(a.createdAt.year, a.createdAt.month, a.createdAt.day),
    };
    return [
      for (var i = days - 1; i >= 0; i--)
        passDays.contains(DateTime(now.year, now.month, now.day - i)),
    ];
  }
}
