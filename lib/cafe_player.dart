import 'package:material_ui/material_ui.dart';

import 'cafe_art.dart';
import 'ui.dart';

/// A single, silent playback. No timers run when this is first opened.
/// The two illustrated stills remain available if decoding fails.
class CafePlayer extends StatefulWidget {
  const CafePlayer({super.key, required this.stills, this.load = CafeArt.load});
  final Future<CafeArt> Function() load;
  final Widget stills;
  @override
  State<CafePlayer> createState() => _CafePlayerState();
}

class _CafePlayerState extends State<CafePlayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _clock = AnimationController(vsync: this, duration: cafeDuration);
  CafeArt? _art;
  bool _slow = false;
  bool _close = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    try {
      final art = await widget.load();
      if (!mounted) {
        art.dispose();
        return;
      }
      setState(() => _art = art);
    } catch (error) {
      debugPrint('Café animation unavailable. Using still pictures. $error');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) _clock.stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _clock.isAnimating) {
      setState(_clock.stop);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    _art?.dispose();
    super.dispose();
  }

  void playPause() {
    setState(() {
      if (_clock.isAnimating) {
        _clock.stop();
      } else {
        _clock.forward(from: _clock.isCompleted ? 0 : null);
      }
    });
  }

  void changeSpeed() {
    setState(() {
      _slow = !_slow;
      _clock.duration = cafeDuration * (_slow ? 2 : 1);
      if (_clock.isAnimating) _clock.forward();
    });
  }

  void seek(double progress) => setState(() {
    _clock.stop();
    _clock.value = progress;
  });

  @override
  Widget build(BuildContext context) {
    final art = _art;
    if (art == null) return widget.stills;
    final color = accent(context);
    return Panel(
      padding: 0,
      child: AnimatedBuilder(
        animation: _clock,
        builder: (c, _) {
          final playing = _clock.isAnimating;
          final finished = _clock.isCompleted;
          final frame = (_clock.value * cafeFrames).floor().clamp(
            0,
            cafeFrames - 1,
          );
          final description = cafeDescription(frame);
          final speed = _slow ? 'Half speed' : 'Normal speed';
          final playText = playing ? 'Pause' : (finished ? 'Replay' : 'Play');
          final zoom = _close ? 'Show the whole café' : 'Look closer';
          final play = FilledButton.icon(
            onPressed: playPause,
            icon: Icon(
              playing
                  ? Icons.pause_rounded
                  : finished
                  ? Icons.replay_rounded
                  : Icons.play_arrow_rounded,
              size: 22,
            ),
            style: FilledButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(94, 48),
              textStyle: font(15, weight: strong),
            ),
            label: Text(playText),
          );
          final scrub = Semantics(
            label: 'Scene position',
            child: Slider(
              activeColor: color,
              inactiveColor: contrast(c) ? muted : const Color(0xffcee0d4),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              value: _clock.value,
              semanticFormatterCallback: (v) =>
                  cafeDescription((v * cafeFrames).floor()),
              onChangeStart: seek,
              onChanged: seek,
            ),
          );
          final options = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: _slow ? 'Use normal speed' : 'Use half speed',
                child: TextButton(
                  onPressed: changeSpeed,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: color,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    backgroundColor: _slow ? mint : null,
                  ),
                  child: Text(
                    _slow ? '½×' : '1×',
                    semanticsLabel: speed,
                    style: font(16, color: color, weight: strong),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _close = !_close),
                tooltip: zoom,
                color: color,
                icon: Icon(
                  _close ? Icons.zoom_out_rounded : Icons.zoom_in_rounded,
                  size: 25,
                ),
              ),
            ],
          );
          Widget mark(int start, String text, bool selected) {
            return Semantics(
              selected: selected,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: radius(12)),
                  backgroundColor: selected ? mint : paper,
                  foregroundColor: selected ? color : secondary(c),
                ),
                onPressed: () => seek(start / cafeFrames),
                child: Text(
                  text,
                  style: font(14, weight: strong),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RepaintBoundary(
                child: Semantics(
                  image: true,
                  label: description,
                  child: AspectRatio(
                    aspectRatio: cafeRatio,
                    child: CustomPaint(
                      painter: _CafePainter(art, frame, _close),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 6, 6),
                child: LayoutBuilder(
                  builder: (c, b) {
                    if (big(c) || b.maxWidth < 295) {
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(child: play),
                              options,
                            ],
                          ),
                          scrub,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        play,
                        Expanded(child: scrub),
                        options,
                      ],
                    );
                  },
                ),
              ),
              Divider(height: 1, color: edge(c)),
              Padding(
                padding: const EdgeInsets.all(5),
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  children: [
                    mark(0, 'Just before', frame < 36),
                    mark(40, 'Eyes shift', frame >= 36 && frame < 57),
                    mark(cafeFrames, 'The cue', frame >= 57),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CafePainter extends CustomPainter {
  const _CafePainter(this.art, this.frame, this.closeUp);
  final CafeArt art;
  final int frame;
  final bool closeUp;
  @override
  void paint(Canvas canvas, Size size) =>
      art.paint(canvas, size, frame, closeUp: closeUp);
  @override
  bool shouldRepaint(_CafePainter oldDelegate) =>
      oldDelegate.art != art ||
      oldDelegate.frame != frame ||
      oldDelegate.closeUp != closeUp;
}
