import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';

/// The card at the top of the replay: where it went wrong and which skill
/// to review. [results] has one entry per answered step.
class ReplaySummary extends StatelessWidget {
  const ReplaySummary({super.key, required this.drill, required this.results});

  final Drill drill;
  final List<bool> results;

  @override
  Widget build(BuildContext context) {
    final total = drill.steps.length;
    final answered = results.length;
    final mistakeIndex = results.indexOf(false); // -1 = no mistake

    final lines = <String>[];
    if (mistakeIndex < 0 && answered == total) {
      lines.add('Perfect run! Every step was correct.');
    } else if (mistakeIndex >= 0) {
      lines.add('You went wrong at step ${mistakeIndex + 1} of $total.');
      lines.add('Skill to review: ${drill.steps[mistakeIndex].skill}');
    } else {
      lines.add('You made no mistakes, but the drill ended early.');
    }
    if (answered < total) {
      lines.add(
        answered == total - 1
            ? 'Step $total was not reached.'
            : 'Steps ${answered + 1} to $total were not reached.',
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines.length; i++)
              Text(
                lines[i],
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
