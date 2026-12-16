// Run with flutter test tool/brand_assets.dart. Uses the app’s own logo painter.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gentle_cues/ui.dart';

Future<void> render(
  String path,
  int w,
  int h,
  void Function(ui.Canvas) draw,
) async {
  final rec = ui.PictureRecorder();
  draw(ui.Canvas(rec));
  final pic = rec.endRecording();
  final im = await pic.toImage(w, h);
  final data = await im.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(data!.buffer.asUint8List());
  im.dispose();
  pic.dispose();
}

Future<void> logo(
  String file,
  int size, {
  bool rounded = false,
  bool adaptive = false,
}) async {
  await render(file, size, size, (canvas) {
    final s = size.toDouble();
    if (!adaptive) {
      final rect = ui.Rect.fromLTWH(0, 0, s, s);
      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(
          rect,
          ui.Radius.circular(rounded ? s * .23 : 0),
        ),
        ui.Paint()..color = const ui.Color(0xfffff3d9),
      );
    }
    final w = s * (adaptive ? 0.57 : 0.78);
    canvas.translate((s - w) / 2, (s - w) / 2);
    const Mark().paint(canvas, ui.Size.square(w));
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Build Android, web and Play assets', () async {
    const res = 'android/app/src/main/res';
    for (final item in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      await logo(
        '$res/mipmap-${item.key}/ic_launcher.png',
        item.value,
        rounded: true,
      );
      await logo(
        '$res/drawable-${item.key}/launcher_foreground.png',
        item.value * 9 ~/ 4,
        adaptive: true,
      );
    }
    await logo('web/favicon.png', 48, rounded: true);
    for (final size in [192, 512]) {
      await logo('web/icons/Icon-$size.png', size, rounded: true);
      await logo('web/icons/Icon-maskable-$size.png', size);
    }
    await logo('build/store/icon.png', 512);
    final bytes = await rootBundle.load('assets/scenes/cafe.png');
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    final art = (await codec.getNextFrame()).image;
    await render('build/store/feature.png', 1024, 500, (c) {
      final w = art.height * 1024 / 500;
      c.drawImageRect(
        art,
        ui.Rect.fromLTWH((art.width - w) / 2, 0, w, art.height.toDouble()),
        const ui.Rect.fromLTWH(0, 0, 1024, 500),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
    });
    codec.dispose();
    art.dispose();
  });
}
