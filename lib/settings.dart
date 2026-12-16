import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'model.dart';
import 'ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  Future<void> reset(BuildContext c, Guide guide) async {
    final clear = await showDialog<bool>(
      context: c,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Clear saved moments and settings?'),
        content: const Text(
          'This removes your bookmarks and restores the reading settings on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep them'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Clear and reset'),
          ),
        ],
      ),
    );
    if (clear == true) {
      guide.clear();
      await guide.settled;
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(
          SnackBar(
            content: Text(
              guide.storageProblem
                  ? 'Couldn’t update storage. Please check your device settings.'
                  : 'Saved moments and settings cleared.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    final g = Guide.of(c);
    Widget pref(Preference setting, String label, String hint) =>
        SwitchListTile(
          value: g.has(setting),
          onChanged: (v) => g.set(setting, v),
          activeThumbColor: Colors.white,
          activeTrackColor: accent(c),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 5,
          ),
          title: Text(label, style: font(16, weight: strong)),
          subtitle: copy(c, hint, size: 14, quiet: true),
        );
    return ReadingPage(
      title: 'Settings',
      child: ScrollPage(
        children: [
          heading('Reading preferences', size: 23),
          gap8,
          copy(
            c,
            'Your device settings still apply. Make any extra changes here.',
            size: 15,
            quiet: true,
          ),
          gap16,
          Panel(
            padding: 3,
            child: Column(
              children: [
                pref(
                  Preference.larger,
                  'Larger text',
                  'Use at least 125% text size.',
                ),
                pref(
                  Preference.contrast,
                  'More contrast',
                  'Darken text, controls and borders.',
                ),
                pref(
                  Preference.still,
                  'Reduce motion',
                  'Use still pictures and skip page fades and smooth scrolling.',
                ),
                pref(
                  Preference.plain,
                  'Hide illustrations',
                  'Keep the full story in words.',
                ),
              ],
            ),
          ),
          gap24,
          subhead('About Gentle Cues'),
          gap8,
          LinkRow(
            'How to use the app',
            Icons.lightbulb_outline_rounded,
            () => open(c, const AboutGuide()),
          ),
          LinkRow(
            'Research and sources',
            Icons.menu_book_outlined,
            () => open(c, const SourcePage()),
          ),
          LinkRow(
            'Privacy policy',
            Icons.lock_outline_rounded,
            () => open(c, const Privacy()),
          ),
          LinkRow(
            'Licences',
            Icons.article_outlined,
            () => showLicensePage(
              context: c,
              applicationName: 'Gentle Cues',
              applicationVersion: '1.0.1',
            ),
          ),
          Divider(color: edge(c)),
          LinkRow(
            'Clear bookmarks and reset',
            Icons.delete_outline_rounded,
            () => reset(c, g),
          ),
          if (g.storageProblem) ...[
            gap8,
            copy(
              c,
              'Device storage is unavailable. Changes may only last for this session.',
            ),
          ],
          gap16,
          Center(
            child: Text(
              'Gentle Cues  ·  1.0.1',
              style: font(14, color: secondary(c)),
            ),
          ),
        ],
      ),
    );
  }
}

class AboutGuide extends StatelessWidget {
  const AboutGuide({super.key});
  @override
  Widget build(BuildContext c) => ReadingPage(
    title: 'How to use the app',
    child: ScrollPage(
      children: [
        const Center(
          child: CustomPaint(size: Size.square(66), painter: Mark()),
        ),
        gap16,
        heading('Start with what you notice'),
        gap12,
        copy(
          c,
          '“My friend looked away” describes a movement. “My friend is bored” is a guess. There can be several ways to understand the same moment.',
        ),
        gap24,
        subhead('Try a different detail'),
        gap8,
        copy(
          c,
          'Open a moment and choose either detail under “Change the context”. Notice how a new piece of information changes what might help.',
        ),
        gap24,
        subhead('Use your own words'),
        gap8,
        copy(
          c,
          'The phrases are ideas. Adapt them, type them, use your communication device, or take time before replying. Listening can look different for each person.',
        ),
        gap24,
        subhead('Everyone gets a choice'),
        gap8,
        copy(
          c,
          'You can be yourself here. You never have to hold eye contact or keep still to show you care. Respect a no, give space when someone pulls away and wait for clear agreement before touching.',
        ),
        gap24,
        subhead('Learn at your pace'),
        gap8,
        copy(
          c,
          'Practice lets you compare replies without a score. Use the bookmark to keep a moment in Saved. Reading preferences are in Settings.',
        ),
        gap24,
        LinkRow(
          'Research and sources',
          Icons.menu_book_outlined,
          () => open(c, const SourcePage()),
        ),
      ],
    ),
  );
}

class SourcePage extends StatelessWidget {
  const SourcePage({super.key, this.ids});
  final List<String>? ids;
  Future<void> visit(BuildContext c, Source s) async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(s.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && c.mounted) {
      showDialog<void>(
        context: c,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: const Text('Open in a browser'),
          content: SelectableText(s.url),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext c) {
    final g = Guide.of(c);
    final list = (ids ?? g.sources.keys).map((id) => g.sources[id]!);
    return ReadingPage(
      title: ids == null ? 'Research and sources' : 'Sources for this moment',
      child: ScrollPage(
        children: [
          heading('What the evidence says', size: 23),
          gap12,
          copy(
            c,
            'Studies describe patterns in particular groups. They can’t tell us what one person is thinking. The scenes, possible explanations and replies are examples written for this app.',
          ),
          gap12,
          copy(
            c,
            'Links open in your browser. Some publications offer only an abstract for free.',
            size: 14,
            quiet: true,
          ),
          gap16,
          for (final source in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    subhead(source.title),
                    gap8,
                    copy(c, source.by, size: 14, quiet: true),
                    gap12,
                    copy(c, source.note, size: 15),
                    gap8,
                    Semantics(
                      hint: source.title,
                      child: TextButton.icon(
                        onPressed: () => visit(c, source),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('Open source'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (ids != null)
            LinkRow(
              'See all sources',
              Icons.library_books_outlined,
              () => open(c, const SourcePage()),
            ),
        ],
      ),
    );
  }
}

const privacyContact = String.fromEnvironment('PRIVACY_CONTACT');

class Privacy extends StatelessWidget {
  const Privacy({super.key});
  @override
  Widget build(BuildContext c) => ReadingPage(
    title: 'Privacy policy',
    child: ScrollPage(
      children: [
        heading('Your privacy'),
        gap12,
        copy(c, 'Gentle Cues · version 1.0.1'),
        gap16,
        copy(
          c,
          'Gentle Cues works offline. You don’t need an account. The app has no ads, analytics, camera or microphone features. We do not collect, sell or share your personal information.',
        ),
        gap24,
        subhead('On this device'),
        gap8,
        copy(
          c,
          'Your saved moments and reading preferences stay in local app storage until you clear them or remove the app. You can clear them in Settings. We don’t keep a history of your searches or practice choices.',
        ),
        gap24,
        subhead('Actions you choose'),
        gap8,
        copy(
          c,
          'Copy phrase puts the displayed example on your device clipboard. Opening a research link takes you to a website with its own privacy policy. It can receive usual browser information such as your IP address.',
        ),
        gap24,
        subhead('Privacy questions'),
        gap8,
        copy(
          c,
          privacyContact.isEmpty
              ? 'For privacy questions, use the developer contact on the Google Play listing when available.'
              : privacyContact,
        ),
      ],
    ),
  );
}
