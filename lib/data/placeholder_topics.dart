import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import '../models/topic.dart';
import 'loops_flip_drill.dart';

// PLACEHOLDER data for Stage 1. The real questions arrive in Stage 6.

/// Builds the four placeholder drills (one per type) for a topic.
List<Drill> _makeDrills(String topicId) {
  return DrillType.values.map((type) {
    return Drill(
      id: '${topicId}_${type.name}',
      topicId: topicId,
      type: type,
      title: '${type.label} drill',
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
    // the first drill (flip) is the real one, the rest are placeholders
    drills: [loopsFlipDrill, ..._makeDrills('loops').skip(1)],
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
