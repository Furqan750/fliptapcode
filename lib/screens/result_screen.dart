import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../services/drill_session.dart';
import '../theme/app_colors.dart';
import 'replay_screen.dart';

/// Screen 5. Shows the real result of the drill that just ended.
/// XP and the Next button come in a later stage.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.drill, required this.session});

  final Drill drill;
  final DrillSession session;

  @override
  Widget build(BuildContext context) {
    final passed = session.status == DrillStatus.passed;
    final color = passed ? AppColors.success : AppColors.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(
              passed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 96,
              color: color,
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
            const SizedBox(height: 24),
            _StatRow(
              label: 'Correct answers',
              value: '${session.correctCount} / ${drill.steps.length}',
            ),
            _StatRow(label: 'Time taken', value: '${session.secondsUsed} s'),
            _StatRow(
              label: 'Hearts left',
              value: '${session.hearts} / ${session.maxHearts}',
            ),
            const Spacer(),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReplayScreen(drill: drill)),
                );
              },
              child: const Text('Replay'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              // go back to the first screen on the stack, which is Home
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }

  String _reason() {
    switch (session.failReason) {
      case FailReason.noHearts:
        return 'You ran out of hearts.';
      case FailReason.timeUp:
        return 'Time ran out.';
      case FailReason.none:
        return session.wrongCount == 0
            ? 'No mistakes. Perfect!'
            : 'Well done. Try for no mistakes next time.';
    }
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
