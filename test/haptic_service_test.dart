import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/services/haptic_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String?>[];

  setUp(() {
    calls.clear();
    HapticService.enabled = true;
    // Record every vibration request instead of really vibrating.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add(call.arguments as String?);
          }
          return null;
        });
  });

  test('right answer = one light impact', () async {
    await HapticService.right();
    expect(calls, ['HapticFeedbackType.lightImpact']);
  });

  test('wrong answer = two heavy impacts', () async {
    await HapticService.wrong();
    expect(calls, [
      'HapticFeedbackType.heavyImpact',
      'HapticFeedbackType.heavyImpact',
    ]);
  });

  test('countdown = selection click', () async {
    await HapticService.countdown();
    expect(calls, ['HapticFeedbackType.selectionClick']);
  });

  test('nothing happens when vibration is switched off', () async {
    HapticService.enabled = false;
    await HapticService.right();
    await HapticService.wrong();
    await HapticService.countdown();
    expect(calls, isEmpty);
  });
}
