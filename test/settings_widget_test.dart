import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fliptapcode/models/attempt_record.dart';
import 'package:fliptapcode/screens/settings_screen.dart';
import 'package:fliptapcode/services/attempt_store.dart';
import 'package:fliptapcode/services/haptic_service.dart';
import 'package:fliptapcode/services/settings_store.dart';

Future<void> openSettings(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
}

void main() {
  late InMemorySettingsStore settings;

  setUp(() {
    attemptStore = InMemoryAttemptStore();
    settings = InMemorySettingsStore();
    settingsStore = settings;
    HapticService.enabled = true;
  });
  tearDown(() => HapticService.enabled = true);

  testWidgets('shows the sections and the about text', (tester) async {
    await openSettings(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.text('Reset progress'), findsOneWidget);
    expect(find.text('Flip Tap Code'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Made by Furqan Ali'), findsOneWidget);
  });

  testWidgets('the switch changes HapticService and is saved', (tester) async {
    await openSettings(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(HapticService.enabled, isFalse);
    expect(await settings.getSetting('vibration'), '0');

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(HapticService.enabled, isTrue);
    expect(await settings.getSetting('vibration'), '1');
  });

  testWidgets('feel buttons say Vibration is off when it is off', (
    tester,
  ) async {
    HapticService.enabled = false;
    await openSettings(tester);

    await tester.tap(find.text('Feel right'));
    await tester.pump();
    expect(find.text('Vibration is off'), findsOneWidget);
  });

  testWidgets('feel buttons work when vibration is on', (tester) async {
    await openSettings(tester);

    await tester.tap(find.text('Feel right'));
    await tester.tap(find.text('Feel tick'));
    await tester.pump();
    expect(find.text('Vibration is off'), findsNothing);
  });

  testWidgets('Reset: Cancel changes nothing, Reset clears attempts', (
    tester,
  ) async {
    await attemptStore.saveAttempt(
      AttemptRecord(
        drillId: 'loops_flip',
        topicId: 'loops',
        passed: true,
        correct: 4,
        wrong: 0,
        seconds: 10,
        xp: 15,
        createdAt: DateTime.now(),
      ),
    );
    await settings.setSetting('vibration', '0');
    await openSettings(tester);

    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();
    expect(find.text('Reset all progress?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await attemptStore.loadAttempts()).length, 1);

    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(await attemptStore.loadAttempts(), isEmpty);
    expect(find.text('Progress reset'), findsOneWidget);
    // settings are never deleted by a reset
    expect(await settings.getSetting('vibration'), '0');
  });
}
