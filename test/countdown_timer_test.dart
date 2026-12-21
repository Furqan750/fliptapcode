import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/theme/app_colors.dart';
import 'package:fliptapcode/widgets/countdown_timer.dart';

void main() {
  final taps = <String>[];

  setUp(() {
    taps.clear();
    // watch the vibration calls (HapticService.tick sends selectionClick)
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            taps.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget app({
    int total = 30,
    bool paused = false,
    void Function(int)? onSecond,
    VoidCallback? onTimeUp,
    VoidCallback? onParentBuild,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            onParentBuild?.call();
            return CountdownTimer(
              totalSeconds: total,
              paused: paused,
              onSecondChanged: onSecond ?? (_) {},
              onTimeUp: onTimeUp ?? () {},
            );
          },
        ),
      ),
    );
  }

  testWidgets('counts down every second', (tester) async {
    final seconds = <int>[];
    await tester.pumpWidget(app(onSecond: seconds.add));
    expect(find.text('30s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('27s'), findsOneWidget);
    expect(seconds, [29, 28, 27]);
  });

  testWidgets('does not count while paused', (tester) async {
    await tester.pumpWidget(app(paused: true));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('30s'), findsOneWidget);
  });

  testWidgets('only the timer rebuilds, not its parent', (tester) async {
    var parentBuilds = 0;
    await tester.pumpWidget(app(onParentBuild: () => parentBuilds++));
    final before = parentBuilds;

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('25s'), findsOneWidget);
    expect(parentBuilds, before); // the parent was not rebuilt
  });

  testWidgets('calls onTimeUp once at zero', (tester) async {
    var timeUps = 0;
    await tester.pumpWidget(app(total: 3, onTimeUp: () => timeUps++));

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('0s'), findsOneWidget);
    expect(timeUps, 1);

    await tester.pump(const Duration(seconds: 3)); // the timer has stopped
    expect(timeUps, 1);
  });

  testWidgets('the last 10 seconds are red and click', (tester) async {
    await tester.pumpWidget(app(total: 12));
    Color colorOfText() =>
        tester.widget<Text>(find.textContaining('s').first).style!.color!;
    expect(colorOfText(), AppColors.primary);

    await tester.pump(const Duration(seconds: 2)); // 10 s left
    expect(colorOfText(), AppColors.error);
    // clicks for 10, 9 (12 -> 11 is not in the last 10 seconds)
    expect(taps.length, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(taps.length, 2);
    await tester.pumpAndSettle(const Duration(milliseconds: 250));
  });
}
