import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/haptic_service.dart';
import '../theme/app_colors.dart';

/// The drill countdown. It owns the Timer and calls its OWN setState every
/// second, so only this small widget is rebuilt each second, not the whole
/// drill screen (see docs/DEVTOOLS_OPTIMIZATION.md).
class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    super.key,
    required this.totalSeconds,
    required this.paused,
    required this.onSecondChanged,
    required this.onTimeUp,
  });

  final int totalSeconds;

  /// true while the feedback panel or the quit dialog is open
  final bool paused;

  /// Called every second with the seconds that are left.
  final void Function(int secondsLeft) onSecondChanged;

  /// Called once when the time reaches 0.
  final VoidCallback onTimeUp;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late int _secondsLeft = widget.totalSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onTick() {
    if (widget.paused) return; // the clock waits while paused
    setState(() => _secondsLeft--);
    widget.onSecondChanged(_secondsLeft);
    if (_secondsLeft <= 0) {
      _timer?.cancel();
      widget.onTimeUp();
    } else if (_secondsLeft <= 10) {
      HapticService.tick(); // a small click in the last 10 seconds
    }
  }

  @override
  Widget build(BuildContext context) {
    // The last 10 seconds turn red and the number pulses (grows) each second.
    final urgent = _secondsLeft <= 10;
    final color = urgent ? AppColors.error : AppColors.primary;

    return AnimatedScale(
      scale: urgent && _secondsLeft.isOdd ? 1.25 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: color),
          const SizedBox(width: 4),
          Text(
            '${_secondsLeft}s',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
