import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../services/drill_session.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Bug drill: tap the code line that breaks the goal. After the tap the
/// buggy line turns red, and a wrong tap is marked in amber.
class BugDrill extends StatefulWidget {
  const BugDrill({
    super.key,
    required this.step,
    required this.lines,
    required this.onAnswered,
  });

  final DrillStep step;

  /// The code to show (the step's own lines, or the drill's lines).
  final List<String> lines;
  final void Function(bool correct) onAnswered;

  @override
  State<BugDrill> createState() => _BugDrillState();
}

class _BugDrillState extends State<BugDrill> {
  int? _tappedLine; // null = not answered yet

  void _tap(int line) {
    if (_tappedLine != null) return; // ignore extra taps
    setState(() => _tappedLine = line);
    widget.onAnswered(checkBug(widget.step, line));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.step.instruction,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Tap the line that has the bug.'),
        const SizedBox(height: 12),
        for (var i = 0; i < widget.lines.length; i++) _buildLine(i),
      ],
    );
  }

  Widget _buildLine(int index) {
    final answered = _tappedLine != null;
    final isBug = index == widget.step.correctIndex;
    final wrongTap = answered && index == _tappedLine && !isBug;

    var background = const Color(0xFF1E293B);
    if (answered && isBug) background = AppColors.error;
    if (wrongTap) background = const Color(0xFF92400E); // dark amber

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _tap(index),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.lines[index],
                    style: const TextStyle(
                      fontFamily: codeFontFamily,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (answered && isBug)
                  const Text('BUG', style: TextStyle(color: Colors.white)),
                if (wrongTap)
                  const Text('your tap', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
