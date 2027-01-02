/// What the pieces carry once they have become parts of a screen, and then a title.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import 'controls_on_glass.dart';
import 'film.dart';
import 'look.dart';
import 'rig.dart';

/// The size each content is drawn at, in design units.
Size partSize(Part part, {required bool wide}) => switch (part) {
  Part.card => wide ? const Size(268, 330) : const Size(308, 160),
  Part.toggle => const Size(142, 74),
  Part.tabs => wide ? const Size(320, 66) : const Size(286, 64),
  Part.player => wide ? const Size(320, 98) : const Size(308, 86),
  Part.dial => const Size(126, 126),
  Part.liquid => wide ? const Size(262, 132) : const Size(296, 108),
  Part.glass => wide ? const Size(232, 132) : const Size(296, 108),
  Part.design => wide ? const Size(278, 132) : const Size(296, 108),
  Part.none => const Size(1, 1),
};

/// What the parts that change with the settings say.
typedef Readout = ({
  int kelvin,
  String iris,
  bool fill,
  bool sequence,
  LampMode mode,
});

/// What the parts need of the studio.
abstract interface class Parts {
  ValueListenable<Readout> get readout;

  /// Repaints what moves, which reads [shown].
  Listenable get frame;
  Scene get shown;
  Rig get rig;

  void claim(int pointer);

  /// Changes the rig, and takes the studio over if the film had it.
  void set(void Function(Rig rig) change);

  void chooseMode(LampMode mode);
}

Widget partContent(Part part, Color ink, Parts parts, {required bool wide}) {
  final Color dim = ink.withValues(alpha: 0.74);
  Text over(String text) => Text(
    text,
    maxLines: 1,
    style: type(
      10,
      weight: 600,
      color: ink.withValues(alpha: 0.9),
      spacing: 2.2,
      height: 1.2,
    ),
  );
  Widget word(String text) => Center(
    child: Text(
      text,
      maxLines: 1,
      style: type(
        wide ? 64 : 60,
        weight: 600,
        color: ink,
        height: 1.05,
        spacing: -2.4,
      ),
    ),
  );
  Widget reading(Widget Function(Readout now) build) =>
      ValueListenableBuilder<Readout>(
        valueListenable: parts.readout,
        builder: (BuildContext context, Readout now, _) => build(now),
      );
  return switch (part) {
    Part.none => const SizedBox.shrink(),
    Part.liquid => word('Liquid'),
    Part.glass => word('Glass'),
    Part.design => word('Design'),
    Part.card => reading((Readout now) {
      String k(int v) => '${v.clamp(warmest.toInt(), coolest.toInt())} kelvin';
      void turn(Offset at, Size size) {
        final double v = ((at.dx - 2) / (size.width - 4)).clamp(0.0, 1.0);
        parts.set(
          (Rig r) => r.kelvin =
              ((warmest + v * (coolest - warmest)) / 100).round() * 100,
        );
      }

      return Padding(
        padding: EdgeInsets.fromLTRB(26, wide ? 34 : 16, 26, wide ? 28 : 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            over('KEY LIGHT'),
            const Spacer(),
            Text(
              '${now.kelvin} K',
              maxLines: 1,
              style: type(
                wide ? 54 : 40,
                weight: 300,
                color: ink,
                height: 1.05,
                spacing: -1.6,
              ),
            ),
            Text(
              'Drag the bars to warm or cool it',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type(13, color: dim, height: 1.4),
            ),
            const Spacer(),
            OnGlass(
              label: 'Key light colour temperature',
              ink: ink,
              claim: parts.claim,
              radius: 10,
              value: k(now.kelvin),
              more: k(now.kelvin + 100),
              less: k(now.kelvin - 100),
              onStep: (int by) => parts.set(
                (Rig r) =>
                    r.kelvin = (r.kelvin + by * 100).clamp(warmest, coolest),
              ),
              onDrag: turn,
              onDragStart: turn,
              child: SizedBox(
                height: wide ? 72 : 48,
                width: double.infinity,
                child: CustomPaint(painter: _MeterPainter(ink, parts)),
              ),
            ),
          ],
        ),
      );
    }),
    Part.player => Padding(
      padding: const EdgeInsets.only(left: 14, right: 20),
      child: reading(
        (Readout now) => Row(
          children: <Widget>[
            SizedBox.square(
              dimension: 52,
              child: OnGlass(
                label: now.sequence
                    ? 'Pause the light sequence'
                    : 'Play the light sequence',
                ink: ink,
                claim: parts.claim,
                onTap: () => parts.set((Rig r) => r.playing = !r.playing),
                child: Center(
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      now.sequence
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 26,
                      color: ink.computeLuminance() > 0.5
                          ? const Color(0xFF0A0A0C)
                          : const Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              // The words and the line are centred as one; the target of the line reaches
              // up over the words and down past it, and pushes nothing.
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints room) => Stack(
                  children: <Widget>[
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Slow Light',
                            maxLines: 1,
                            style: type(
                              15,
                              weight: 600,
                              color: ink,
                              height: 1.25,
                            ),
                          ),
                          Text(
                            'Light sequence',
                            maxLines: 1,
                            style: type(12, color: dim, height: 1.25),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: room.maxHeight / 2 - 6.5,
                      height: 48,
                      child: _Progress(parts: parts, ink: ink),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    Part.toggle => Center(
      child: reading(
        (Readout now) => SizedBox(
          width: 126,
          height: 58,
          child: OnGlass(
            label: 'Fill lamp',
            ink: ink,
            claim: parts.claim,
            toggled: now.fill,
            onTap: () => parts.set((Rig r) => r.fill = !r.fill),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        'Fill',
                        maxLines: 1,
                        style: type(16, weight: 600, color: ink),
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 30,
                    padding: const EdgeInsets.all(3),
                    alignment: now.fill
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: now.fill ? amber : ink.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const SizedBox.square(
                      dimension: 24,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFFFFFFFF),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    Part.tabs => reading(
      (Readout now) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          for (final (LampMode mode, IconData icon)
              in const <(LampMode, IconData)>[
                (LampMode.orbit, Icons.motion_photos_on_rounded),
                (LampMode.sweep, Icons.swap_horiz_rounded),
                (LampMode.still, Icons.stop_circle_outlined),
                (LampMode.follow, Icons.near_me_rounded),
              ])
            SizedBox(
              width: 58,
              height: 52,
              child: OnGlass(
                label: mode.label,
                ink: ink,
                claim: parts.claim,
                selected: now.mode == mode,
                onTap: () => parts.chooseMode(mode),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(icon, size: 24, color: now.mode == mode ? ink : dim),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 4,
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: now.mode == mode
                              ? amber
                              : const Color(0x00000000),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
    Part.dial => Center(
      child: reading(
        (Readout now) => SizedBox.square(
          dimension: 106,
          child: _Dial(parts: parts, ink: ink, value: now.iris, over: over),
        ),
      ),
    ),
  };
}

// The iris: turned round by a drag, or stepped by the arrows.
class _Dial extends StatefulWidget {
  const _Dial({
    required this.parts,
    required this.ink,
    required this.value,
    required this.over,
  });

  final Parts parts;
  final Color ink;
  final String value;
  final Text Function(String) over;

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> {
  double _angle = 0;

  static double _of(Offset at, Size size) =>
      math.atan2(at.dy - size.height / 2, at.dx - size.width / 2);

  @override
  Widget build(BuildContext context) {
    final Parts parts = widget.parts;
    String after(double by) => fNumber((parts.rig.iris + by).clamp(0.0, 1.0));
    return OnGlass(
      label: 'Iris',
      ink: widget.ink,
      claim: parts.claim,
      value: widget.value,
      more: after(0.08),
      less: after(-0.08),
      onStep: (int by) =>
          parts.set((Rig r) => r.iris = (r.iris + by * 0.08).clamp(0.0, 1.0)),
      onDragStart: (Offset at, Size size) => _angle = _of(at, size),
      onDrag: (Offset at, Size size) {
        final double now = _of(at, size);
        // The shortest way round from where it was.
        final double by =
            (now - _angle + 3 * math.pi) % (2 * math.pi) - math.pi;
        _angle = now;
        parts.set((Rig r) => r.iris = (r.iris + by / 4.71).clamp(0.0, 1.0));
      },
      child: CustomPaint(
        painter: _DialPainter(widget.ink, parts),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ExcludeSemantics(
              child: Column(
                children: <Widget>[
                  Text(
                    widget.value,
                    style: type(
                      24,
                      weight: 300,
                      color: widget.ink,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  widget.over('IRIS'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.parts, required this.ink});

  final Parts parts;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    void seek(Offset at, Size size) => parts.set(
      (Rig r) =>
          r.sequence = ((at.dx - 7) / (size.width - 14)).clamp(0.0, 0.999),
    );
    return ListenableBuilder(
      listenable: parts.readout,
      builder: (BuildContext context, _) {
        String at(double by) =>
            '${(((parts.shown.sequence + by) % 1) * sequenceLength).round()} s';
        return OnGlass(
          label: 'Light sequence position',
          ink: ink,
          claim: parts.claim,
          radius: 10,
          value: at(0),
          more: at(0.05),
          less: at(-0.05),
          onStep: (int by) =>
              parts.set((Rig r) => r.sequence = (r.sequence + by * 0.05) % 1),
          onDrag: seek,
          onDragStart: seek,
          child: SizedBox(
            height: 48,
            width: double.infinity,
            child: CustomPaint(painter: _LinePainter(ink, parts)),
          ),
        );
      },
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.ink, this.parts) : super(repaint: parts.frame);

  final Color ink;
  final Parts parts;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double x = 7 + (size.width - 14) * parts.shown.sequence;
    final Paint line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: 0.25);
    canvas.drawLine(Offset(7, y), Offset(size.width - 7, y), line);
    canvas.drawLine(Offset(7, y), Offset(x, y), line..color = ink);
    canvas.drawCircle(Offset(x, y), 5.5, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.ink != ink;
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.ink, this.parts) : super(repaint: parts.frame);

  final Color ink;
  final Parts parts;

  @override
  void paint(Canvas canvas, Size size) {
    const List<double> bars = <double>[
      0.2, 0.28, 0.35, 0.5, 0.62, 0.8, 0.94, 1, 0.9, 0.74, 0.66, 0.5, //
      0.42, 0.38, 0.3, 0.22, 0.26, 0.18, 0.14, 0.1,
    ];
    final double v = (parts.shown.kelvin - warmest) / (coolest - warmest);
    final int chosen = (v * (bars.length - 1)).round();
    final double step = size.width / bars.length;
    final double time = parts.shown.time;
    final double tall = math.min(size.height - 12, size.height * 0.7);
    final double base = size.height - 6;
    for (int i = 0; i < bars.length; i++) {
      // They breathe, as a meter does with the light it reads.
      final double h =
          tall * bars[i] * (0.86 + 0.14 * math.sin(time * 2.4 + i));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * step + step * 0.25, base - h, step * 0.45, h),
          const Radius.circular(2),
        ),
        Paint()
          ..color = i == chosen
              ? kelvinColor(parts.shown.kelvin)
              : ink.withValues(alpha: i < chosen ? 0.8 : 0.32),
      );
    }
    final double x = chosen * step + step * 0.48;
    canvas.drawCircle(
      Offset(x, base - tall - 5),
      3,
      Paint()..color = kelvinColor(parts.shown.kelvin),
    );
  }

  @override
  bool shouldRepaint(_MeterPainter old) => old.ink != ink;
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.ink, this.parts) : super(repaint: parts.frame);

  final Color ink;
  final Parts parts;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect ring = (Offset.zero & size).deflate(7);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = ink.withValues(alpha: 0.2);
    canvas.drawArc(ring, 2.36, 4.71, false, line);
    final double sweep = 4.71 * parts.shown.iris;
    canvas.drawArc(ring, 2.36, sweep, false, line..color = amber);
    final double a = 2.36 + sweep;
    canvas.drawCircle(
      ring.center + Offset(math.cos(a), math.sin(a)) * (ring.width / 2),
      5,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.ink != ink;
}
