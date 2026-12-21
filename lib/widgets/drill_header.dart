import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Top row of the drill screen: close button, progress bar, hearts, timer.
class DrillHeader extends StatelessWidget {
  const DrillHeader({
    super.key,
    required this.progress,
    required this.hearts,
    required this.maxHearts,
    required this.secondsLeft,
    required this.onClose,
  });

  final double progress;
  final int hearts;
  final int maxHearts;
  final int secondsLeft;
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
    // The last 10 seconds turn red and the number pulses (grows) each second.
    final urgent = secondsLeft <= 10;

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
            AnimatedScale(
              scale: urgent && secondsLeft.isOdd ? 1.25 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  Icon(
                    Icons.timer,
                    color: urgent ? AppColors.error : AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${secondsLeft}s',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: urgent ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
