// flutter test --no-pub tool/render_cafe.dart --dart-define=EXPORT=true
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gentle_cues/cafe_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Render café drawings with the production painter', () async {
    final art = await CafeArt.load();
    Directory('build/cafe').createSync(recursive: true);
    Future<void> render(
      String name,
      int width,
      int height,
      void Function(ui.Canvas) paint,
    ) async {
      final rec = ui.PictureRecorder();
      paint(ui.Canvas(rec));
      final picture = rec.endRecording();
      final im = await picture.toImage(width, height);
      final data = (await im.toByteData(format: ui.ImageByteFormat.png))!;
      await File('build/cafe/$name.png')
          .writeAsBytes(data.buffer.asUint8List());
      im.dispose();
      picture.dispose();
    }

    const wide = ui.Size(1920, 818);
    for (final f in [0, 13, 26, 38, 43, 48, 58, 79, 107]) {
      await render('still$f', 1920, 818, (c) => art.paint(c, wide, f));
    }
    await render('turn', 1440, 1640, (c) {
      const frames = [
        0,
        12,
        13,
        36,
        37,
        39,
        41,
        43,
        44,
        46,
        47,
        48,
        49,
        51,
        53,
        56,
      ];
      for (var i = 0; i < frames.length; i++) {
        c.save();
        c.translate((i % 4) * 360.0, (i ~/ 4) * 410.0);
        c.clipRect(const ui.Rect.fromLTWH(0, 0, 360, 410));
        c.translate(-1120, -37);
        art.paint(c, wide, frames[i]);
        c.restore();
      }
    });
    await render('gesture', 1380, 1140, (c) {
      const frames = [0, 7, 16, 28, 66, 103];
      for (var i = 0; i < frames.length; i++) {
        c.save();
        c.translate((i % 3) * 460.0, (i ~/ 3) * 570.0);
        c.clipRect(const ui.Rect.fromLTWH(0, 0, 460, 570));
        c.translate(-445, -205);
        art.paint(c, wide, frames[i]);
        c.restore();
      }
    });
    if (const bool.fromEnvironment('EXPORT')) {
      for (var i = 0; i < cafeFrames; i++) {
        final name = i.toString().padLeft(3, '0');
        await render('frame$name', 1920, 818, (c) => art.paint(c, wide, i));
      }
    }
    art.dispose();
  }, timeout: const Timeout(Duration(minutes: 4)));
}
