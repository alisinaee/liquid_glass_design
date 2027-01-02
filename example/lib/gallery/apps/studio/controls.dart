/// The one slim bar of Studio: play, the film's scrubber with its chapters, the sets.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../design/tokens.dart';
import '../shared.dart';
import 'film.dart';
import 'look.dart';

/// The sets the viewer can choose from.
enum StudioSet {
  noir('Noir', 0, 0, <Color>[Color(0xFF050506), Color(0xFF34343A)]),
  gallery('Gallery', 1, 0, <Color>[Color(0xFFFFFFFF), Color(0xFFCFCEC9)]),
  neon('Neon', 0, 1, <Color>[Color(0xFF23D7FF), Color(0xFFFF36B4)]);

  const StudioSet(this.label, this.day, this.tubes, this.swatch);

  final String label;
  final double day, tubes;
  final List<Color> swatch;
}

const Color _ink = Color(0xFFFFFFFF);

class Scrubber extends StatelessWidget {
  const Scrubber({
    super.key,
    required this.time,
    required this.position,
    required this.onStart,
    required this.onSeek,
    required this.onEnd,
    required this.onStep,
  });

  /// Repaints it.
  final Listenable time;
  final double Function() position;
  final VoidCallback onStart, onEnd;
  final ValueChanged<double> onSeek;

  /// To the chapter before or after.
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      void seek(Offset at) => onSeek(
        ((at.dx - 6) / (room.maxWidth - 12)).clamp(0.0, 0.9999) * filmLength,
      );
      return ListenableBuilder(
        listenable: time,
        builder: (BuildContext context, Widget? child) => Semantics(
          // A node of its own, as wide as the line.
          container: true,
          slider: true,
          label: 'Film position',
          value: chapters[chapterAt(position())].name,
          increasedValue:
              chapters[(chapterAt(position()) + 1) % chapters.length].name,
          decreasedValue:
              chapters[(chapterAt(position()) - 1) % chapters.length].name,
          onIncrease: () => onStep(1),
          onDecrease: () => onStep(-1),
          child: child,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (TapDownDetails d) {
            onStart();
            seek(d.localPosition);
          },
          onTapUp: (_) => onEnd(),
          onTapCancel: onEnd,
          onHorizontalDragStart: (DragStartDetails d) {
            onStart();
            seek(d.localPosition);
          },
          onHorizontalDragUpdate: (DragUpdateDetails d) =>
              seek(d.localPosition),
          onHorizontalDragEnd: (_) => onEnd(),
          child: CustomPaint(
            size: Size(room.maxWidth, 40),
            painter: _ScrubPainter(position, time),
          ),
        ),
      );
    },
  );
}

class _ScrubPainter extends CustomPainter {
  _ScrubPainter(this.position, Listenable repaint) : super(repaint: repaint);

  final double Function() position;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double width = size.width - 12;
    final double t = position();
    final Paint line = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.butt;
    // A stretch of line for every chapter, filled as far as the film has run.
    for (int i = 0; i < chapters.length; i++) {
      final double from = chapters[i].start;
      final double to = i + 1 < chapters.length
          ? chapters[i + 1].start
          : filmLength;
      final double a = 6 + width * from / filmLength;
      final double b = 6 + width * to / filmLength - 3;
      canvas.drawLine(
        Offset(a, y),
        Offset(b, y),
        line..color = _ink.withValues(alpha: 0.28),
      );
      if (t > from) {
        final double c = (6 + width * t / filmLength).clamp(a, b);
        canvas.drawLine(Offset(a, y), Offset(c, y), line..color = _ink);
      }
    }
    canvas.drawCircle(
      Offset(6 + width * t / filmLength, y),
      5,
      Paint()..color = _ink,
    );
  }

  @override
  bool shouldRepaint(_ScrubPainter old) => true;
}

class SetSwitch extends StatelessWidget {
  const SetSwitch({super.key, required this.chosen, required this.onChosen});

  final StudioSet chosen;
  final ValueChanged<StudioSet> onChosen;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (final StudioSet set in StudioSet.values)
        SizedBox(
          width: 28,
          height: 40,
          child: GlassPressable(
            onPressed: () => onChosen(set),
            semanticsLabel: 'Set: ${set.label}',
            selected: chosen == set,
            radius: Round.pill,
            minSize: 28,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: set.swatch,
                ),
                border: Border.all(
                  color: chosen == set ? amber : const Color(0x66FFFFFF),
                  width: chosen == set ? 2.5 : 1,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// A round button of the bar.
Widget barButton(IconData icon, String label, VoidCallback onPressed) =>
    RoundButton(
      icon: icon,
      label: label,
      onPressed: onPressed,
      size: 40,
      iconSize: 22,
      color: _ink,
    );
