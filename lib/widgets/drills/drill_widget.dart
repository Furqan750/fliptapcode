import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../models/drill_type.dart';
import 'bug_drill.dart';
import 'drag_drill.dart';
import 'flip_drill.dart';
import 'order_drill.dart';

/// Picks the right drill widget for the drill type.
class DrillWidget extends StatelessWidget {
  const DrillWidget({
    super.key,
    required this.type,
    required this.step,
    required this.codeLines,
    required this.onAnswered,
  });

  final DrillType type;
  final DrillStep step;

  /// Code of this step (only the bug drill draws it itself).
  final List<String> codeLines;
  final void Function(bool correct) onAnswered;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case DrillType.flip:
        return FlipDrill(step: step, onAnswered: onAnswered);
      case DrillType.drag:
        return DragDrill(step: step, onAnswered: onAnswered);
      case DrillType.order:
        return OrderDrill(step: step, onAnswered: onAnswered);
      case DrillType.bug:
        return BugDrill(step: step, lines: codeLines, onAnswered: onAnswered);
    }
  }
}
