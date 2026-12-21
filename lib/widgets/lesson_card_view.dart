import 'package:material_ui/material_ui.dart';

import '../models/lesson_card.dart';
import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'code_panel.dart';

/// One lesson card: title, text, code with a moving highlight, the variables
/// and buttons to step through the trace.
class LessonCardView extends StatefulWidget {
  const LessonCardView({super.key, required this.card});

  final LessonCard card;

  @override
  State<LessonCardView> createState() => _LessonCardViewState();
}

class _LessonCardViewState extends State<LessonCardView> {
  // Index into card.trace. -1 = the code has not started yet.
  int _step = -1;

  bool get _hasTrace => widget.card.trace.isNotEmpty;
  bool get _canGoBack => _step >= 0;
  bool get _canGoNext => _step < widget.card.trace.length - 1;

  void _goTo(int step) {
    HapticService.tick();
    setState(() => _step = step);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final current = _step >= 0 ? card.trace[_step] : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(card.text, style: const TextStyle(fontSize: 17, height: 1.4)),
          const SizedBox(height: 16),
          _buildCode(current?.line),
          if (_hasTrace) ...[
            // reuses the variable chips of the code panel (no code lines)
            CodePanel(lines: const [], variables: current?.variables ?? {}),
            const SizedBox(height: 12),
            _buildNote(current?.note),
            const SizedBox(height: 12),
            _buildButtons(),
          ],
        ],
      ),
    );
  }

  Widget _buildCode(int? highlightedLine) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < widget.card.codeLines.length; i++)
            // the highlight slides from line to line
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              color: i == highlightedLine
                  ? AppColors.accent.withValues(alpha: 0.4)
                  : Colors.transparent,
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontFamily: codeFontFamily,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.card.codeLines[i],
                      style: const TextStyle(
                        fontFamily: codeFontFamily,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNote(String? note) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Text(
        note ?? 'Press Next step to run the code',
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _canGoBack ? () => _goTo(_step - 1) : null,
            child: const Text('Back step', style: TextStyle(fontSize: 15)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            onPressed: _canGoNext ? () => _goTo(_step + 1) : null,
            child: const Text('Next step', style: TextStyle(fontSize: 15)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: _canGoBack ? () => _goTo(-1) : null,
            child: const Text('Restart', style: TextStyle(fontSize: 15)),
          ),
        ),
      ],
    );
  }
}
