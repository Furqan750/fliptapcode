import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A small card with a label and a big value (XP, streak, ...).
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A heading for a section of the Progress screen.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// The last 7 days as circles: green check = a drill was passed that day.
class WeekRow extends StatelessWidget {
  const WeekRow({super.key, required this.days, required this.now});

  /// Oldest first, the last item is today.
  final List<bool> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < days.length; i++)
          _DayCircle(
            passed: days[i],
            isToday: i == days.length - 1,
            letter: _letterOf(now, days.length - 1 - i),
          ),
      ],
    );
  }

  /// First letter of the weekday, [daysAgo] days before [now].
  static String _letterOf(DateTime now, int daysAgo) {
    final day = DateTime(now.year, now.month, now.day - daysAgo);
    return 'MTWTFSS'[day.weekday - 1]; // weekday: 1 = Monday ... 7 = Sunday
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.passed,
    required this.isToday,
    required this.letter,
  });

  final bool passed;
  final bool isToday;
  final String letter;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: passed ? AppColors.success : Colors.black12,
            border: isToday
                ? Border.all(color: AppColors.primary, width: 3)
                : null,
          ),
          child: passed ? const Icon(Icons.check, color: Colors.white) : null,
        ),
        const SizedBox(height: 4),
        Text(letter),
      ],
    );
  }
}

/// A bar that fills from 0 to [value] (0.0 to 1.0) with a small animation.
class AnimatedBar extends StatelessWidget {
  const AnimatedBar({super.key, required this.value, this.color});

  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final safe = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: safe),
      duration: const Duration(milliseconds: 600),
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: v,
          minHeight: 10,
          color: color ?? AppColors.primary,
          backgroundColor: Colors.black12,
        ),
      ),
    );
  }
}
