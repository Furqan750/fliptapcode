import 'lesson_card.dart';

/// A short lesson shown before the drills of a topic.
class Lesson {
  const Lesson({
    required this.id,
    required this.topicId,
    required this.title,
    required this.cards,
  });

  /// Unique id, e.g. "loops_lesson".
  final String id;

  /// Which topic this lesson belongs to (matches Topic.id).
  final String topicId;

  /// Name shown at the top of the lesson screen.
  final String title;

  /// The pages of the lesson, in order.
  final List<LessonCard> cards;
}
