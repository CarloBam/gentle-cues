import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'model.dart';

const ink = Color(0xff203b35);
const pine = Color(0xff216453);
const muted = Color(0xff52655f);
const cream = Color(0xfffcfaf5);
const paper = Color(0xfffffefa);
const line = Color(0xffdce3db);
const mint = Color(0xffe5f2e8);
const thin = FontWeight.w400;
const strong = FontWeight.w600;
const gap8 = SizedBox(height: 8),
    gap12 = SizedBox(height: 12),
    gap16 = SizedBox(height: 16),
    gap24 = SizedBox(height: 24);
BorderRadius radius([double d = 20]) => BorderRadius.circular(d);
bool contrast(BuildContext c) => MediaQuery.highContrastOf(c);
Color accent(BuildContext c) => contrast(c) ? const Color(0xff003e32) : pine;
Color secondary(BuildContext c) => contrast(c) ? Colors.black : muted;
Color edge(BuildContext c) => contrast(c) ? ink : line;
bool big(BuildContext c) => MediaQuery.textScalerOf(c).scale(16) > 20;
bool plain(BuildContext c) => Guide.of(c).has(Preference.plain);

TextStyle font(
  double size, {
  Color? color,
  FontWeight weight = thin,
  double height = 1.45,
  double tracking = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  letterSpacing: tracking,
);
TextStyle display(double size, {Color? color}) => TextStyle(
  fontFamily: 'NotoSerif',
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.24,
  letterSpacing: -size * .043,
  color: color,
);
Widget heading(String text, {double size = 26}) =>
    Semantics(header: true, child: Text(text, style: display(size)));
Widget subhead(String text) => Semantics(
  header: true,
  child: Text(
    text,
    style: font(19, weight: strong, tracking: -.5, height: 1.3),
  ),
);
Widget copy(BuildContext c, String s, {double size = 16, bool quiet = false}) =>
    Text(
      s,
      style: font(size, color: quiet ? secondary(c) : null, height: 1.51),
    );
Widget kicker(String label, Color color, {IconData? icon}) => Row(
  children: [
    if (icon != null) ...[
      Icon(icon, color: color, size: 17),
      const SizedBox(width: 7),
    ],
    Flexible(
      child: Text(
        label.toUpperCase(),
        style: font(
          12,
          color: color,
          weight: strong,
          tracking: 1.15,
          height: 1.35,
        ),
      ),
    ),
  ],
);

// Two speech bubbles form the same mark on the Home screen and the launcher.
class Mark extends CustomPainter {
  const Mark();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 52, size.height / 52);
    final paint = Paint()..isAntiAlias = true;
    void bubble(Color colour) {
      paint
        ..style = PaintingStyle.fill
        ..color = colour;
      canvas.drawPath(
        Path()
          ..moveTo(4, 39)
          ..lineTo(6, 31)
          ..cubicTo(-4, 17, 5, 4, 19, 4)
          ..cubicTo(30, 4, 38, 11, 38, 21)
          ..cubicTo(38, 32, 28, 39, 16, 37)
          ..lineTo(6, 41)
          ..quadraticBezierTo(3, 42, 4, 39),
        paint,
      );
    }

    canvas.save();
    canvas.translate(53, 14);
    canvas.scale(-.87, .87);
    bubble(const Color(0xffed9e68));
    canvas.restore();
    bubble(pine);
    paint.color = const Color(0xfffff4db);
    canvas.drawCircle(const Offset(13, 18), 1.95, paint);
    canvas.drawCircle(const Offset(26, 18), 1.95, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    canvas.drawPath(
      Path()
        ..moveTo(15, 25)
        ..quadraticBezierTo(19.5, 29.4, 24, 25),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(Mark oldDelegate) => false;
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext c) => Row(
    children: [
      const CustomPaint(size: Size.square(43), painter: Mark()),
      const SizedBox(width: 9),
      Flexible(
        child: Text('Gentle Cues', style: display(24, color: accent(c))),
      ),
    ],
  );
}

void open(BuildContext c, Widget page) {
  FocusManager.instance.primaryFocus?.unfocus();
  final d = Duration(milliseconds: MediaQuery.disableAnimationsOf(c) ? 0 : 180);
  Navigator.of(c).push(
    PageRouteBuilder<void>(
      transitionDuration: d,
      reverseTransitionDuration: d,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class ReadingPage extends StatelessWidget {
  const ReadingPage({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });
  final String title;
  final Widget child;
  final Widget? trailing;
  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Centered(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              child: Row(
                children: [
                  const BackButton(),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Semantics(
                      namesRoute: true,
                      header: true,
                      child: Text(
                        title,
                        style: font(17, weight: strong, tracking: -.3),
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

class Centered extends StatelessWidget {
  const Centered({super.key, required this.child, this.width = 660});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

class ScrollPage extends StatelessWidget {
  const ScrollPage({
    super.key,
    required this.children,
    this.controller,
    this.top = 10,
    this.bottom = 36,
  });
  final List<Widget> children;
  final ScrollController? controller;
  final double top, bottom;
  @override
  Widget build(BuildContext c) => SingleChildScrollView(
    controller: controller,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: EdgeInsets.fromLTRB(20, top, 20, bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.colour = paper,
    this.padding = 18,
    this.onTap,
    this.round = 20,
    this.stroke,
  });
  final Color colour;
  final Widget child;
  final double padding, round;
  final VoidCallback? onTap;
  final Color? stroke;
  @override
  Widget build(BuildContext c) {
    final body = Padding(padding: EdgeInsets.all(padding), child: child);
    return Material(
      color: colour,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius(round),
        side: BorderSide(
          color: contrast(c)
              ? ink
              : stroke ?? (colour == paper ? line : Colors.transparent),
          width: contrast(c) ? 1.6 : 1,
        ),
      ),
      child: onTap == null
          ? body
          : Semantics(
              button: true,
              child: InkWell(onTap: onTap, child: body),
            ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onTap, {
    super.key,
    this.icon = Icons.arrow_forward_rounded,
    this.outline = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool outline;
  @override
  Widget build(BuildContext c) {
    final main = accent(c);
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        foregroundColor: outline ? main : Colors.white,
        backgroundColor: outline ? paper : main,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: radius(26)),
        side: outline ? BorderSide(color: main) : null,
        textStyle: font(16, weight: strong, height: 1.32, tracking: -.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (icon != null) ...[
            const SizedBox(width: 10),
            Icon(icon, size: 21),
          ],
        ],
      ),
    );
  }
}

class RoundButton extends StatelessWidget {
  const RoundButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.filled = false,
    this.overArt = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled, overArt;
  @override
  Widget build(BuildContext c) => IconButton(
    tooltip: label,
    onPressed: onTap,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(48),
      backgroundColor: filled ? mint : paper,
      foregroundColor: filled ? accent(c) : ink,
      side: BorderSide(
        color: overArt && !contrast(c) ? Colors.transparent : edge(c),
      ),
    ),
    icon: Icon(icon, size: 23),
  );
}

class SaveButton extends StatelessWidget {
  const SaveButton(
    this.moment, {
    super.key,
    this.overArt = false,
    this.round = false,
  });
  final Moment moment;
  final bool overArt, round;
  @override
  Widget build(BuildContext c) {
    final guide = Guide.of(c);
    final saved = guide.saved.contains(moment.id);
    void change() {
      guide.toggle(moment.id);
      if (guide.storageProblem) {
        ScaffoldMessenger.of(c)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Storage is unavailable. Changes will last until you close the app.',
              ),
            ),
          );
      }
    }

    final label = saved
        ? 'Remove ${moment.title} from Saved'
        : 'Save ${moment.title}';
    final icon = saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded;
    return Semantics(
      toggled: saved,
      child: overArt || round
          ? RoundButton(label, icon, change, filled: saved, overArt: overArt)
          : IconButton(
              tooltip: label,
              icon: Icon(icon, color: accent(c)),
              onPressed: change,
            ),
    );
  }
}

class SceneArt extends StatelessWidget {
  const SceneArt(
    this.moment, {
    super.key,
    this.bookmark = false,
    this.before = false,
  });
  final Moment moment;
  final bool bookmark, before;
  @override
  Widget build(BuildContext c) => AspectRatio(
    aspectRatio: 2.24,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/scenes/${moment.art}${before ? '_before' : ''}.png',
          gaplessPlayback: true,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          cacheWidth: 1250,
          filterQuality: FilterQuality.medium,
        ),
        if (bookmark)
          Positioned(
            top: 10,
            right: 10,
            child: SaveButton(moment, overArt: true),
          ),
      ],
    ),
  );
}

class LinkRow extends StatelessWidget {
  const LinkRow(this.text, this.icon, this.tap, {super.key});
  final String text;
  final IconData icon;
  final VoidCallback tap;
  @override
  Widget build(BuildContext c) => Semantics(
    button: true,
    child: InkWell(
      onTap: tap,
      borderRadius: radius(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 6),
        child: Row(
          children: [
            Icon(icon, color: accent(c)),
            const SizedBox(width: 13),
            Expanded(
              child: Text(text, style: font(16, weight: strong)),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}

class CopyPhrase extends StatelessWidget {
  const CopyPhrase(this.phrase, {super.key});
  final String phrase;
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () async {
        try {
          await Clipboard.setData(
            ClipboardData(text: phrase.replaceAll(RegExp(r'^“|”$'), '')),
          );
          if (c.mounted) {
            ScaffoldMessenger.of(c)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Phrase copied')));
          }
        } catch (_) {
          if (c.mounted) {
            ScaffoldMessenger.of(c).showSnackBar(
              const SnackBar(
                content: Text('Couldn’t copy this phrase on this device.'),
              ),
            );
          }
        }
      },
      icon: const Icon(Icons.copy_rounded, size: 18),
      label: const Text('Copy phrase'),
    ),
  );
}
