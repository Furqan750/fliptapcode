import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import '../models/drill_type.dart';
import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../widgets/code_box.dart';
import '../widgets/replay_answer_box.dart';
import '../widgets/replay_state_view.dart';
import '../widgets/replay_summary.dart';
import '../widgets/step_timeline.dart';

/// Screen 6. Shows a finished attempt step by step and points to the first
/// mistake. [results] has one entry per ANSWERED step; later steps count as
/// "not reached".
class ReplayScreen extends StatefulWidget {
  const ReplayScreen({super.key, required this.drill, required this.results});

  final Drill drill;
  final List<bool> results;

  @override
  State<ReplayScreen> createState() => _ReplayScreenState();
}

class _ReplayScreenState extends State<ReplayScreen> {
  late int _step; // 0-based index of the step on screen

  int get _total => widget.drill.steps.length;

  /// Index of the first wrong answer, or null if there was none.
  int? get _firstMistake {
    final i = widget.results.indexOf(false);
    return i < 0 ? null : i;
  }

  @override
  void initState() {
    super.initState();
    _step = _firstMistake ?? 0; // start where it went wrong
  }

  void _goTo(int step) {
    HapticService.tick();
    setState(() => _step = step);
  }

  @override
  Widget build(BuildContext context) {
    final drill = widget.drill;
    final step = drill.steps[_step];
    final isBug = drill.type == DrillType.bug;

    return Scaffold(
      appBar: AppBar(title: Text('Replay: ${drill.title}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ReplaySummary(drill: drill, results: widget.results),
          const SizedBox(height: 16),
          StepTimeline(
            results: widget.results,
            total: _total,
            current: _step,
            onSelect: _goTo,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Step ${_step + 1} of $_total',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              _buildStatusChip(),
            ],
          ),
          const SizedBox(height: 8),
          Text(step.instruction, style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 12),
          if ((step.codeLines ?? drill.codeLines).isNotEmpty)
            CodeBox(
              lines: step.codeLines ?? drill.codeLines,
              highlightedLine: isBug ? step.correctIndex : null,
              highlightColor: AppColors.error,
              highlightLabel: isBug ? 'BUG' : null,
            ),
          const SizedBox(height: 12),
          // a new key per step, so the marker animation starts again
          ReplayStateView(
            key: ValueKey(_step),
            step: step,
            previousStep: _step > 0 ? drill.steps[_step - 1] : null,
            type: drill.type,
          ),
          const SizedBox(height: 12),
          ReplayAnswerBox(drill: drill, step: step),
          const SizedBox(height: 16),
          _buildButtons(),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    final String text;
    final Color color;
    if (_step >= widget.results.length) {
      text = 'Not reached';
      color = Colors.black45;
    } else if (widget.results[_step]) {
      text = 'Correct';
      color = AppColors.success;
    } else {
      text = 'Mistake';
      color = AppColors.error;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildButtons() {
    final mistake = _firstMistake;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _step > 0 ? () => _goTo(_step - 1) : null,
                child: const Text('Back step'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _step < _total - 1 ? () => _goTo(_step + 1) : null,
                child: const Text('Next step'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goTo(0),
                child: const Text('Restart'),
              ),
            ),
            if (mistake != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goTo(mistake),
                  child: const Text('Jump to mistake'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }
}
