import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';
import 'package:fliptapcode/screens/home_screen.dart';
import 'package:fliptapcode/screens/splash_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';

void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  testWidgets('the splash shows the name and the tagline', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.pump(const Duration(milliseconds: 2300)); // animation done

    expect(find.text('Flip Tap Code'), findsOneWidget);
    expect(find.text('Trace the logic. Feel the result.'), findsOneWidget);
    expect(find.text('Start'), findsNothing); // the old button is gone

    await tester.pump(const Duration(seconds: 1)); // let the timer finish
    await tester.pumpAndSettle();
  });

  testWidgets('the splash reaches Home by itself after the delay', (
    tester,
  ) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2700));
    expect(find.byType(HomeScreen), findsNothing); // not yet

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle(); // the 400 ms fade
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('tapping skips the splash, only once', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const Key('splash')));
    await tester.tap(find.byKey(const Key('splash')), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Pick a topic'), findsOneWidget);
    // Back from Home must not return to the splash
    expect(find.byType(SplashScreen), findsNothing);
  });
}
