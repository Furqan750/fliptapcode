# DevTools optimisation: the drill timer

## The problem
The drill screen has a countdown timer. In the old code the timer lived inside
`DrillScreen` and called `setState` **every second**. A `setState` rebuilds the
whole screen, so every second Flutter rebuilt:

- the header (close button, progress bar, hearts),
- the code box and variable chips,
- the drill widget (flip card, array cells, order list or bug lines),
- the feedback panel.

Only the number of seconds had changed, so almost all of this work was wasted.

## The change
The countdown now lives in its own small widget,
`lib/widgets/countdown_timer.dart` (`CountdownTimer`):

- It owns the `Timer.periodic` and calls **its own** `setState` each second, so only
  the timer text and its icon are rebuilt.
- It receives `totalSeconds`, `paused`, `onSecondChanged` and `onTimeUp`.
  It also turns red and plays `HapticService.tick()` in the last 10 seconds.
- `DrillScreen` keeps the latest seconds in a plain field (`_secondsLeft`). It does
  not call `setState` for it. It only uses the value for the "time taken" on the
  Result screen. Pausing (feedback panel, quit dialog) works with the `paused` flag.

The test `test/countdown_timer_test.dart` ("only the timer rebuilds, not its
parent") checks that the parent is not rebuilt when the seconds change.

## Commits
| | Commit |
|---|---|
| Before (timer inside DrillScreen, setState every second) | `69702d8` |
| After (timer in its own widget) | `4598b99` |

To compare, check out each commit in turn: `git checkout 69702d8` and
`git checkout 4598b99`. Go back with `git checkout main`.

## How to measure it in DevTools
1. Connect your phone and run the app in **profile or debug mode**:
   `flutter run` (then press the link to open DevTools) or start DevTools from
   Android Studio.
2. Open the **Flutter Inspector** tab.
3. Turn on **Track widget rebuilds** (the counters appear next to the widgets in the
   Widget tree).
4. In the app open a topic and start a drill (for example the Loops flip drill).
   Do not answer any question.
5. Press **Reset** (the rebuild counters) in DevTools, then wait exactly **10
   seconds**.
6. Write down the rebuild counts for `DrillScreen`, `DrillHeader`, the drill widget
   (for example `FlipDrill`) and `CountdownTimer` (only in the "after" version).
7. Check out the other commit, run the same steps again and compare.

What to expect (to be confirmed by your measurement): in the "before" version the
screen and the drill widget are rebuilt about once per second. In the "after"
version only `CountdownTimer` is rebuilt once per second.

## Results (fill in after measuring on your phone)
| Widget | Rebuilds in 10 s, before | Rebuilds in 10 s, after |
|---|---|---|
| DrillScreen | fill in after measuring on your phone | fill in after measuring on your phone |
| DrillHeader | fill in after measuring on your phone | fill in after measuring on your phone |
| Drill widget (e.g. FlipDrill) | fill in after measuring on your phone | fill in after measuring on your phone |
| CountdownTimer | not present | fill in after measuring on your phone |
