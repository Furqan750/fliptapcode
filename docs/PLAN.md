# Flip Tap Code: project plan

## Idea
Students understand an algorithm but get stuck tracing it in exams. Flip Tap Code gives short
(about 45 second) drills where they run the logic with touch gestures, with vibration and
visual feedback. No typing of code.

## Drill types
| Type | Action | Widgets |
|---|---|---|
| flip | Choose True/False or left/right on a flip card | GestureDetector, AnimationController, Transform |
| drag | Drag a pointer marker onto an array cell or node | Draggable, DragTarget |
| order | Put logic steps in order | ReorderableListView |
| bug | Tap the code line that breaks the logic | ListView, InkWell |

## Content
5 topics, 4 drills each (one per type), 20 in total:
Loops and termination; Pointers and references; Recursion and call stack;
Searching and sorting; Data structures (trees, heaps, hash tables).
Questions are Dart constants. Every answer must be checked by hand-tracing.

Each drill: id, topic, type, title, code lines, list of steps.
Each step: instruction, visible state (array, pointers, variables), correct answer,
explanation, skill tag (for example "Loop condition", "Pointer re-linking", "Recursive base case").

## Screens
1. Splash: animated logo and title (about 2.8 seconds, tap to skip), then Home.
2. Home: five topic cards, streak, XP, "Practice weak topic" button.
3. Topic path: the lesson and 4 drills as a vertical path; locked, open or passed.
4. Drill: progress bar, timer, 3 hearts, instruction, drill widget, green/red feedback panel.
5. Result: pass or fail, accuracy, time, XP, buttons Replay / Next / Home.
6. Replay: steps through the drill, highlighting where the student went wrong.
7. Progress: per-topic bars, overall accuracy, average speed, streak, weakest skills.
8. Settings: vibration on/off, reset progress (with confirm dialog).
Bottom navigation bar: Home, Progress, Settings.

## Learn
Each topic can have a short lesson that the student reads before the drills.
- The topic path shows a "Learn first" node above the four drills. It is never locked.
  A topic without a lesson shows it greyed with "Soon".
- A lesson is a few swipeable cards. Each card has a title, 2-3 short sentences and an
  example code box. The student presses "Next step" to run the code one line at a time:
  the current line is highlighted and the variables are shown after each step.
- The last page says "Ready to practise?" with a "Start practice" button.
- After a failed drill, the Result screen offers "Review lesson".
- Lessons are Dart constants, like the drills. No database is used.

## Game rules
- 3 hearts per drill; a wrong step costs one. At 0 the drill is failed.
- 45 second timer (60 seconds for order and bug drills); a click each second in the last 10. At 0 the drill is failed.
- XP: 10 for passing, +5 with no mistakes.
- A drill unlocks when the one before it in the same topic is passed. The first drill and the lesson are always open. All topics are open.
- Streak: consecutive days with at least one passed drill.
- Weak topic: lowest accuracy among topics already attempted.

## Vibration (Flutter `HapticFeedback`)
Right: lightImpact. Wrong: two heavyImpacts about 120 ms apart. Countdown: selectionClick.
Must respect the Settings switch. Must be tested on a real phone.

## Storage (SQLite)
- attempts(id, drill_id, topic, passed, correct, wrong, seconds, xp, created_at)
- step_results(id, attempt_id, skill, correct)
- settings(key, value)
The database is version 2: version 1 had the first two tables, the upgrade adds `settings` and keeps all data.
XP, streak, unlocks and weak topic are calculated from these tables, not stored separately.

## State
`setState` only. Screens read from the database in `initState`, and reload after
`await Navigator.push(...)` returns.

## Folders
lib/main.dart, lib/theme/, lib/models/, lib/data/, lib/services/, lib/screens/, lib/widgets/ (drills in lib/widgets/drills/), test/, tool/, docs/

## Look
Friendly, game-like, inspired by learning apps but with its own identity (no copied mascots
or art). Primary teal #0F766E, success green #16A34A, error red #DC2626, accent amber #F59E0B.
Large rounded cards and buttons, monospace font for code.

## Stages (all done)
1. Setup, theme, models, all screens as placeholders with navigation
2. Flip drill complete: timer, hearts, feedback, vibration
3. Drag and order drills
4. Bug drill and SQLite saving
5. Result, Progress, streak, unlocking, Settings
6. Replay, animations (including Hero), all 20 drills
7. Tests, polish, release APK


Stages 1 to 7 are finished. Extra work done at the end: app name and icon, native and animated splash,
portrait lock, the countdown moved into its own widget (see docs/DEVTOOLS_OPTIMIZATION.md), release
signing, and a GitHub Actions workflow.
