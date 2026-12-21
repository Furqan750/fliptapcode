import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Streak and XP, shown at the top of the Home tab.
/// A Wrap moves the XP to a second line when the screen is narrow or the
/// text is large, instead of overflowing.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.streakDays, required this.xp});

  final int streakDays;
  final int xp;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _item(Icons.local_fire_department, '$streakDays day streak'),
        _item(Icons.star, '$xp XP'),
      ],
    );
  }

  Widget _item(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.accent),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
