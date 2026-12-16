import 'package:flutter/services.dart';

/// Vibration feedback from docs/PLAN.md. Every method does nothing when
/// [enabled] is false (the Settings switch will set it in a later stage).
class HapticService {
  HapticService._();

  /// Turned off by the Settings screen.
  static bool enabled = true;

  /// Right answer: one light tap.
  static Future<void> right() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Wrong answer: two strong taps about 120 ms apart.
  static Future<void> wrong() async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 120));
    // Check again: the switch may have been turned off during the wait.
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Last 10 seconds: a small click each second.
  static Future<void> countdown() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
  }
}
