import 'package:material_ui/material_ui.dart';

import 'model.dart';
import 'cafe_player.dart';
import 'ui.dart';
import 'settings.dart';

class Lesson extends StatefulWidget {
  const Lesson(this.moment, {super.key});
  final Moment moment;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  int selected = 0;
  @override
  Widget build(BuildContext c) {
    final m = widget.moment;
    final picked = m.cases[selected];
    final topic = m.topic;
    final hasPicture = m.art.isNotEmpty && !plain(c);
    final col = contrast(c) ? ink : topic.colour;
    Widget choice(int i) {
      final active = selected == i;
      return Semantics(
        selected: active,
        child: OutlinedButton(
          onPressed: () => setState(() => selected = i),
          style: OutlinedButton.styleFrom(
            foregroundColor: active ? Colors.white : accent(c),
            minimumSize: const Size(48, 48),
            backgroundColor: active ? accent(c) : paper,
            side: BorderSide(
              color: active
                  ? accent(c)
                  : contrast(c)
                  ? ink
                  : const Color(0xff739287),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: radius(15)),
            textStyle: font(15, weight: strong, height: 1.35),
          ),
          child: Text(m.cases[i].label, textAlign: TextAlign.center),
        ),
      );
    }

    return ReadingPage(
      title: topic.title,
      trailing: SaveButton(m),
      child: ScrollPage(
        top: 5,
        children: [
          if (hasPicture) ...[
            if (m.art == 'cafe' && !MediaQuery.disableAnimationsOf(c))
              CafePlayer(stills: _CompareArt(m))
            else
              _CompareArt(m),
            gap16,
          ],
          heading(m.title, size: 28),
          gap8,
          copy(c, m.scene, size: 17),
          gap24,
          subhead('What it might mean'),
          gap8,
          copy(c, m.read),
          gap16,
          Panel(
            colour: topic.background,
            padding: 16,
            round: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                kicker(
                  'Easy to mix up',
                  col,
                  icon: Icons.lightbulb_outline_rounded,
                ),
                gap8,
                copy(c, m.mix, size: 15),
              ],
            ),
          ),
          gap24,
          subhead('Change the context'),
          gap8,
          copy(
            c,
            'Choose a detail to see how it changes the moment.',
            quiet: true,
            size: 15,
          ),
          gap12,
          Wrap(spacing: 9, runSpacing: 9, children: [choice(0), choice(1)]),
          gap12,
          Semantics(
            liveRegion: true,
            container: true,
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    picked.detail,
                    style: font(
                      17,
                      weight: strong,
                      height: 1.45,
                      tracking: -.2,
                    ),
                  ),
                  gap8,
                  copy(c, picked.meaning),
                  gap16,
                  Divider(height: 1, color: edge(c)),
                  gap16,
                  kicker(
                    'You could say',
                    accent(c),
                    icon: Icons.chat_bubble_outline_rounded,
                  ),
                  gap8,
                  Text(picked.phrase, style: display(19, color: accent(c))),
                  CopyPhrase(picked.phrase),
                ],
              ),
            ),
          ),
          gap24,
          ActionButton(
            'Try a response',
            () => open(c, Practice(start: m)),
            icon: Icons.forum_outlined,
          ),
          gap12,
          LinkRow(
            'Sources for this moment',
            Icons.menu_book_outlined,
            () => open(c, SourcePage(ids: m.refs)),
          ),
        ],
      ),
    );
  }
}

class Practice extends StatefulWidget {
  const Practice({super.key, this.start});
  final Moment? start;
  @override
  State<Practice> createState() => _PracticeState();
}

class _PracticeState extends State<Practice> {
  late final List<Moment> deck;
  int index = 0;
  int? selected;
  bool ready = false;
  final scroll = ScrollController();
  final feedback = GlobalKey();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    final g = Guide.of(context);
    // Interleave subjects, so switching moments also changes the setting.
    final topics = [
      Topic.talk,
      Topic.words,
      Topic.culture,
      Topic.space,
      Topic.digital,
      Topic.body,
    ];
    final byTopic = [
      for (final t in topics) g.moments.where((m) => m.topic == t).toList(),
    ];
    deck = [
      for (int i = 0; i < g.moments.length; i++)
        for (final list in byTopic)
          if (i < list.length) list[i],
    ];
    if (widget.start != null) index = deck.indexOf(widget.start!);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void next() {
    scroll.jumpTo(0);
    setState(() {
      index = (index + 1) % deck.length;
      selected = null;
    });
  }

  void choose(int i) {
    setState(() => selected = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || feedback.currentContext == null) return;
      Scrollable.ensureVisible(
        feedback.currentContext!,
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 210,
        ),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext c) {
    final m = deck[index];
    final choice = selected;
    final standalone = widget.start != null;
    final art = m.art.isNotEmpty && !plain(c);
    final body = ScrollPage(
      controller: scroll,
      top: standalone ? 5 : 19,
      children: [
        if (!standalone) ...[
          Row(
            children: [
              Expanded(child: heading('Practice', size: 30)),
              SaveButton(m, round: true),
            ],
          ),
          gap8,
          copy(
            c,
            'Try either response. You can change your mind or skip a moment.',
            size: 15,
            quiet: true,
          ),
          gap16,
        ],
        if (art) ...[
          ClipRRect(borderRadius: radius(20), child: SceneArt(m)),
          gap16,
        ],
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              kicker(
                m.topic.title,
                contrast(c) ? ink : m.topic.colour,
                icon: m.topic.icon,
              ),
              gap8,
              heading(m.title, size: 24),
              gap8,
              copy(c, m.scene),
            ],
          ),
        ),
        gap24,
        subhead('What might you try?'),
        gap12,
        for (int i = 0; i < m.replies.length; i++) ...[
          Semantics(
            selected: i == choice,
            child: Panel(
              round: 17,
              padding: 15,
              colour: choice == i ? mint : paper,
              stroke: choice == i ? accent(c) : const Color(0xffbbcfc3),
              onTap: () => choose(i),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      m.replies[i].text,
                      style: font(
                        16,
                        height: 1.4,
                        weight: strong,
                        tracking: -.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    i == choice
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: accent(c),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          gap12,
        ],
        if (choice != null) ...[
          Semantics(
            key: feedback,
            container: true,
            liveRegion: true,
            child: Panel(
              colour: m.topic.background,
              padding: 17,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  kicker(
                    'What this offers',
                    contrast(c) ? ink : m.topic.colour,
                    icon: Icons.spa_outlined,
                  ),
                  gap8,
                  copy(c, m.replies[choice].note),
                ],
              ),
            ),
          ),
          gap8,
          copy(c, 'You can try the other response too.', quiet: true, size: 14),
          gap16,
        ],
        ActionButton(
          choice == null ? 'Skip this moment' : 'Next moment',
          next,
          outline: choice == null,
        ),
        gap8,
        if (m == widget.start)
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Back to the moment'),
          )
        else
          TextButton(
            onPressed: () => open(c, Lesson(m)),
            child: const Text('Explore the context'),
          ),
      ],
    );
    return standalone
        ? ReadingPage(title: 'Practice', trailing: SaveButton(m), child: body)
        : body;
  }
}

class _CompareArt extends StatefulWidget {
  const _CompareArt(this.m);
  final Moment m;
  @override
  State<_CompareArt> createState() => _CompareArtState();
}

class _CompareArtState extends State<_CompareArt> {
  late bool before = widget.m.art == 'cafe';
  static const descriptions = {
    'cafe': (
      'Your friend faces you as you speak.',
      'Your friend turns to look out of the window.',
    ),
    'arms': (
      'Their arms rest at their sides.',
      'They fold their arms across their chest.',
    ),
    'market': (
      'Your hand is by your bag.',
      'You cup your hand behind your ear.',
    ),
  };
  @override
  Widget build(BuildContext c) {
    final m = widget.m;
    final pair = descriptions[m.art];
    if (pair == null) {
      return ClipRRect(borderRadius: radius(), child: SceneArt(m));
    }
    Widget select(bool first, String text) {
      final active = first == before;
      return Expanded(
        child: Semantics(
          selected: active,
          child: TextButton(
            onPressed: () => setState(() => before = first),
            style: TextButton.styleFrom(
              shape: const RoundedRectangleBorder(),
              minimumSize: const Size(48, 48),
              backgroundColor: active ? mint : paper,
              foregroundColor: active ? accent(c) : secondary(c),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (active) ...[
                  const Icon(Icons.check_rounded, size: 18),
                  const SizedBox(width: 6),
                ],
                Flexible(child: Text(text, textAlign: TextAlign.center)),
              ],
            ),
          ),
        ),
      );
    }

    return Panel(
      padding: 0,
      child: Column(
        children: [
          Semantics(
            image: true,
            liveRegion: true,
            label: before ? pair.$1 : pair.$2,
            child: SceneArt(m, before: before),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [select(true, 'Just before'), select(false, 'The cue')],
            ),
          ),
        ],
      ),
    );
  }
}
