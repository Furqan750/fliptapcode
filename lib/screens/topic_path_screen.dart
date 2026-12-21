import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/topic.dart';
import '../theme/app_colors.dart';
import 'drill_screen.dart';

/// Screen 3. Shows the four drills of a topic as a vertical path.
/// Everything is open for now. Locking comes in a later stage.
class TopicPathScreen extends StatelessWidget {
  const TopicPathScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final drill in topic.drills) ...[
            _DrillNode(
              drill: drill,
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

class _DrillNode extends StatelessWidget {
  const _DrillNode({required this.drill, required this.onTap});

  final Drill drill;
  final VoidCallback onTap;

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
                backgroundColor: drill.comingSoon
                    ? Colors.black26
                    : AppColors.primary,
                child: const Icon(
                  Icons.play_arrow,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                drill.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (drill.comingSoon)
                const Text('Soon', style: TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
