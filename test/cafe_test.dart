import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gentle_cues/cafe_art.dart';
import 'package:gentle_cues/cafe_player.dart';
import 'package:gentle_cues/learn.dart';
import 'package:gentle_cues/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> mount(WidgetTester t, {double scale = 1}) async {
    final art = (await t.runAsync(CafeArt.load))!;
    t.view.physicalSize = const Size(320, 740);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(18),
            child: Center(
              child: CafePlayer(
                stills: const Text('Pictures'),
                load: () async => art,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Play'), findsOneWidget);
  }

  testWidgets(
    'Café waits for play, pauses, seeks, zooms and stops after one run',
    (t) async {
      await mount(t);
      await t.pump(const Duration(seconds: 6));
      expect(find.bySemanticsLabel(cafeDescription(0)), findsOneWidget);
      await t.tap(find.text('Play'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 1600));
      expect(find.bySemanticsLabel(cafeDescription(39)), findsOneWidget);
      await t.tap(find.text('Pause'));
      await t.pump(const Duration(seconds: 5));
      expect(find.bySemanticsLabel(cafeDescription(39)), findsOneWidget);
      await t.tap(find.byTooltip('Look closer'));
      await t.pump();
      expect(find.byTooltip('Show the whole café'), findsOneWidget);
      await t.tap(find.text('The cue'));
      await t.pump();
      expect(find.bySemanticsLabel(cafeDescription(107)), findsOneWidget);
      await t.tap(find.text('Replay'));
      await t.pump();
      await t.pump(const Duration(seconds: 6));
      expect(find.text('Replay'), findsOneWidget);
      await t.tap(find.text('Eyes shift'));
      await t.pump();
      expect(find.bySemanticsLabel(cafeDescription(40)), findsOneWidget);
      await t.tap(find.text('Just before'));
      await t.pump();
      expect(find.bySemanticsLabel(cafeDescription(0)), findsOneWidget);
      await t.tapAt(t.getCenter(find.byType(Slider)));
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel(cafeDescription(54)), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
    },
  );

  testWidgets('Half speed, background pause and 200% type on a small screen', (
    t,
  ) async {
    await mount(t, scale: 2);
    expect(t.takeException(), isNull);
    await t.tap(find.text('1×'));
    await t.pump();
    expect(find.text('½×'), findsOneWidget);
    await t.tap(find.text('Play'));
    await t.pump();
    await t.pump(cafeDuration);
    expect(find.bySemanticsLabel(cafeDescription(54)), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Play'), findsOneWidget);
    expect(t.takeException(), isNull);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets(
    'Reduce motion uses the two stills and text mode skips pictures',
    (t) async {
      final g = (await t.runAsync(Guide.load))!;
      await t.pumpWidget(
        GuideScope(
          guide: g,
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Lesson(g.find('glance')),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(CafePlayer), findsNothing);
      await t.tap(find.text('Just before'));
      await t.pump();
      expect(find.bySemanticsLabel(cafeDescription(0)), findsOneWidget);
      g.set(Preference.plain, true);
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      expect(
        find.textContaining('Both hands stay on their cup.'),
        findsOneWidget,
      );
      await t.pump();
    },
  );

  testWidgets('Leaving before a late decode is safe', (t) async {
    final result = Completer<CafeArt>();
    final art = (await t.runAsync(CafeArt.load))!;
    await t.pumpWidget(
      MaterialApp(
        home: CafePlayer(
          stills: const Text('Compare'),
          load: () => result.future,
        ),
      ),
    );
    expect(find.text('Compare'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    result.complete(art);
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
