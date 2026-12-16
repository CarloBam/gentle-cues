import 'package:gentle_cues/learn.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gentle_cues/main.dart';
import 'package:gentle_cues/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Every lesson is complete and links to real source records', () async {
    final g = await Guide.load();
    expect(g.moments.length, 34);
    expect(g.moments.map((m) => m.id).toSet(), hasLength(g.moments.length));
    expect(Topic.values.every((t) => g.moments.any((m) => m.topic == t)), true);
    expect(g.featured, hasLength(8));
    for (final m in g.moments) {
      expect(m.cases, hasLength(2));
      expect(m.replies, hasLength(2));
      expect(m.cases.first.label, isNot(m.cases.last.label));
      expect(m.refs, isNotEmpty);
      for (final key in m.refs) {
        expect(Uri.parse(g.sources[key]!.url).scheme, 'https');
      }
      for (final d in [
        m.scene,
        m.read,
        m.mix,
        ...m.replies.map((r) => r.note),
        ...m.cases.map((v) => v.phrase),
      ]) {
        expect(d.trim(), isNotEmpty);
      }
    }
    expect(g.find('glance').matches('eye contact'), isTrue);
    expect(g.find('glance').matches('cafe'), isTrue);
    expect(g.find('justnow').matches('South Africa'), isTrue);
  });

  test('Local bookmarks and settings persist, then reset', () async {
    final g = await Guide.load();
    g.toggle('arms');
    g.toggle('glance');
    g.toggle('arms');
    g.set(Preference.larger, true);
    await g.settled;
    final again = await Guide.load();
    expect(again.saved, {'glance'});
    expect(again.has(Preference.larger), isTrue);
    again.clear();
    await again.settled;
    final clean = await Guide.load();
    expect(clean.saved, isEmpty);
    expect(clean.has(Preference.larger), isFalse);
  });

  Future<Guide> start(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool hide = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final g = (await tester.runAsync(Guide.load))!;
    if (hide) g.set(Preference.plain, true);
    await tester.pumpWidget(GentleCues(guide: g));
    await tester.pumpAndSettle();
    return g;
  }

  Future<void> touch(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder.first);
    await t.pumpAndSettle();
    await t.tap(finder.first);
    await t.pumpAndSettle();
  }

  testWidgets('Compare new details and both responses, skip and return', (
    t,
  ) async {
    final g = await start(t);
    await touch(t, find.text('Explore moment'));
    final m = g.find('glance');
    await touch(t, find.text('Just before'));
    expect(
      find.bySemanticsLabel('Your friend faces you as you speak.'),
      findsOneWidget,
    );
    await touch(t, find.text('The cue'));
    expect(find.text(m.cases.first.detail), findsOneWidget);
    await touch(t, find.text(m.cases.last.label));
    expect(find.text(m.cases.last.phrase), findsOneWidget);
    await touch(t, find.text('Try a response'));
    for (final r in m.replies) {
      await touch(t, find.text(r.text));
      expect(find.text(r.note), findsOneWidget);
    }
    await touch(t, find.text('Next moment'));
    expect(find.text(m.scene), findsNothing);
    await touch(t, find.text('Skip this moment'));
    await t.pageBack();
    await t.pumpAndSettle();
    await touch(t, find.text('Sources for this moment'));
    expect(find.text(g.sources['eyes']!.title), findsOneWidget);
  });

  testWidgets('Find and save by topic, remove and recover from no matches', (
    t,
  ) async {
    final g = await start(t);
    await touch(t, find.text('Across cultures'));
    expect(find.text('When is “just now”?'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'South Africa');
    await t.pumpAndSettle();
    await touch(t, find.byTooltip('Save When is “just now”?'));
    expect(g.saved.contains('justnow'), true);
    await touch(t, find.text('Saved').last);
    expect(find.text(g.find('justnow').starter), findsOneWidget);
    await touch(t, find.byTooltip('Remove When is “just now”? from Saved'));
    expect(g.saved, isEmpty);
    await touch(t, find.text('Browse the library'));
    await t.enterText(find.byType(TextField), 'zxxyzz');
    await t.pumpAndSettle();
    await touch(t, find.text('Clear search and filters'));
    expect(find.text('34 moments'), findsOneWidget);
    await touch(t, find.text('All topics'));
    await touch(t, find.text('Words & tone').last);
    expect(find.text('6 moments'), findsOneWidget);
  });
  testWidgets('Change settings and keep full lesson text without artwork', (
    t,
  ) async {
    final g = await start(t);
    await touch(t, find.byTooltip('Settings'));
    for (final s in [
      'Larger text',
      'More contrast',
      'Reduce motion',
      'Hide illustrations',
    ]) {
      await touch(t, find.text(s));
    }
    expect(Preference.values.every(g.has), true);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(find.text(g.find('glance').scene), findsOneWidget);
    await touch(t, find.byTooltip('Show another moment'));
    expect(find.text(g.find('volume').scene), findsOneWidget);
    await touch(t, find.byTooltip('Settings'));
    await touch(t, find.text('Clear bookmarks and reset'));
    await touch(t, find.text('Keep them'));
    expect(g.has(Preference.plain), true);
    await touch(t, find.text('Clear bookmarks and reset'));
    await touch(t, find.text('Clear and reset'));
    expect(Preference.values.any(g.has), false);
  });
  for (final size in [
    const Size(320, 640),
    const Size(800, 440),
    const Size(1024, 1366),
  ]) {
    testWidgets('Reading and navigation at 200% at $size', (t) async {
      final g = await start(t, size: size, scale: 2, hide: true);
      expect(t.takeException(), isNull);
      await touch(t, find.text('Explore'));
      await touch(t, find.text(g.moments.first.cases.last.label));
      await touch(t, find.text('Try a response'));
      await touch(t, find.text(g.moments.first.replies.first.text));
      expect(t.takeException(), isNull);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      await touch(t, find.byTooltip('Settings'));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Navigation and action labels and Android target size', (
    t,
  ) async {
    await start(t);
    for (final label in ['Home', 'Library', 'Practice', 'Saved']) {
      await touch(t, find.text(label).last);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
    }
  });

  testWidgets('Each lesson renders both contexts at large text size', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 670);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final guide = (await t.runAsync(Guide.load))!;
    for (final m in guide.moments) {
      await t.pumpWidget(
        GuideScope(
          guide: guide,
          child: MaterialApp(key: ValueKey(m.id), home: Lesson(m)),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(m.cases.first.phrase), findsOneWidget);
      await touch(t, find.text(m.cases.last.label));
      expect(find.text(m.cases.last.phrase), findsOneWidget);
      expect(t.takeException(), isNull, reason: m.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
  testWidgets('Practice visits all moments once before it repeats', (t) async {
    final g = await start(t, hide: true);
    await touch(t, find.text('Practice').last);
    final seen = <String>{};
    for (int i = 0; i < g.moments.length; i++) {
      final m = g.moments.singleWhere(
        (m) => find.text(m.scene).evaluate().isNotEmpty,
      );
      expect(seen.add(m.id), isTrue);
      for (final r in m.replies) {
        await touch(t, find.text(r.text));
        expect(find.text(r.note), findsOneWidget);
      }
      await touch(t, find.text('Next moment'));
    }
    expect(seen, hasLength(g.moments.length));
    expect(find.text(g.find('overlap').scene), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
