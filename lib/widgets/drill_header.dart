import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'countdown_timer.dart';

/// Top row of the drill screen: close button, progress bar, hearts, timer.
class DrillHeader extends StatelessWidget {
  const DrillHeader({
    super.key,
    required this.progress,
    required this.hearts,
    required this.maxHearts,
    required this.totalSeconds,
    required this.paused,
    required this.onSecondChanged,
    required this.onTimeUp,
    required this.onClose,
  });

  final double progress;
  final int hearts;
  final int maxHearts;
  final int totalSeconds;
  final bool paused;
  final void Function(int secondsLeft) onSecondChanged;
  final VoidCallback onTimeUp;
  final VoidCallback onClose;

  /// A heart that swaps with a small scale animation when it is lost:
  /// red and filled becomes grey and empty.
  Widget _buildHeart(bool full) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        full ? Icons.favorite : Icons.favorite_border,
        key: ValueKey(full), // a new key tells the switcher to animate
        color: full ? AppColors.error : Colors.black38,
        size: 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  color: AppColors.success,
                  backgroundColor: Colors.black12,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                for (var i = 0; i < maxHearts; i++) _buildHeart(i < hearts),
              ],
            ),
            CountdownTimer(
              totalSeconds: totalSeconds,
              paused: paused,
              onSecondChanged: onSecondChanged,
              onTimeUp: onTimeUp,
            ),
          ],
        ),
      ],
    );
  }
}
