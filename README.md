# Flip Tap Code

Practise tracing algorithms by touch: flip, drag, order and bug drills for computer science students.

[![Flutter CI](https://github.com/Furqan750/fliptapcode/actions/workflows/flutter.yml/badge.svg)](https://github.com/Furqan750/fliptapcode/actions/workflows/flutter.yml)

## The problem and the idea
Many students understand an algorithm when they read it, but get stuck when an exam asks them to
**trace** it by hand: what is `i` after the third pass, where does the pointer land, which call
returns first? Reading more code does not train this skill. Tracing it step by step does.

Flip Tap Code turns tracing into short drills of about 45 seconds. The student does not type
any code. They flip a card, drag a marker, put steps in order or tap the line with the bug. The
phone answers with colours and vibration. A short lesson before each topic explains the idea,
and a replay screen shows exactly where the reasoning went wrong. The app works fully offline.

## Features
- 5 topics, each with a lesson (4 cards) and 4 drill types (20 drills in total).
- Haptic feedback: a light tap for a right answer, two strong taps for a wrong one, a click in the last 10 seconds.
- 3 hearts and a 45 second timer (60 seconds for order and bug drills).
- XP and a daily streak.
- Drills unlock one by one inside a topic.
- Progress screen with stat cards, a weekly streak, a radar chart of the five topics and the weakest skills.
- Replay of a finished drill, starting at the first mistake.
- "Practice weak topic" opens the weakest drill for you.
- Offline first: no account, no internet, results are saved in SQLite on the phone.
- Settings: vibration switch, reset progress.

## Screens
| Screen | What it does |
|---|---|
| Splash | Animated logo, then fades to Home (tap to skip) |
| Home | Topic cards with accuracy, streak, XP and the "Practice weak topic" button |
| Topic path | The lesson and the 4 drills as a path (passed, open or locked) |
| Lesson | Swipeable cards; step through the example code line by line |
| Drill | Progress bar, hearts, timer, instruction, the drill widget and the green/red feedback panel |
| Result | Pass or fail, correct answers, time, hearts, XP earned and the next actions |
| Replay | Steps through the attempt and shows the first mistake and the correct answers |
| Progress | Numbers, weekly streak, radar chart, topic bars and weakest skills |
| Settings | Vibration switch, vibration test buttons, reset progress, about |

## Screenshots
| | | |
|---|---|---|
| ![Splash](docs/screenshots/01_splash.png) | ![Home](docs/screenshots/02_home.png) | ![Topic path](docs/screenshots/03_topic_path.png) |
| ![Lesson](docs/screenshots/04_lesson.png) | ![Flip drill](docs/screenshots/05_flip_drill.png) | ![Drag drill](docs/screenshots/06_drag_drill.png) |
| ![Order drill](docs/screenshots/07_order_drill.png) | ![Bug drill](docs/screenshots/08_bug_drill.png) | ![Result](docs/screenshots/09_result.png) |
| ![Replay](docs/screenshots/10_replay.png) | ![Progress](docs/screenshots/11_progress.png) | ![Settings](docs/screenshots/12_settings.png) |

## Topics and drills
| Topic | Lesson cards | Flip | Drag | Order | Bug |
|---|---|---|---|---|---|
| Loops and termination | What is a loop? / Why loops must end / Tracing a sum / The off-by-one mistake | Will it loop again? | Where does it stop? | Order the steps | Find the bug |
| Pointers and references | What is a pointer? / Two pointers moving inward / References and linked nodes / Re-linking to skip a node | True or false pointer? | Where does p land? | Order the pointer steps | Find the pointer bug |
| Recursion and call stack | What is recursion? / The call stack / Returning values / No base case, no end | True or false call? | Where does it return? | Order the recursion steps | Find the recursion bug |
| Searching and sorting | Linear search / Binary search / Bubble sort / Sorted lists only | True or false search? | Which position is checked? | Order the search and sort steps | Find the search bug |
| Data structures | Binary search tree / Walking a tree in order / Min-heap / Hash table | True or false structure? | Which position? | Order the structure steps | Find the structure bug |

## Game rules
- **Hearts:** 3 per drill. A wrong answer costs one heart. At 0 hearts the drill is failed.
- **Timer:** 45 seconds for flip and drag drills, 60 seconds for order and bug drills. The clock waits while the feedback panel or the quit dialog is open. When it reaches 0 the drill is failed.
- **XP:** 10 for passing a drill, 5 more when there was no mistake (15 in total). A failed drill gives 0.
- **Unlocking:** the first drill of a topic is always open. A drill opens when the drill before it was passed at least once. The lesson is never locked.
- **Streak:** the number of days in a row with at least one passed drill. If you have not played today yet, yesterday still counts.
- **Weak topic:** the topic with the lowest accuracy among the topics you have played. The button opens its weakest drill.

## Tech stack
- Flutter and Dart (Android), `setState` for state, `Navigator` for navigation.
- `sqflite` and `path` for the local SQLite database.
- `HapticFeedback` from Flutter's services for vibration.
- Dev-only tools (not part of the app): `flutter_launcher_icons` and `flutter_native_splash`.

### How the course topics are used
| Course topic | Where it is used |
|---|---|
| Dart OOP and SOLID | `lib/models/` (immutable classes), `lib/services/attempt_store.dart`, `settings_store.dart` (small abstract interfaces, Interface Segregation and Dependency Inversion), `sqlite_attempt_store.dart` (implements both), `progress_stats.dart` (one job: calculate numbers) |
| Widgets and layouts | `lib/widgets/` (small reusable widgets), `lib/screens/progress_screen.dart` (Wrap, ListView, Row, Column), `lib/widgets/progress_widgets.dart` |
| Navigation | `Navigator.push`, `pushReplacement` and `popUntil` in `lib/screens/` (for example `home_screen.dart`, `drill_screen.dart`, `result_screen.dart`); fade route in `splash_screen.dart` |
| Rich input widgets | `SwitchListTile`, `AlertDialog` and `SnackBar` in `settings_screen.dart`; `ReorderableListView` in `lib/widgets/drills/order_drill.dart`; `Draggable` and `DragTarget` in `lib/widgets/drills/drag_drill.dart`; `InkWell` in `bug_drill.dart` |
| Scaffold and gestures | `Scaffold`, `NavigationBar` in `home_screen.dart`; swipe and tap on the flip card in `lib/widgets/drills/flip_drill.dart`; `GestureDetector` skip in `splash_screen.dart` |
| State with `setState` | Every screen. It is enough here: each screen owns a small amount of state and reloads from SQLite in `initState` and after `await Navigator.push(...)`. No extra state package is needed. |
| SQLite persistence | `lib/services/sqlite_attempt_store.dart`; used by `drill_screen.dart` (save), `home_screen.dart`, `progress_screen.dart`, `topic_path_screen.dart` (load) |
| Native hardware (haptics) | `lib/services/haptic_service.dart`; used in `drill_screen.dart`, `countdown_timer.dart`, `lesson_card_view.dart`, `replay_screen.dart`, `settings_screen.dart` |
| Animations | Hero in `topic_card.dart` and `topic_path_screen.dart`; implicit animations (`AnimatedContainer`, `AnimatedSwitcher`, `AnimatedScale`, `TweenAnimationBuilder`) in `drill_header.dart`, `result_screen.dart`, `progress_widgets.dart`; `AnimationController` in `splash_screen.dart` and `flip_drill.dart`; `CustomPainter` in `app_logo.dart` and `radar_chart.dart` |
| Testing | Unit tests (`drill_session_test.dart`, `progress_stats_test.dart`, `*_data_test.dart`), widget tests (`widget_test.dart`, `replay_widget_test.dart`, `layout_test.dart`), and a mocked service test (`failing_store_test.dart`) |
| CI/CD with GitHub Actions | `.github/workflows/flutter.yml` (format, analyze, test, release build, upload APK) |
| Release APK | `android/app/build.gradle.kts` (signing from `key.properties`), `flutter build apk --release` |

## Architecture
```
screens  ->  services  ->  stores (abstract)  ->  SQLite / in memory
(widgets)    (rules)        AttemptStore, SettingsStore
```
- **Screens and widgets** draw the UI and call services. They only know the abstract stores.
- **Services** are plain Dart: `DrillSession` (hearts, answers), `ProgressStats` (XP, streak, accuracy, unlocking), `AttemptBuilder`, `HapticService`.
- **Stores** save and load data. The real app uses `SqliteAttemptStore`. The tests use `InMemoryAttemptStore` and `InMemorySettingsStore` (and a hand-written failing store).

```
lib/
  main.dart            start-up, portrait lock, store setup
  theme/               colours and theme
  models/              Drill, DrillStep, Topic, Lesson, AttemptRecord ...
  data/                topics, lessons and drills (Dart constants)
  services/            game rules, statistics, stores, haptics
  screens/             one file per screen
  widgets/             reusable widgets (widgets/drills/ for the four drill types)
test/                  unit, widget and mocked-service tests
tool/                  script that draws the app icon PNGs
docs/                  plan, DevTools notes, screenshots
```

## Database
SQLite file `fliptapcode.db`, version 2.

| Table | Columns |
|---|---|
| `attempts` | id, drill_id, topic, passed, correct, wrong, seconds, xp, created_at |
| `step_results` | id, attempt_id, skill, correct |
| `settings` | key (primary key), value |

**Migration 1 to 2:** version 1 had `attempts` and `step_results`. Version 2 adds the `settings`
table. `onUpgrade` only creates the new table when `oldVersion < 2`, so the results of a student
who updates the app are kept. XP, streak, unlocking and weak topic are always calculated from
these tables, they are not stored separately.

## How to run, test and build
```
flutter pub get
flutter run
flutter test
flutter analyze
flutter build apk --release
```
`flutter build apk --release` works without any setup (it then uses the debug key). To sign with
your own key, create `android/key.properties` and a keystore. These files are **not** in the
repository and must never be committed.

## Author
Furqan Ali, Air University, Mobile Computing (CS-281) lab project.
