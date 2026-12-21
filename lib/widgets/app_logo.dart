import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The Flip Tap Code logo: a tilted white card with a "</>" code symbol and
/// an amber "tap" dot with ripples. Drawn with code, so it is always sharp
/// and the app icon files are made from the very same painter.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 120,
    this.monochrome = false,
    this.ripple,
  });

  /// Width and height in logical pixels.
  final double size;

  /// White silhouette on a transparent background (for the Android themed icon).
  final bool monochrome;

  /// null = two calm still rings. 0.0 to 1.0 = rings that grow and fade
  /// (used by the animated splash).
  final double? ripple;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: AppLogoPainter(monochrome: monochrome, ripple: ripple),
      ),
    );
  }
}

/// Paints the logo into a square. Every measure is a fraction of the side
/// length `s`, so the logo looks the same at any size.
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({this.monochrome = false, this.ripple});

  final bool monochrome;
  final double? ripple;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final white = Paint()..color = Colors.white;

    // A separate layer lets us punch holes (BlendMode.clear) in the
    // monochrome version without cutting the background below it.
    canvas.saveLayer((Offset.zero & size).inflate(s), Paint());

    // Move to the middle of the square and tilt everything by -8 degrees.
    canvas.translate(s / 2, s / 2);
    canvas.rotate(-8 * math.pi / 180);

    // 1. the white card
    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 0.56 * s, height: 0.68 * s),
      Radius.circular(0.09 * s),
    );
    if (!monochrome) {
      // soft shadow under the card
      canvas.drawShadow(Path()..addRRect(card), Colors.black, 0.03 * s, true);
    }
    canvas.drawRRect(card, white);

    // 2. the tap dot sits near the lower right corner of the card
    final dot = Offset(0.22 * s, 0.27 * s);
    if (monochrome) {
      // cut a gap around the dot, so it can be seen on the white card
      canvas.drawCircle(dot, 0.105 * s, Paint()..blendMode = BlendMode.clear);
    }

    // 3. the "</>" symbol (punched out in the monochrome version)
    final glyph = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.045 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (monochrome) {
      glyph.blendMode = BlendMode.clear;
    } else {
      glyph.color = AppColors.primary;
    }
    canvas.drawPath(_glyphPath(s), glyph);

    // 4. the dot and its two ripple rings
    _paintTap(canvas, s, dot);

    canvas.restore();
  }

  /// "<", "/" and ">" as one path, about 55% of the card width wide.
  Path _glyphPath(double s) {
    final half = 0.154 * s; // half of the glyph width (0.55 * 0.56 / 2)
    final h = 0.075 * s; // chevron height / 2
    final arm = 0.07 * s; // how far the chevron arms reach sideways
    final path = Path()
      // "<"
      ..moveTo(-half + arm, -h)
      ..lineTo(-half, 0)
      ..lineTo(-half + arm, h)
      // "/"
      ..moveTo(0.032 * s, -0.1 * s)
      ..lineTo(-0.032 * s, 0.1 * s)
      // ">"
      ..moveTo(half - arm, -h)
      ..lineTo(half, 0)
      ..lineTo(half - arm, h);
    return path;
  }

  void _paintTap(Canvas canvas, double s, Offset dot) {
    final color = monochrome ? Colors.white : AppColors.accent;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.014 * s;

    if (ripple == null) {
      // still rings: radius 0.12 s and 0.17 s
      ringPaint.color = color.withValues(alpha: 0.6);
      canvas.drawCircle(dot, 0.12 * s, ringPaint);
      ringPaint.color = color.withValues(alpha: 0.35);
      canvas.drawCircle(dot, 0.17 * s, ringPaint);
    } else {
      // growing rings: the second one follows a little later
      for (final delay in [0.0, 0.25]) {
        final t = ((ripple! - delay) / 0.75).clamp(0.0, 1.0);
        if (t <= 0 || t >= 1) continue;
        ringPaint.color = color.withValues(alpha: 0.7 * (1 - t));
        canvas.drawCircle(dot, (0.08 + 0.2 * t) * s, ringPaint);
      }
    }

    canvas.drawCircle(dot, 0.07 * s, Paint()..color = color);
  }

  @override
  bool shouldRepaint(AppLogoPainter old) {
    return old.monochrome != monochrome || old.ripple != ripple;
  }
}
