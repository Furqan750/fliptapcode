import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/drill_step.dart';
import '../models/drill_type.dart';
import '../models/topic.dart';
import '../services/attempt_builder.dart';
import '../services/attempt_store.dart';
import '../services/drill_session.dart';
import '../services/haptic_service.dart';
import '../widgets/code_panel.dart';
import '../widgets/drill_header.dart';
import '../widgets/drills/drill_widget.dart';
import '../widgets/drill_feedback.dart';
import '../widgets/quit_dialog.dart';
import 'coming_soon_screen.dart';
import 'result_screen.dart';

/// Screen 4: the shell for all four drill types. It owns the hearts, the
/// timer and the feedback panel; the drill widget only reports right or wrong.
class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key, required this.drill, required this.topic});

  final Drill drill;
  final Topic topic; // needed for "Next drill" on the result screen

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  late final DrillSession _session = DrillSession(widget.drill);
  late int _secondsLeft = widget.drill.timeLimitSeconds;
  Timer? _timer;
  bool _leaving = false; // stops a double tap from opening Result twice

  // Kept so the panel can slide away without its text changing.
  DrillStep? _feedbackStep;
  bool _feedbackCorrect = false;

  @override
  void initState() {
    super.initState();
    if (!widget.drill.comingSoon) _startTimer();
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
    if (_session.answered) return; // timer is paused while feedback shows
    setState(() => _secondsLeft--);
    if (_secondsLeft <= 0) {
      _session.markTimedOut();
      _goToResult();
    } else if (_secondsLeft <= 10) {
      HapticService.tick();
    }
  }

  void _onAnswered(bool correct) {
    if (_session.answered) return; // ignore any further input
    correct ? HapticService.right() : HapticService.wrong();
    setState(() {
      _feedbackStep = _session.currentStep;
      _feedbackCorrect = correct;
      _session.submitAnswer(correct);
    });
  }

  void _onContinue() {
    _session.moveToNext();
    if (_session.isOver) {
      _goToResult();
    } else {
      setState(() {});
    }
  }

  // Saves the attempt, then opens the Result screen. Only called when the
  // drill really ended (passed, no hearts or no time), never when quitting.
  Future<void> _goToResult() async {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    final seconds = widget.drill.timeLimitSeconds - _secondsLeft;

    try {
      await attemptStore.saveAttempt(
        buildAttempt(_session, seconds, DateTime.now()),
      );
    } catch (_) {
      // A storage problem must never crash the app or block the Result screen.
    }
    if (!mounted) return;

    // replace, so Back from Result does not return to the drill
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          drill: widget.drill,
          topic: widget.topic,
          session: _session,
          secondsUsed: seconds,
        ),
      ),
    );
  }

  Future<void> _askQuit() async {
    _timer?.cancel(); // pause the clock while the dialog is open
    final quit = await showQuitDialog(context);
    if (!mounted) return;
    if (quit == true) {
      Navigator.pop(context);
    } else if (!_leaving) {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.drill.comingSoon) return ComingSoonScreen(drill: widget.drill);

    final step = _session.currentStep;
    final answered = _session.answered;

    return PopScope(
      canPop: false, // the system Back button also asks "Quit drill?"
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _askQuit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: DrillHeader(
                      progress: _session.progress,
                      hearts: _session.hearts,
                      maxHearts: _session.maxHearts,
                      secondsLeft: _secondsLeft,
                      onClose: _askQuit,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      // extra space at the bottom so the panel hides nothing
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        answered ? 320 : 24,
                      ),
                      child: Column(
                        children: [
                          _buildCodeAndVariables(step),
                          const SizedBox(height: 20),
                          DrillWidget(
                            // a new key per step gives every step a fresh drill widget
                            key: ValueKey(_session.stepIndex),
                            type: widget.drill.type,
                            step: step,
                            codeLines: step.codeLines ?? widget.drill.codeLines,
                            onAnswered: _onAnswered,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSlide(
                  offset: answered ? Offset.zero : const Offset(0, 1),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: _buildFeedback(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeAndVariables(DrillStep step) {
    // The bug drill draws its own tappable code, so no code box here.
    final lines = widget.drill.type == DrillType.bug
        ? const <String>[]
        : (step.codeLines ?? widget.drill.codeLines);
    return CodePanel(lines: lines, variables: step.variables);
  }

  Widget _buildFeedback() {
    final step = _feedbackStep;
    if (step == null) return const SizedBox.shrink();
    return DrillFeedback(
      step: step,
      correct: _feedbackCorrect,
      showCorrectOrder: widget.drill.type == DrillType.order,
      onContinue: _onContinue,
    );
  }
}
