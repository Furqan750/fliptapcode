import '../models/topic.dart';
import 'loops_bug_drill.dart';
import 'loops_drag_drill.dart';
import 'loops_flip_drill.dart';
import 'loops_lesson.dart';
import 'loops_order_drill.dart';
import 'pointers_bug_drill.dart';
import 'pointers_drag_drill.dart';
import 'pointers_flip_drill.dart';
import 'pointers_lesson.dart';
import 'pointers_order_drill.dart';
import 'recursion_bug_drill.dart';
import 'recursion_drag_drill.dart';
import 'recursion_flip_drill.dart';
import 'recursion_lesson.dart';
import 'recursion_order_drill.dart';
import 'searching_bug_drill.dart';
import 'searching_drag_drill.dart';
import 'searching_flip_drill.dart';
import 'searching_lesson.dart';
import 'searching_order_drill.dart';
import 'structures_bug_drill.dart';
import 'structures_drag_drill.dart';
import 'structures_flip_drill.dart';
import 'structures_lesson.dart';
import 'structures_order_drill.dart';

// All five topics of the app. Each has a lesson and four drills.
// (A Drill can still be marked comingSoon: true, and a Topic can have
// lesson: null; the screens handle both.)
final List<Topic> appTopics = [
  Topic(
    id: 'loops',
    title: 'Loops and termination',
    description: 'Will the loop ever stop?',
    drills: [loopsFlipDrill, loopsDragDrill, loopsOrderDrill, loopsBugDrill],
    lesson: loopsLesson,
    shortLabel: 'Loops',
  ),
  Topic(
    id: 'pointers',
    title: 'Pointers and references',
    description: 'Follow where each pointer goes.',
    drills: [
      pointersFlipDrill,
      pointersDragDrill,
      pointersOrderDrill,
      pointersBugDrill,
    ],
    lesson: pointersLesson,
    shortLabel: 'Pointers',
  ),
  Topic(
    id: 'recursion',
    title: 'Recursion and call stack',
    description: 'Trace every call and return.',
    drills: [
      recursionFlipDrill,
      recursionDragDrill,
      recursionOrderDrill,
      recursionBugDrill,
    ],
    lesson: recursionLesson,
    shortLabel: 'Recursion',
  ),
  Topic(
    id: 'searching',
    title: 'Searching and sorting',
    description: 'Step through the classic algorithms.',
    drills: [
      searchingFlipDrill,
      searchingDragDrill,
      searchingOrderDrill,
      searchingBugDrill,
    ],
    lesson: searchingLesson,
    shortLabel: 'Search',
  ),
  Topic(
    id: 'structures',
    title: 'Data structures',
    description: 'Trees, heaps and hash tables.',
    drills: [
      structuresFlipDrill,
      structuresDragDrill,
      structuresOrderDrill,
      structuresBugDrill,
    ],
    lesson: structuresLesson,
    shortLabel: 'Structures',
  ),
];
