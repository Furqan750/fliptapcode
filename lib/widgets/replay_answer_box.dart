import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import '../theme/app_colors.dart';

/// A box titled "Correct answer" with the right answer of one step
/// (written for each drill type) and the explanation under it.
class ReplayAnswerBox extends StatelessWidget {
  const ReplayAnswerBox({super.key, required this.drill, required this.step});

  final Drill drill;
  final DrillStep step;

  /// The correct answer as lines of text.
  List<String> _answerLines() {
    switch (drill.type) {
      case DrillType.flip:
        return [step.options[step.correctIndex]];
      case DrillType.drag:
        final cell = step.correctIndex;
        return ['Cell $cell (value ${step.array[cell]})'];
      case DrillType.order:
        return [
          for (var i = 0; i < step.correctOrder.length; i++)
            '${i + 1}. ${step.options[step.correctOrder[i]]}',
        ];
      case DrillType.bug:
        final lines = step.codeLines ?? drill.codeLines;
        return ['Line ${step.correctIndex + 1}: ${lines[step.correctIndex]}'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Correct answer',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 8),
          for (final line in _answerLines())
            Text(line, style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 12),
          Text(step.explanation),
        ],
      ),
    );
  }
}
