import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/topic.dart';
import '../services/attempt_builder.dart';
import '../services/drill_session.dart';
import '../services/progress_stats.dart';
import '../theme/app_colors.dart';
import 'drill_screen.dart';
import 'lesson_screen.dart';
import 'replay_screen.dart';

/// Screen 5. Shows the real result of the drill that just ended.
/// XP comes in a later stage.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.drill,
    required this.topic,
    required this.session,
    required this.secondsUsed,
  });

  final Drill drill;
  final Topic topic;
  final DrillSession session;
  final int secondsUsed;

  /// The drill after this one in the topic, or null if this is the last.
  Drill? get _nextDrill {
    final next = topic.drills.indexOf(drill) + 1;
    return next < topic.drills.length ? topic.drills[next] : null;
  }

  // Replace this screen with a drill, so Back goes to the topic path.
  void _openDrill(BuildContext context, Drill target) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DrillScreen(drill: target, topic: topic),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passed = session.passed;
    final color = passed ? AppColors.success : AppColors.error;
    final next = _nextDrill;
    final xp = xpFor(passed, session.wrongCount);
    // Same lock check as the topic path (a pass always opens the next drill).
    final nextOpen =
        next != null &&
        ProgressStats.fromAttempts([
          buildAttempt(session, secondsUsed, DateTime.now()),
        ], DateTime.now()).isUnlocked(topic, topic.drills.indexOf(next));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // the icon pops in (elasticOut gives a small bounce)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, value, child) =>
                Transform.scale(scale: value, child: child),
            child: Icon(
              passed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 96,
              color: color,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            passed ? 'Drill passed!' : 'Drill failed',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(_reason(), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          _buildXp(xp),
          const SizedBox(height: 24),
          _StatRow(
            label: 'Correct answers',
            value: '${session.correctCount} / ${drill.steps.length}',
          ),
          _StatRow(label: 'Time taken', value: '$secondsUsed s'),
          _StatRow(
            label: 'Hearts left',
            value: '${session.hearts} / ${session.maxHearts}',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _openDrill(context, drill),
            child: const Text('Try again'),
          ),
          if (!passed && topic.lesson != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(lesson: topic.lesson!),
                  ),
                );
              },
              child: const Text('Review lesson'),
            ),
          ],
          if (passed && next != null && nextOpen) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _openDrill(context, next),
              child: const Text('Next drill'),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to topic'),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReplayScreen(
                        drill: drill,
                        // one entry per answered step, from the session
                        results: [for (final r in session.records) r.correct],
                      ),
                    ),
                  );
                },
                child: const Text('Replay'),
              ),
              TextButton(
                // go back to the first screen on the stack, which is Home
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('Home'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// "+N XP" counting up from 0 (+0 XP after a failed drill).
  Widget _buildXp(int xp) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: xp),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, _) => Text(
        '+$value XP',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.accent,
        ),
      ),
    );
  }

  String _reason() {
    if (session.isFailedByHearts) return 'You ran out of hearts.';
    if (session.timedOut) return 'Time is up.';
    return session.wrongCount == 0
        ? 'No mistakes. Perfect!'
        : 'Well done. Try for no mistakes next time.';
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
