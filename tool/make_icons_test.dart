// Throwaway script that draws the logo into PNG files for the app icon.
// Run it with:  flutter test tool/make_icons_test.dart
// It lives in tool/ (not test/), so the normal test run does not use it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/widgets/app_logo.dart';

const int _side = 1024;

/// Draws one icon and saves it as a PNG.
Future<void> _write(
  String path, {
  required double logoFraction,
  required bool monochrome,
  ui.Color? background,
  int side = _side,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (background != null) {
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
      ui.Paint()..color = background,
    );
  }
  final logoSize = side * logoFraction;
  canvas.translate((side - logoSize) / 2, (side - logoSize) / 2);
  AppLogoPainter(monochrome: monochrome)
      .paint(canvas, ui.Size(logoSize, logoSize));
  final image = await recorder.endRecording().toImage(side, side);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('make the icon files', () async {
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      const teal = ui.Color(0xFF0F766E);
      // full icon for old launchers: teal background, logo about 78%
      await _write(
        'assets/icon/icon.png',
        logoFraction: 0.78,
        monochrome: false,
        background: teal,
      );
      // adaptive icon foreground: transparent, logo about 60% (safe zone)
      await _write(
        'assets/icon/icon_foreground.png',
        logoFraction: 0.60,
        monochrome: false,
      );
      // themed icon: white silhouette, same size
      await _write(
        'assets/icon/icon_monochrome.png',
        logoFraction: 0.60,
        monochrome: true,
      );
      // previews for checking by eye (git-ignored folder)
      await _write(
        'tool/out/mono_preview.png',
        logoFraction: 0.60,
        monochrome: true,
        background: const ui.Color(0xFF334155),
      );
      await _write(
        'tool/out/icon_small.png',
        logoFraction: 0.78,
        monochrome: false,
        background: teal,
        side: 48,
      );
    });
    expect(File('assets/icon/icon.png').existsSync(), isTrue);
  });
}
