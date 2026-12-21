import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../services/drill_session.dart';
import '../../theme/app_colors.dart';

/// Flip drill: a statement card. Swipe right = True (option 0), swipe left =
/// False (option 1), or use the buttons. The card then flips over to show a
/// green tick or a red cross. Tells the screen the result through [onAnswered].
class FlipDrill extends StatefulWidget {
  const FlipDrill({super.key, required this.step, required this.onAnswered});

  final DrillStep step;
  final void Function(bool correct) onAnswered;

  @override
  State<FlipDrill> createState() => _FlipDrillState();
}

class _FlipDrillState extends State<FlipDrill> with TickerProviderStateMixin {
  // How far (in pixels) the card must travel to count as a swipe.
  static const double _swipeDistance = 100;

  late final AnimationController _flipController;
  late final AnimationController _slideBackController;
  double _dragX = 0;
  double _dragFrom = 0;
  bool? _result; // null = not answered yet

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(() => setState(() {}));

    _slideBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _slideBackController.addListener(() {
      final t = Curves.easeOut.transform(_slideBackController.value);
      setState(() => _dragX = _dragFrom * (1 - t));
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    _slideBackController.dispose();
    super.dispose();
  }

  void _answer(int optionIndex) {
    if (_result != null) return; // ignore extra input
    final correct = checkFlip(widget.step, optionIndex);
    setState(() => _result = correct);
    _flipController.forward();
    widget.onAnswered(correct);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_result != null) return;
    _slideBackController.stop();
    setState(() => _dragX += details.delta.dx);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_result != null) return;
    if (_dragX.abs() >= _swipeDistance) _answer(_dragX > 0 ? 0 : 1);
    _dragFrom = _dragX;
    _slideBackController.forward(from: 0); // spring back to the middle
  }

  @override
  Widget build(BuildContext context) {
    final angle = _flipController.value * pi;

    return Column(
      children: [
        GestureDetector(
          key: const Key('flip-card'),
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: Transform.translate(
            offset: Offset(_dragX, 0),
            child: Transform.rotate(
              angle: _dragX / 1200, // small tilt while dragging
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: angle > pi / 2
                    // the back is mirrored by the flip, so turn it again
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(pi),
                        child: _buildBack(),
                      )
                    : _buildFront(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < widget.step.options.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: i == 0
                        ? AppColors.primary
                        : AppColors.accent,
                    foregroundColor: i == 0 ? Colors.white : Colors.black,
                  ),
                  onPressed: _result != null ? null : () => _answer(i),
                  child: Text(widget.step.options[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFront() {
    final strength = (_dragX.abs() / _swipeDistance).clamp(0.0, 1.0);
    final goingRight = _dragX >= 0;
    final hintColor = goingRight ? AppColors.primary : AppColors.accent;

    return Container(
      height: 190,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        // the border gets stronger as the card nears the swipe distance
        border: Border.all(
          color: hintColor.withValues(alpha: strength),
          width: 4,
        ),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              widget.step.instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          // TRUE / FALSE hint at the edge the card is moving towards
          Align(
            alignment: goingRight ? Alignment.topRight : Alignment.topLeft,
            child: Opacity(
              opacity: strength,
              child: Text(
                goingRight ? 'TRUE' : 'FALSE',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: hintColor,
                ),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Text('Swipe right = True    Swipe left = False'),
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    final correct = _result ?? false;
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: correct ? AppColors.success : AppColors.error,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(
        correct ? Icons.check_circle : Icons.cancel,
        size: 90,
        color: Colors.white,
      ),
    );
  }
}
