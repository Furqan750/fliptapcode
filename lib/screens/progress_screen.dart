import 'package:material_ui/material_ui.dart';

import '../data/app_topics.dart';
import '../models/attempt_record.dart';
import '../models/topic.dart';
import '../services/attempt_store.dart';
import '../services/progress_stats.dart';
import '../services/progress_stats_extra.dart';
import '../theme/app_colors.dart';
import '../widgets/progress_widgets.dart';
import '../widgets/radar_chart.dart';
import 'topic_path_screen.dart';

/// Screen 7. A tab of the Home screen with the student's numbers.
/// It is rebuilt each time the tab opens, so it loads the data in initState.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  ProgressStats? _stats; // null until the attempts are loaded
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<AttemptRecord> attempts;
    try {
      attempts = await attemptStore.loadAttempts();
    } catch (_) {
      attempts = [];
    }
    if (!mounted) return;
    setState(() {
      _now = DateTime.now();
      _stats = ProgressStats.fromAttempts(attempts, _now);
    });
  }

  Future<void> _openTopic(Topic topic) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TopicPathScreen(topic: topic)),
    );
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return Scaffold(
      body: stats == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _sections(stats),
            ),
    );
  }

  List<Widget> _sections(ProgressStats stats) {
    final totalDrills = [
      for (final t in appTopics) ...t.drills.where((d) => !d.comingSoon),
    ].length;
    final accuracy = stats.overallAccuracy;
    final speed = stats.averageSecondsPerStep;
    final skills = stats.skillStats();

    return [
      const Text(
        'Your progress',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          StatCard(label: 'XP', value: '${stats.totalXp}'),
          StatCard(label: 'Streak (days)', value: '${stats.streakDays}'),
          StatCard(
            label: 'Drills passed',
            value: '${stats.passedDrillTotal} / $totalDrills',
          ),
          StatCard(
            label: 'Accuracy',
            value: accuracy == null ? '-' : '${(accuracy * 100).round()}%',
          ),
          StatCard(
            label: 'Speed',
            value: speed == null
                ? '-'
                : '${speed.toStringAsFixed(1)} s per step',
          ),
        ],
      ),
      const SectionTitle('This week'),
      WeekRow(days: stats.daysWithPass(_now, 7), now: _now),
      const SectionTitle('Logic mastery'),
      _buildRadar(stats),
      const SectionTitle('Topics'),
      for (final topic in appTopics) _buildTopicRow(stats, topic),
      const SectionTitle('Needs practice'),
      if (skills.isEmpty)
        const Text(
          'Play a few drills and your weakest skills will show up here.',
        )
      else
        for (final s in skills) _buildSkillRow(s),
    ];
  }

  Widget _buildRadar(ProgressStats stats) {
    // 0 when a topic has no data
    final values = [
      for (final t in appTopics) stats.accuracyOfTopic(t.id) ?? 0.0,
    ];
    final labels = [for (final t in appTopics) t.label];
    final description = [
      for (var i = 0; i < labels.length; i++)
        '${labels[i]} ${(values[i] * 100).round()}%',
    ].join(', ');

    return Center(
      child: Semantics(
        label: 'Logic mastery: $description',
        child: ExcludeSemantics(
          // grows from 0 to 1 once, when the screen opens
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            builder: (context, progress, _) =>
                RadarChart(labels: labels, values: values, progress: progress),
          ),
        ),
      ),
    );
  }

  Widget _buildTopicRow(ProgressStats stats, Topic topic) {
    final accuracy = stats.accuracyOfTopic(topic.id);
    final passed = stats.passedCount(topic);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openTopic(topic),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              topic.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: AnimatedBar(value: accuracy ?? 0)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 44,
                  child: Text(
                    accuracy == null ? '' : '${(accuracy * 100).round()}%',
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            Text(
              accuracy == null
                  ? 'Not started yet'
                  : '$passed/${topic.drills.length} drills passed',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillRow(SkillStat skill) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(skill.skill)),
          Expanded(
            flex: 2,
            child: AnimatedBar(value: skill.accuracy, color: AppColors.accent),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '${(skill.accuracy * 100).round()}%',
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
