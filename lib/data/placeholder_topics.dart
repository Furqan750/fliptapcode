import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import '../models/topic.dart';
import 'loops_bug_drill.dart';
import 'loops_drag_drill.dart';
import 'loops_flip_drill.dart';
import 'loops_lesson.dart';
import 'loops_order_drill.dart';

// Placeholder drills for the topics that are not written yet.

/// Builds the four placeholder drills (one per type) for a topic.
List<Drill> _makeDrills(String topicId) {
  return DrillType.values.map((type) {
    return Drill(
      id: '${topicId}_${type.name}',
      topicId: topicId,
      type: type,
      title: '${type.label} drill',
      comingSoon: true, // not written yet
      codeLines: const ['int i = 0;', 'while (i < 3) {', '  i++;', '}'],
      steps: const [
        DrillStep(
          instruction: 'Placeholder question',
          explanation: 'Placeholder explanation',
          skill: 'Placeholder skill',
          options: ['True', 'False'],
        ),
      ],
    );
  }).toList();
}

final List<Topic> placeholderTopics = [
  Topic(
    id: 'loops',
    title: 'Loops and termination',
    description: 'Will the loop ever stop?',
    // the four real drills of this topic
    drills: [loopsFlipDrill, loopsDragDrill, loopsOrderDrill, loopsBugDrill],
    lesson: loopsLesson,
  ),
  Topic(
    id: 'pointers',
    title: 'Pointers and references',
    description: 'Follow where each pointer goes.',
    drills: _makeDrills('pointers'),
  ),
  Topic(
    id: 'recursion',
    title: 'Recursion and call stack',
    description: 'Trace every call and return.',
    drills: _makeDrills('recursion'),
  ),
  Topic(
    id: 'searching',
    title: 'Searching and sorting',
    description: 'Step through the classic algorithms.',
    drills: _makeDrills('searching'),
  ),
  Topic(
    id: 'structures',
    title: 'Data structures',
    description: 'Trees, heaps and hash tables.',
    drills: _makeDrills('structures'),
  ),
];
