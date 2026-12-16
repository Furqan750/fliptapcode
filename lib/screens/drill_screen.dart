import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../services/drill_session.dart';
import '../services/haptic_service.dart';
import '../widgets/code_panel.dart';
import '../widgets/drill_header.dart';
import '../widgets/drills/flip_drill_view.dart';
import '../widgets/feedback_panel.dart';
import 'result_screen.dart';

/// Screen 4. Runs a flip drill. The rules live in [DrillSession];
/// this screen only shows them and passes taps on.
class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key, required this.drill});

  final Drill drill;

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  late final DrillSession _session;
  Timer? _timer;
  bool _leaving = false; // stops a double tap from opening Result twice

  @override
  void initState() {
    super.initState();
    _session = DrillSession(widget.drill);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    // tick() returns false while the feedback panel is showing (timer paused)
    if (!_session.tick()) return;
    setState(() {});
    if (_session.isOver) {
      _goToResult(); // time ran out
    } else if (_session.secondsLeft <= 10) {
      HapticService.countdown();
    }
  }

  void _onAnswer(int optionIndex) {
    if (!_session.canAnswer) return; // ignore extra taps
    final correct = _session.answer(optionIndex);
    setState(() {});
    correct ? HapticService.right() : HapticService.wrong();
  }

  void _onContinue() {
    if (_session.isOver) {
      _goToResult();
    } else {
      setState(() => _session.next());
    }
  }

  void _goToResult() {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    // replace, so Back from Result does not return to the drill
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(drill: widget.drill, session: _session),
      ),
    );
  }

  Future<void> _askQuit() async {
    _timer?.cancel(); // pause the clock while the dialog is open
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quit drill?'),
        content: const Text('Your progress in this drill will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (quit == true) {
      Navigator.pop(context);
    } else if (!_session.isOver) {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _session.currentStep;

    return PopScope(
      canPop: false, // the system Back button also asks "Quit drill?"
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _askQuit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: DrillHeader(
                  progress: _session.progress,
                  hearts: _session.hearts,
                  maxHearts: _session.maxHearts,
                  secondsLeft: _session.secondsLeft,
                  onClose: _askQuit,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CodePanel(
                        lines: widget.drill.codeLines,
                        variables: step.variables,
                      ),
                      const SizedBox(height: 20),
                      // the key makes a fresh card for every step
                      FlipDrillView(
                        key: ValueKey(_session.stepIndex),
                        step: step,
                        result: _session.lastWasCorrect,
                        onAnswer: _onAnswer,
                      ),
                    ],
                  ),
                ),
              ),
              if (!_session.answered)
                FlipAnswerButtons(options: step.options, onAnswer: _onAnswer)
              else
                FeedbackPanel(
                  correct: _session.lastWasCorrect ?? false,
                  explanation: step.explanation,
                  skill: step.skill,
                  buttonLabel: _session.isOver ? 'See result' : 'Continue',
                  onContinue: _onContinue,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
