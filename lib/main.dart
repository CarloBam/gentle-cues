import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'model.dart';
import 'ui.dart';
import 'browse.dart';
import 'learn.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Inter',
      'Noto Serif',
    ], await rootBundle.loadString('assets/fonts/LICENSE.txt'));
  });
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: paper,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  final guide = await Guide.load();
  runApp(GentleCues(guide: guide));
}

class GentleCues extends StatelessWidget {
  const GentleCues({super.key, required this.guide});
  final Guide guide;
  @override
  Widget build(BuildContext context) => GuideScope(
    guide: guide,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gentle Cues',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: pine,
          primary: pine,
          surface: cream,
          onSurface: ink,
        ),
        scaffoldBackgroundColor: cream,
        splashFactory: NoSplash.splashFactory,
        iconTheme: const IconThemeData(color: ink),
        dividerColor: line,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: font(15, weight: strong),
            minimumSize: const Size(48, 48),
            foregroundColor: pine,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: ink,
          contentTextStyle: font(15, color: Colors.white),
          behavior: SnackBarBehavior.floating,
          actionTextColor: const Color(0xffffdaa0),
        ),
      ),
      builder: (c, child) {
        final g = Guide.of(c);
        final system = MediaQuery.of(c);
        return MediaQuery(
          data: system.copyWith(
            textScaler: g.has(Preference.larger)
                ? system.textScaler.clamp(minScaleFactor: 1.25)
                : system.textScaler,
            highContrast: system.highContrast || g.has(Preference.contrast),
            disableAnimations:
                system.disableAnimations || g.has(Preference.still),
          ),
          child: child!,
        );
      },
      home: const Shell(),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  Topic? topic;
  int libraryRevision = 0;

  void select(int next, {Topic? filter, bool reset = false}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (reset) {
        topic = filter;
        libraryRevision++;
      }
      tab = next;
    });
  }

  @override
  Widget build(BuildContext c) {
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (popped, result) {
        if (!popped && tab != 0) select(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Centered(
            child: IndexedStack(
              index: tab,
              children: [
                Home(onTopic: (topic) => select(1, filter: topic, reset: true)),
                Library(key: ValueKey(libraryRevision), start: topic),
                const Practice(),
                Saved(onBrowse: () => select(1, reset: true)),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _Destinations(
          tab: tab,
          onChange: (i) => select(i),
        ),
      ),
    );
  }
}

class _Destinations extends StatelessWidget {
  const _Destinations({required this.tab, required this.onChange});
  final int tab;
  final ValueChanged<int> onChange;
  static const items = [
    ('Home', Icons.home_outlined, Icons.home_rounded),
    ('Library', Icons.menu_book_outlined, Icons.menu_book_rounded),
    ('Practice', Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded),
    ('Saved', Icons.bookmark_border_rounded, Icons.bookmark_rounded),
  ];
  @override
  Widget build(BuildContext c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper,
        border: Border(top: BorderSide(color: edge(c))),
      ),
      child: SafeArea(
        top: false,
        child: CenteredNav(
          child: LayoutBuilder(
            builder: (c, b) {
              final large =
                  b.maxWidth / 4 < MediaQuery.textScalerOf(c).scale(62);
              final buttons = List.generate(items.length, (i) {
                final item = items[i];
                final selected = i == tab;
                final col = selected ? accent(c) : secondary(c);
                return Semantics(
                  selected: selected,
                  button: true,
                  child: InkWell(
                    onTap: () => onChange(i),
                    borderRadius: radius(14),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: large ? 6 : 9),
                      child: Flex(
                        direction: large ? Axis.horizontal : Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: large ? 38 : 54,
                            height: 32,
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xffd8eddf) : null,
                              borderRadius: radius(18),
                            ),
                            child: Icon(
                              selected ? item.$3 : item.$2,
                              color: col,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: large ? 5 : 0, height: large ? 0 : 3),
                          Flexible(
                            fit: FlexFit.loose,
                            child: Text(
                              item.$1,
                              textAlign: TextAlign.center,
                              style: font(
                                13,
                                weight: selected ? strong : thin,
                                height: 1.35,
                                color: col,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              });
              if (large) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < 4; i += 2)
                      Row(
                        children: [
                          Expanded(child: buttons[i]),
                          Expanded(child: buttons[i + 1]),
                        ],
                      ),
                  ],
                );
              }
              return Row(
                children: [
                  for (final button in buttons) Expanded(child: button),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class CenteredNav extends StatelessWidget {
  const CenteredNav({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext c) => Align(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 660),
      child: child,
    ),
  );
}
