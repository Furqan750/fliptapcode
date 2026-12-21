import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Streak and XP, shown at the top of the Home tab.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.streakDays, required this.xp});

  final int streakDays;
  final int xp;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);

    return Row(
      children: [
        const Icon(Icons.local_fire_department, color: AppColors.accent),
        const SizedBox(width: 4),
        Text('$streakDays day streak', style: style),
        const SizedBox(width: 24),
        const Icon(Icons.star, color: AppColors.accent),
        const SizedBox(width: 4),
        Text('$xp XP', style: style),
      ],
    );
  }
}
