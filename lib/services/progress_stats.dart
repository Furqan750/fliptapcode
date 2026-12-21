import '../models/attempt_record.dart';
import '../models/drill.dart';
import '../models/topic.dart';

/// XP for one attempt: 10 for passing, +5 more with no mistakes, else 0.
int xpFor(bool passed, int wrong) {
  if (!passed) return 0;
  return wrong == 0 ? 15 : 10;
}

/// Numbers calculated from the saved attempts (XP, streak, accuracy,
/// weakest topic). Nothing is stored separately; it is all recalculated.
/// Plain Dart, no widgets.
class ProgressStats {
  ProgressStats.fromAttempts(this.attempts, this.now);

  final List<AttemptRecord> attempts;

  /// "Today". Passed in, so tests can use a fixed date.
  final DateTime now;

  int get totalXp {
    var total = 0;
    for (final a in attempts) {
      total += a.xp;
    }
    return total;
  }

  /// Consecutive calendar days with at least one passed attempt, counted
  /// back from today. If there is no pass today, counting starts yesterday.
  int get streakDays {
    final passDays = <DateTime>{
      for (final a in attempts)
        if (a.passed) _dayOf(a.createdAt),
    };

    var day = _dayOf(now);
    if (!passDays.contains(day)) {
      day = _previousDay(day); // no pass today: try yesterday
    }
    var streak = 0;
    while (passDays.contains(day)) {
      streak++;
      day = _previousDay(day);
    }
    return streak;
  }

  /// Ids of drills that were passed at least once.
  Set<String> get passedDrillIds => {
    for (final a in attempts)
      if (a.passed) a.drillId,
  };

  /// How many drills of [topic] were passed at least once.
  int passedCount(Topic topic) {
    final passed = passedDrillIds;
    return topic.drills.where((d) => passed.contains(d.id)).length;
  }

  /// The first drill is always open. Drill k opens when drill k-1 was passed.
  bool isUnlocked(Topic topic, int drillIndex) {
    if (drillIndex <= 0) return true;
    return passedDrillIds.contains(topic.drills[drillIndex - 1].id);
  }

  /// Correct / (correct + wrong) over all attempts of a topic (0.0 to 1.0),
  /// or null if nothing was answered.
  double? accuracyOfTopic(String topicId) {
    return _accuracy(attempts.where((a) => a.topicId == topicId));
  }

  /// Same, for one drill.
  double? accuracyOfDrill(String drillId) {
    return _accuracy(attempts.where((a) => a.drillId == drillId));
  }

  /// The topic with the LOWEST accuracy among topics that have data.
  /// On a tie the topic that comes first in [topicIdsInOrder] wins.
  String? weakestTopicId(List<String> topicIdsInOrder) {
    String? weakest;
    double? lowest;
    for (final id in topicIdsInOrder) {
      final accuracy = accuracyOfTopic(id);
      if (accuracy == null) continue;
      if (lowest == null || accuracy < lowest) {
        lowest = accuracy;
        weakest = id;
      }
    }
    return weakest;
  }

  /// The drill of [topic] with the lowest accuracy (skipping coming-soon
  /// drills). Without any data it is the first drill of the topic.
  Drill? weakestDrill(Topic topic) {
    Drill? weakest;
    double? lowest;
    for (final drill in topic.drills) {
      if (drill.comingSoon) continue;
      final accuracy = accuracyOfDrill(drill.id);
      if (accuracy == null) continue;
      if (lowest == null || accuracy < lowest) {
        lowest = accuracy;
        weakest = drill;
      }
    }
    if (weakest != null) return weakest;
    return topic.drills.isEmpty ? null : topic.drills.first;
  }

  // Attempts that answered no step at all are ignored.
  double? _accuracy(Iterable<AttemptRecord> list) {
    var correct = 0;
    var wrong = 0;
    for (final a in list) {
      correct += a.correct;
      wrong += a.wrong;
    }
    if (correct + wrong == 0) return null;
    return correct / (correct + wrong);
  }

  /// The date without the time of day.
  static DateTime _dayOf(DateTime time) {
    return DateTime(time.year, time.month, time.day);
  }

  // DateTime(y, m, d - 1) also works across month ends and daylight saving.
  static DateTime _previousDay(DateTime day) {
    return DateTime(day.year, day.month, day.day - 1);
  }
}
