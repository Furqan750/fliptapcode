import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/main.dart';
import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/services/attempt_store.dart';

/// A hand-written fake store (a "mocked service"): saving always fails.
/// The screens only know the abstract AttemptStore, so we can swap it in.
/// This shows the Dependency Inversion idea in a test.
class FailingAttemptStore implements AttemptStore {
  int saveCalls = 0;

  @override
  Future<void> saveAttempt(AttemptRecord attempt) async {
    saveCalls++;
    throw Exception('disk is full');
  }

  @override
  Future<List<AttemptRecord>> loadAttempts() async => [];

  @override
  Future<void> clearAll() async {}
}

void main() {
  testWidgets('a finished drill still reaches Result when saving fails', (
    tester,
  ) async {
    final failing = FailingAttemptStore();
    attemptStore = failing;
    tester.view.physicalSize = const Size(800, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FlipTapCodeApp());
    await tester.tap(find.byKey(const Key('splash')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loops and termination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Will it loop again?'));
    await tester.pumpAndSettle();

    for (final answer in ['True', 'True', 'False', 'False']) {
      await tester.tap(find.widgetWithText(FilledButton, answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();

    expect(failing.saveCalls, 1); // it tried to save
    expect(find.text('Drill passed!'), findsOneWidget); // and did not crash
    expect(tester.takeException(), isNull);
  });
}
