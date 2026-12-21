import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/app_logo.dart';
import 'home_screen.dart';

/// Screen 1. An animated splash that continues from the native one (same
/// teal background). One controller drives everything, each part of the
/// animation uses its own Interval of the 2.2 seconds.
/// After about 2.8 seconds it fades to Home. A tap skips it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  bool _left = false; // makes sure we go to Home only once

  /// A curve that only runs between [begin] and [end] of the whole animation.
  Animation<double> _part(double begin, double end, [Curve? curve]) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: curve ?? Curves.linear),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();
    // animation (2.2 s) plus a short hold
    _timer = Timer(const Duration(milliseconds: 2800), _goHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    if (_left || !mounted) return;
    _left = true;
    _timer?.cancel();
    // replace, so Back from Home does not return to the splash
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = _part(0.0, 0.3, Curves.easeOutBack);
    final fade = _part(0.0, 0.3);
    final flip = _part(0.2, 0.5, Curves.easeOut);
    final ripple = _part(0.45, 0.75);
    final title = _part(0.5, 0.8, Curves.easeOut);
    final tagline = _part(0.75, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // light icons on the teal
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: GestureDetector(
          key: const Key('splash'),
          behavior: HitTestBehavior.opaque,
          onTap: _goHome,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: fade.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.6 + 0.4 * scale.value,
                        // like a card flipping: rotateY from -0.9 rad to 0
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001) // a little perspective
                            ..rotateY(-0.9 * (1 - flip.value)),
                          child: AppLogo(size: 180, ripple: ripple.value),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Opacity(
                      opacity: title.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, 24 * (1 - title.value)),
                        child: const Text(
                          'Flip Tap Code',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: tagline.value.clamp(0.0, 1.0),
                      child: const Text(
                        'Trace the logic. Feel the result.',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
