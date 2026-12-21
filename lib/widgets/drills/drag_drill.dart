import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../services/drill_session.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Drag drill: drag the pointer marker (e.g. "i") onto an array cell.
/// Dropping on a cell is the answer. Dropping anywhere else just sends the
/// marker back, with no penalty.
class DragDrill extends StatefulWidget {
  const DragDrill({super.key, required this.step, required this.onAnswered});

  final DrillStep step;
  final void Function(bool correct) onAnswered;

  @override
  State<DragDrill> createState() => _DragDrillState();
}

class _DragDrillState extends State<DragDrill> {
  int? _droppedIndex; // null = not answered yet
  bool _correct = false;

  String get _pointerName =>
      widget.step.pointers.isEmpty ? 'p' : widget.step.pointers.keys.first;

  void _drop(int cellIndex) {
    if (_droppedIndex != null) return; // ignore extra input
    final correct = checkDrag(widget.step, cellIndex);
    setState(() {
      _droppedIndex = cellIndex;
      _correct = correct;
    });
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final answered = _droppedIndex != null;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < widget.step.array.length; i++)
              Expanded(child: _buildCell(i)),
          ],
        ),
        const SizedBox(height: 24),
        if (!answered) ...[
          Text('Drag $_pointerName onto a cell'),
          const SizedBox(height: 8),
          Draggable<String>(
            data: _pointerName,
            // what the finger carries (needs Material for its text style)
            feedback: Material(color: Colors.transparent, child: _marker(64)),
            childWhenDragging: Opacity(opacity: 0.3, child: _marker(56)),
            child: _marker(56),
          ),
        ] else
          Text('$_pointerName placed at index $_droppedIndex'),
      ],
    );
  }

  Widget _buildCell(int index) {
    final answered = _droppedIndex != null;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !answered,
      onAcceptWithDetails: (_) => _drop(index),
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;
        var borderColor = Colors.black26;
        if (answered && index == widget.step.correctIndex) {
          borderColor = AppColors.success;
        } else if (answered && index == _droppedIndex && !_correct) {
          borderColor = AppColors.error;
        } else if (hovering) {
          borderColor = AppColors.primary;
        }

        return Column(
          children: [
            Container(
              height: 56,
              constraints: const BoxConstraints(minWidth: 48),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hovering ? const Color(0xFFCCFBF1) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 3),
              ),
              child: Text(
                widget.step.array[index],
                style: const TextStyle(
                  fontFamily: codeFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text('$index', style: const TextStyle(color: Colors.black54)),
            // the marker stays under the cell it was dropped on
            if (_droppedIndex == index) _marker(36),
          ],
        );
      },
    );
  }

  Widget _marker(double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        _pointerName,
        style: TextStyle(
          fontFamily: codeFontFamily,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}
