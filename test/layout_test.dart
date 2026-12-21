import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';
import 'package:fliptapcode/services/attempt_store.dart';

/// Pumps the main screens on a small phone and on a wider screen, with big
/// text, and expects that nothing overflows (an overflow throws an exception).
void main() {
  setUp(() => attemptStore = InMemoryAttemptStore());

  for (final size in [const Size(360, 640), const Size(600, 900)]) {
    testWidgets('no overflow at ${size.width.toInt()} x ${size.height.toInt()} '
        'with text scale 1.3', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const FlipTapCodeApp());
      await tester.tap(find.byKey(const Key('splash')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull); // Home

      // Progress tab
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Topic path
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loops and termination'));
      await tester.pumpAndSettle();
      expect(find.text('Learn first'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Flip drill
      await tester.scrollUntilVisible(
        find.text('Will it loop again?'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Will it loop again?'));
      await tester.pumpAndSettle();
      expect(find.text('True'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
