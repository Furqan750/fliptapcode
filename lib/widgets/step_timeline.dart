import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A row of numbered circles, one per step of the drill.
/// green = correct, red = mistake, grey = not reached.
/// The current step has a teal outline. Tapping a circle jumps to it.
class StepTimeline extends StatelessWidget {
  const StepTimeline({
    super.key,
    required this.results,
    required this.total,
    required this.current,
    required this.onSelect,
  });

  /// One entry per ANSWERED step, in order.
  final List<bool> results;

  /// How many steps the drill has.
  final int total;

  /// Index (0-based) of the step being shown.
  final int current;

  final void Function(int index) onSelect;

  Color _colorOf(int i) {
    if (i >= results.length) return Colors.black26; // not reached
    return results[i] ? AppColors.success : AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < total; i++)
          // 48 px tap target around the circle
          InkWell(
            key: Key('timeline_$i'),
            customBorder: const CircleBorder(),
            onTap: () => onSelect(i),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _colorOf(i),
                    border: i == current
                        ? Border.all(color: AppColors.primary, width: 4)
                        : null,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
