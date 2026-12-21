import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A radar (spider) chart: one axis per label, values from 0.0 to 1.0.
/// [progress] (0 to 1) scales the filled shape, so it can grow when the
/// screen opens.
class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.labels,
    required this.values,
    this.progress = 1,
  });

  final List<String> labels;
  final List<double> values;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: CustomPaint(painter: _RadarPainter(labels, values, progress)),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.labels, this.values, this.progress);

  final List<String> labels;
  final List<double> values;
  final double progress;

  /// The point on axis [i] at distance [radius] from the center.
  Offset _point(Offset center, double radius, int i) {
    // Start at the top (-90 degrees) and go clockwise.
    final angle = -math.pi / 2 + 2 * math.pi * i / labels.length;
    return center + Offset(math.cos(angle), math.sin(angle)) * radius;
  }

  /// A value that is safe to draw: never NaN, always between 0 and 1.
  double _safe(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    if (n < 3) return; // a polygon needs at least 3 corners
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 40; // leave room for the labels

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black26;

    // 1. three grid polygons: 33%, 66% and 100%
    for (final fraction in [1 / 3, 2 / 3, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = _point(center, radius * fraction, i);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // 2. axis lines from the center to every corner
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, _point(center, radius, i), gridPaint);
    }

    // 3. the filled shape for the values
    final shape = Path();
    final corners = <Offset>[];
    for (var i = 0; i < n; i++) {
      final value = i < values.length ? _safe(values[i]) : 0.0;
      corners.add(_point(center, radius * value * _safe(progress), i));
    }
    for (var i = 0; i < n; i++) {
      i == 0
          ? shape.moveTo(corners[i].dx, corners[i].dy)
          : shape.lineTo(corners[i].dx, corners[i].dy);
    }
    shape.close();
    canvas.drawPath(
      shape,
      Paint()..color = AppColors.primary.withValues(alpha: 0.3),
    );
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.primary,
    );

    // 4. small dots on the corners
    for (final corner in corners) {
      canvas.drawCircle(corner, 4, Paint()..color = AppColors.primary);
    }

    // 5. the labels, a bit outside the outer polygon
    for (var i = 0; i < n; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final spot = _point(center, radius + 22, i);
      // center the text on the spot
      painter.paint(
        canvas,
        spot - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) {
    return old.progress != progress ||
        old.values != values ||
        old.labels != labels;
  }
}
