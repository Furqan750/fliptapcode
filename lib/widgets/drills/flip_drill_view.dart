import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../theme/app_colors.dart';
import 'flip_card.dart';

/// The statement card of the flip drill.
class FlipDrillView extends StatelessWidget {
  const FlipDrillView({
    super.key,
    required this.step,
    required this.result,
    required this.onAnswer,
  });

  final DrillStep step;

  /// null = not answered yet, true = right, false = wrong.
  final bool? result;

  /// Option index: 0 = True, 1 = False.
  final void Function(int optionIndex) onAnswer;

  @override
  Widget build(BuildContext context) {
    return FlipCard(
      key: const Key('flip-card'),
      statement: step.instruction,
      result: result,
      onSwipe: onAnswer,
    );
  }
}

/// The True / False buttons. The drill screen keeps them at the bottom so
/// they are always visible, even on a small phone.
class FlipAnswerButtons extends StatelessWidget {
  const FlipAnswerButtons({
    super.key,
    required this.options,
    required this.onAnswer,
  });

  final List<String> options;
  final void Function(int optionIndex) onAnswer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: i == 0
                      ? AppColors.primary
                      : AppColors.accent,
                  foregroundColor: i == 0 ? Colors.white : Colors.black,
                ),
                onPressed: () => onAnswer(i),
                child: Text(options[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
