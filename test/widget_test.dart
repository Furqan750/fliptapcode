import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/main.dart';

void main() {
  testWidgets('App starts on the splash and reaches Home', (tester) async {
    await tester.pumpWidget(const FlipTapCodeApp());

    // Splash screen is shown first.
    expect(find.text('FlipTapCode'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    // Home shows the topic cards and the bottom bar.
    expect(find.text('Pick a topic'), findsOneWidget);
    expect(find.text('Loops and termination'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
