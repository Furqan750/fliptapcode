import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// A card that follows the finger when dragged sideways. Swipe right = True
/// (option 0), swipe left = False (option 1). After an answer it flips over
/// and shows green (right) or red (wrong).
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.statement,
    required this.result,
    required this.onSwipe,
  });

  final String statement;

  /// null = not answered yet, true = right, false = wrong.
  final bool? result;

  /// Called with the option index (0 = True, 1 = False) after a swipe.
  final void Function(int optionIndex) onSwipe;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> with TickerProviderStateMixin {
  // How far (in pixels) the card must travel to count as a swipe.
  static const double _swipeDistance = 100;

  late final AnimationController _flipController;
  late final AnimationController _slideBackController;
  double _dragX = 0;
  double _dragFrom = 0;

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
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The answer arrived: turn the card over.
    if (oldWidget.result == null && widget.result != null) {
      _flipController.forward();
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    _slideBackController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.result != null) return;
    _slideBackController.stop();
    setState(() => _dragX += details.delta.dx);
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.result != null) return;
    if (_dragX.abs() >= _swipeDistance) {
      widget.onSwipe(_dragX > 0 ? 0 : 1);
    }
    _dragFrom = _dragX;
    _slideBackController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final angle = _flipController.value * pi;
    final showBack = angle > pi / 2;

    return GestureDetector(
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
            child: showBack
                // the back is drawn mirrored by the flip, so turn it again
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: _buildBack(),
                  )
                : _buildFront(),
          ),
        ),
      ),
    );
  }

  Widget _buildFront() {
    final strength = (_dragX.abs() / _swipeDistance).clamp(0.0, 1.0);

    return Container(
      height: 230,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: Column(
        children: [
          // TRUE / FALSE label that fades in as the card is dragged
          Opacity(
            opacity: strength,
            child: Text(
              _dragX >= 0 ? 'TRUE' : 'FALSE',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _dragX >= 0 ? AppColors.primary : AppColors.accent,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                widget.statement,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const Text('Swipe right = True    Swipe left = False'),
        ],
      ),
    );
  }

  Widget _buildBack() {
    final correct = widget.result ?? false;
    return Container(
      height: 230,
      width: double.infinity,
      decoration: BoxDecoration(
        color: correct ? AppColors.success : AppColors.error,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            size: 80,
            color: Colors.white,
          ),
          Text(
            correct ? 'Right!' : 'Wrong',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
