import 'package:material_ui/material_ui.dart';

import '../models/drill_step.dart';
import 'feedback_panel.dart';

/// The feedback panel of one answered step. For order drills it also lists
/// the correct order under the explanation.
class DrillFeedback extends StatelessWidget {
  const DrillFeedback({
    super.key,
    required this.step,
    required this.correct,
    required this.showCorrectOrder,
    required this.onContinue,
  });

  final DrillStep step;
  final bool correct;
  final bool showCorrectOrder;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final order = showCorrectOrder
        ? [
            for (var i = 0; i < step.correctOrder.length; i++)
              '${i + 1}. ${step.options[step.correctOrder[i]]}',
          ]
        : const <String>[];

    return FeedbackPanel(
      correct: correct,
      explanation: step.explanation,
      skill: step.skill,
      extraLines: order,
      onContinue: onContinue,
    );
  }
}
