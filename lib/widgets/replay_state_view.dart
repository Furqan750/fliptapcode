import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/drill_step.dart';
import '../models/drill_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The visible state of one step in the replay: variable chips (amber when
/// the value changed since the step before) and the array with its markers.
/// For drag drills the marker slides to the correct cell.
class ReplayStateView extends StatefulWidget {
  const ReplayStateView({
    super.key,
    required this.step,
    required this.previousStep,
    required this.type,
  });

  final DrillStep step;

  /// The step before this one, or null on the first step.
  final DrillStep? previousStep;
  final DrillType type;

  @override
  State<ReplayStateView> createState() => _ReplayStateViewState();
}

class _ReplayStateViewState extends State<ReplayStateView> {
  bool _slid = false; // false = marker at its start cell
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.type == DrillType.drag) {
      // wait a moment, then slide the marker to the correct cell
      _timer = Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _slid = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step.variables.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in step.variables.entries) _chip(e.key, e.value),
            ],
          ),
        if (step.array.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildArray(step),
        ],
      ],
    );
  }

  Widget _chip(String name, String value) {
    final before = widget.previousStep?.variables[name];
    final changed = before != null && before != value;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: changed ? AppColors.accent.withValues(alpha: 0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: changed ? AppColors.accent : Colors.black12),
      ),
      child: Text(
        '$name = $value',
        style: const TextStyle(
          fontFamily: codeFontFamily,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildArray(DrillStep step) {
    final isDrag = widget.type == DrillType.drag;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / step.array.length;
        return SizedBox(
          height: 104,
          child: Stack(
            children: [
              Row(
                children: [
                  for (var i = 0; i < step.array.length; i++)
                    Expanded(child: _cell(step, i, isDrag)),
                ],
              ),
              for (final e in step.pointers.entries)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  top: 62,
                  width: cellWidth,
                  left: _cellOf(e.value, isDrag, step) * cellWidth,
                  child: Center(child: _marker(e.key)),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Which cell a marker is over. In drag drills it moves to the answer.
  int _cellOf(int startCell, bool isDrag, DrillStep step) {
    return isDrag && _slid ? step.correctIndex : startCell;
  }

  Widget _cell(DrillStep step, int i, bool isDrag) {
    final correctCell = isDrag && i == step.correctIndex;
    return Column(
      children: [
        Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: correctCell
                ? AppColors.success.withValues(alpha: 0.3)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: correctCell ? AppColors.success : Colors.black26,
              width: correctCell ? 3 : 1,
            ),
          ),
          child: Text(
            step.array[i],
            style: const TextStyle(
              fontFamily: codeFontFamily,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text('$i', style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _marker(String name) {
    return Container(
      constraints: const BoxConstraints(minWidth: 28),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
