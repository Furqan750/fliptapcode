import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/drill_type.dart';
import '../models/topic.dart';
import '../theme/app_colors.dart';
import 'coming_soon_screen.dart';
import 'drill_screen.dart';

/// Screen 3. Shows the four drills of a topic as a vertical path.
/// Placeholder: every drill is open. Locking comes in Stage 5.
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
                    builder: (_) => drill.type == DrillType.flip
                        ? DrillScreen(drill: drill)
                        : ComingSoonScreen(drill: drill),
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
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.play_arrow, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                drill.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
