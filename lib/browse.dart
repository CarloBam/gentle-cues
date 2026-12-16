import 'package:material_ui/material_ui.dart';
import 'model.dart';
import 'ui.dart';
import 'learn.dart';
import 'settings.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.onTopic});
  final ValueChanged<Topic?> onTopic;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int feature = 0;
  @override
  Widget build(BuildContext c) {
    final guide = Guide.of(c);
    final item = guide.featured[feature];
    final picture = !plain(c);
    final width = MediaQuery.sizeOf(c).width;
    final compact = width < 360 || big(c);
    return ScrollPage(
      top: 13,
      children: [
        Row(
          children: [
            const Expanded(child: Brand()),
            const SizedBox(width: 6),
            RoundButton(
              'Settings',
              Icons.tune_rounded,
              () => open(c, const SettingsPage()),
            ),
          ],
        ),
        gap16,
        Panel(
          padding: 0,
          round: 25,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (picture) SceneArt(item, bookmark: true),
              Padding(
                padding: EdgeInsets.fromLTRB(19, picture ? 17 : 10, 19, 19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: kicker(
                            'Featured moment',
                            accent(c),
                            icon: Icons.auto_stories_outlined,
                          ),
                        ),
                        if (!picture) SaveButton(item),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Semantics(
                      liveRegion: true,
                      child: heading(item.title, size: 28),
                    ),
                    const SizedBox(height: 6),
                    copy(c, item.scene, quiet: true),
                    gap16,
                    Row(
                      children: [
                        Expanded(
                          child: ActionButton(
                            compact ? 'Explore' : 'Explore moment',
                            () => open(c, Lesson(item)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        RoundButton(
                          'Show another moment',
                          Icons.shuffle_rounded,
                          () => setState(
                            () =>
                                feature = (feature + 1) % guide.featured.length,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        gap16,
        Row(
          children: [
            Expanded(child: heading('Browse by topic', size: 21)),
            const SizedBox(width: 6),
            TextButton(
              onPressed: () => widget.onTopic(null),
              child: const Text('See all'),
            ),
          ],
        ),
        gap8,
        LayoutBuilder(
          builder: (c, b) {
            final n = b.maxWidth >= MediaQuery.textScalerOf(c).scale(298)
                ? 2
                : 1;
            final tileWidth = (b.maxWidth - 12 * (n - 1)) / n;
            Widget tile(Topic t) => SizedBox(
              width: tileWidth,
              child: _TopicTile(
                t,
                guide.moments.where((m) => m.topic == t).length,
                () => widget.onTopic(t),
              ),
            );
            return Column(
              children: [
                for (int i = 0; i < Topic.values.length; i += n)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          tile(Topic.values[i]),
                          if (n == 2) ...[
                            const SizedBox(width: 12),
                            tile(Topic.values[i + 1]),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        gap8,
        LinkRow(
          'How to use Gentle Cues',
          Icons.lightbulb_outline_rounded,
          () => open(c, const AboutGuide()),
        ),
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile(this.topic, this.count, this.tap);
  final Topic topic;
  final int count;
  final VoidCallback tap;
  @override
  Widget build(BuildContext c) {
    final col = contrast(c) ? ink : topic.colour;
    return Panel(
      onTap: tap,
      colour: topic.background,
      padding: 15,
      round: 19,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(topic.icon, color: col, size: 30),
              Icon(Icons.arrow_forward_rounded, color: col, size: 19),
            ],
          ),
          gap12,
          Text(
            topic.title,
            style: font(
              16,
              weight: strong,
              height: 1.25,
              tracking: -.47,
              color: ink,
            ),
          ),
          const SizedBox(height: 4),
          Text('$count moments', style: font(13, color: col, height: 1.35)),
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.name, {super.key, this.trailing});
  final String name;
  final Widget? trailing;
  @override
  Widget build(BuildContext c) => Row(
    children: [
      Expanded(child: heading(name, size: 30)),
      ?trailing,
    ],
  );
}

class Library extends StatefulWidget {
  const Library({super.key, this.start});
  final Topic? start;
  @override
  State<Library> createState() => _LibraryState();
}

class _LibraryState extends State<Library> {
  late Topic? topic = widget.start;
  final search = TextEditingController();
  final scroll = ScrollController();
  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(Topic? t) {
    setState(() => topic = t);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void reset() {
    search.clear();
    change(null);
  }

  void filter() {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .88,
        maxWidth: 640,
      ),
      backgroundColor: cream,
      builder: (c) {
        Widget choice(Topic? t) {
          final selected = t == topic;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              selected: selected,
              child: Panel(
                padding: 13,
                round: 16,
                colour: selected ? mint : paper,
                stroke: selected ? pine : null,
                onTap: () {
                  Navigator.pop(c);
                  change(t);
                },
                child: Row(
                  children: [
                    Icon(
                      t?.icon ?? Icons.grid_view_rounded,
                      color: t?.colour ?? pine,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t?.title ?? 'All topics',
                        style: font(16, weight: strong),
                      ),
                    ),
                    if (selected) const Icon(Icons.check_rounded, color: pine),
                  ],
                ),
              ),
            ),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: heading('Choose a topic', size: 23)),
                    const CloseButton(),
                  ],
                ),
                gap12,
                choice(null),
                for (final t in Topic.values) choice(t),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext c) {
    final showing = Guide.of(c).moments
        .where(
          (m) => (topic == null || m.topic == topic) && m.matches(search.text),
        )
        .toList();
    return ScrollPage(
      controller: scroll,
      top: 20,
      children: [
        const PageTitle('Library'),
        gap16,
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          style: font(16),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: big(c) ? 'Search' : 'Search cues or situations',
            hintStyle: font(15, color: secondary(c)),
            filled: true,
            fillColor: paper,
            prefixIcon: const Icon(Icons.search_rounded, color: pine),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: contrast(c) ? ink : const Color(0xff81958b),
              ),
              borderRadius: radius(18),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: pine, width: 2),
              borderRadius: radius(18),
            ),
            suffixIcon: search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () => setState(search.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        gap12,
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: filter,
            style: OutlinedButton.styleFrom(
              textStyle: font(15, weight: strong),
              backgroundColor: topic?.background ?? mint,
              foregroundColor: ink,
              minimumSize: const Size(48, 48),
              side: BorderSide(color: contrast(c) ? ink : Colors.transparent),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(topic?.icon ?? Icons.tune_rounded, size: 20),
                const SizedBox(width: 8),
                Flexible(child: Text(topic?.title ?? 'All topics')),
                const SizedBox(width: 8),
                const Icon(Icons.keyboard_arrow_down_rounded),
              ],
            ),
          ),
        ),
        if (topic == Topic.culture) ...[
          gap12,
          copy(
            c,
            'People in the same community can have different customs. Start with the person in front of you.',
            size: 15,
            quiet: true,
          ),
        ],
        if (showing.isEmpty) ...[
          gap24,
          subhead('No matching moments'),
          gap8,
          copy(
            c,
            'Try a shorter word like “eyes”, “tone” or “space”, or search all topics.',
          ),
          gap16,
          ActionButton(
            'Clear search and filters',
            reset,
            icon: Icons.refresh_rounded,
            outline: true,
          ),
        ] else ...[
          gap16,
          Semantics(
            liveRegion: true,
            child: Text(
              '${showing.length} ${showing.length == 1 ? 'moment' : 'moments'}',
              style: font(14, weight: strong, color: secondary(c)),
            ),
          ),
          gap12,
          for (final m in showing) MomentRow(m),
        ],
      ],
    );
  }
}

class MomentRow extends StatelessWidget {
  const MomentRow(this.moment, {super.key, this.withPhrase = false});
  final Moment moment;
  final bool withPhrase;
  @override
  Widget build(BuildContext c) {
    final m = moment;
    final t = m.topic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: 0,
        round: 18,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => open(c, Lesson(m)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 15, 3, 15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!big(c)) ...[
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: t.background,
                              borderRadius: radius(15),
                            ),
                            child: Icon(t.icon, color: t.colour, size: 24),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.title,
                                style: font(
                                  17,
                                  weight: strong,
                                  tracking: -.4,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.detail,
                                style: font(
                                  13,
                                  color: contrast(c) ? ink : t.colour,
                                  weight: strong,
                                ),
                              ),
                              if (withPhrase) ...[
                                gap8,
                                copy(c, m.starter, size: 15, quiet: true),
                                CopyPhrase(m.starter),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 3),
              child: SaveButton(m),
            ),
          ],
        ),
      ),
    );
  }
}

class Saved extends StatelessWidget {
  const Saved({super.key, required this.onBrowse});
  final VoidCallback onBrowse;
  @override
  Widget build(BuildContext c) {
    final g = Guide.of(c);
    final items = g.saved.toList().reversed.map(g.find);
    return ScrollPage(
      top: 20,
      children: [
        const PageTitle('Saved'),
        gap12,
        if (g.storageProblem) ...[
          copy(
            c,
            'Device storage is unavailable. Changes will last until you close the app.',
          ),
          gap16,
        ],
        if (items.isEmpty) ...[
          gap24,
          const Center(
            child: CustomPaint(size: Size.square(86), painter: Mark()),
          ),
          gap24,
          Center(child: heading('A place to come back to', size: 22)),
          gap12,
          Text(
            'Tap the bookmark on a moment to keep it here with an example of what to say.',
            textAlign: TextAlign.center,
            style: font(16, color: secondary(c)),
          ),
          gap24,
          ActionButton('Browse the library', onBrowse),
        ] else ...[
          copy(
            c,
            'These phrases are a starting point. Use your own words whenever you like.',
            quiet: true,
          ),
          gap16,
          for (final m in items) MomentRow(m, withPhrase: true),
        ],
      ],
    );
  }
}
