import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../theme/app_colors.dart';

/// Big rounded card for one topic on the Home screen.
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.topic,
    required this.onTap,
    this.accuracyText,
  });

  final Topic topic;
  final VoidCallback onTap;

  /// Small line under the description, e.g. "Accuracy: 80%". Hidden if null.
  final String? accuracyText;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // the icon flies to the topic path screen (same Hero tag)
              Hero(
                tag: 'topic-${topic.id}',
                child: const Material(
                  color: Colors.transparent,
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.code, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(topic.description),
                    if (accuracyText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        accuracyText!,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
