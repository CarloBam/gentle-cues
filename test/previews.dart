// Render the real widget tree with production fonts at a phone viewport.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gentle_cues/main.dart';
import 'package:gentle_cues/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in manifest) {
      final loader = FontLoader(family['family']);
      for (final variant in family['fonts']) {
        loader.addFont(rootBundle.load(variant['asset']));
      }
      await loader.load();
    }
  });
  testWidgets('Phone previews', (t) async {
    final width = double.parse(
      const String.fromEnvironment('WIDTH', defaultValue: '432'),
    );
    final height = double.parse(
      const String.fromEnvironment('HEIGHT', defaultValue: '768'),
    );
    final ratio = double.parse(
      const String.fromEnvironment('RATIO', defaultValue: '2.5'),
    );
    t.view.physicalSize = Size(width, height);
    t.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({});
    final g = (await t.runAsync(Guide.load))!;
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: GentleCues(guide: g),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final c = t.element(find.byType(Shell));
      for (final m in g.featured) {
        await precacheImage(
          ResizeImage.resizeIfNeeded(
            1250,
            null,
            AssetImage('assets/scenes/${m.art}.png'),
          ),
          c,
        );
      }
    });
    await t.pumpAndSettle();
    Future<void> photo(String name) async {
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final im = await boundary.toImage(pixelRatio: ratio);
        final data = await im.toByteData(format: ui.ImageByteFormat.png);
        final f = File('build/screens/$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(data!.buffer.asUint8List());
        im.dispose();
      });
    }

    Future<void> tap(Finder finder) async {
      await t.ensureVisible(finder.first);
      await t.pumpAndSettle();
      await t.tap(finder.first);
      await t.pumpAndSettle();
    }

    Future<void> back() async {
      await t.pageBack();
      await t.pumpAndSettle();
    }

    await photo('01-home');
    await tap(find.byTooltip('Save A glance away'));
    await tap(find.text('Explore moment'));
    // Image codecs complete on the engine's IO thread between test pumps.
    for (var i = 0; i < 100 && find.text('Play').evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 35)),
      );
      await t.pump();
    }
    expect(find.text('Play'), findsOneWidget);
    await photo('02-lesson');
    await t.tap(find.text('Eyes shift'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Look closer'));
    await photo('02b-close');
    await tap(find.text('The cue'));
    await tap(find.byTooltip('Show the whole café'));
    await tap(find.text('A bus arrives'));
    await t.ensureVisible(find.text('Try a response'));
    await photo('03-context');
    await back();
    await tap(find.text('Practice').last);
    await photo('04-practice');
    await tap(find.text(g.find('overlap').replies.first.text));
    await photo('05-response');
    await tap(find.text('Home').last);
    await tap(find.text('Across cultures'));
    await photo('06-cultures');
    await tap(find.text('Showing the way'));
    await photo('07-pointing');
    await back();
    g.toggle('point');
    g.toggle('overlap');
    await t.pumpAndSettle();
    await tap(find.text('Saved').last);
    await photo('08-saved');
    await tap(find.text('Home').last);
    await tap(find.byTooltip('Settings'));
    await photo('09-settings');
  });
}
