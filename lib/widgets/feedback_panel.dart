import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Green (right) or red (wrong) panel with the explanation and a button.
/// [extraLines] is optional text under the explanation (the correct order).
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.correct,
    required this.explanation,
    required this.skill,
    required this.onContinue,
    this.extraLines = const [],
  });

  final bool correct;
  final String explanation;
  final String skill;
  final List<String> extraLines;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: 0.15), Colors.white),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : 'Not quite',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              Text('Skill: $skill', style: TextStyle(color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(explanation, style: const TextStyle(fontSize: 16)),
          if (extraLines.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Correct order:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final line in extraLines) Text(line),
          ],
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: onContinue,
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
