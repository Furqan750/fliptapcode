import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../theme/app_colors.dart';
import 'drill_screen.dart';
import 'lesson_screen.dart';

/// Screen 3. Shows the lesson and the four drills of a topic as a vertical
/// path. Everything is open for now. Locking comes in a later stage.
class TopicPathScreen extends StatelessWidget {
  const TopicPathScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    final lesson = topic.lesson;

    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // The Learn node comes first and is never locked.
          _PathNode(
            title: 'Learn first',
            icon: Icons.menu_book,
            color: AppColors.accent,
            soon: lesson == null,
            onTap: lesson == null
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonScreen(lesson: lesson),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          for (final drill in topic.drills) ...[
            _PathNode(
              title: drill.title,
              icon: Icons.play_arrow,
              color: AppColors.primary,
              soon: drill.comingSoon,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DrillScreen(drill: drill, topic: topic),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

/// A round button with a title under it (used for Learn and for drills).
class _PathNode extends StatelessWidget {
  const _PathNode({
    required this.title,
    required this.icon,
    required this.color,
    required this.soon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;

  /// Not written yet: shown grey with a "Soon" label.
  final bool soon;

  /// null = nothing happens on tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // The circle and its title are both tappable.
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: soon ? Colors.black26 : color,
                child: Icon(icon, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (soon)
                const Text('Soon', style: TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
