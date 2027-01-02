/// A component shown to be looked at: on a quiet ground in the appearance of the page, in
/// several of its sizes or states side by side, each with its name.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import '../design/tokens.dart';

/// The colours of the ground under specimens, which the contrast test reads: the ground
/// itself, then the shapes on it.
List<Color> specimenColours(Brightness page) => page == Brightness.dark
    ? const <Color>[
        Color(0xFF1B1B25),
        Color(0xFF3553D8),
        Color(0xFF7C3AED),
        Color(0xFF0C8577),
        Color(0xFFC2416B),
      ]
    : const <Color>[
        Color(0xFFECECF3),
        Color(0xFF6E96FF),
        Color(0xFFB693FF),
        Color(0xFF55CDB4),
        Color(0xFFFF9DB4),
      ];

/// The ground under specimens: large soft shapes with a few crisp discs, rings and lines,
/// the same in every stretch of it, so that every specimen has something for its glass to
/// bend without asking for the eye.
class _Ground extends CustomPainter {
  const _Ground(this.page, {this.calm = false});

  final Brightness page;

  /// Soft colour only: no edge or line under what is read.
  final bool calm;

  // One stretch of the pattern.
  static const double _across = 292, _down = 228;

  @override
  void paint(Canvas canvas, Size size) {
    final List<Color> c = specimenColours(page);
    final bool dark = page == Brightness.dark;
    canvas.drawColor(c[0], BlendMode.src);
    for (int row = 0; row * _down < size.height; row++) {
      for (int col = 0; col * _across < size.width; col++) {
        final int turn = row * 2 + col;
        Color of(int i) => c[1 + (turn + i) % (c.length - 1)];
        final Offset o = Offset(col * _across, row * _down);
        void soft(Offset at, double r, Color colour) => canvas.drawCircle(
          o + at,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[colour, colour.withValues(alpha: 0)],
              stops: const <double>[0.2, 1],
            ).createShader(Rect.fromCircle(center: o + at, radius: r)),
        );
        soft(
          const Offset(64, 74),
          130,
          of(0).withValues(alpha: calm ? 0.35 : 0.6),
        );
        soft(
          const Offset(236, 160),
          120,
          of(1).withValues(alpha: calm ? 0.3 : 0.5),
        );
        if (calm) continue;
        canvas.drawCircle(o + const Offset(82, 66), 34, Paint()..color = of(0));
        canvas.drawCircle(
          o + const Offset(214, 132),
          20,
          Paint()..color = of(2),
        );
        final Paint line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2
          ..color = dark ? const Color(0x55FFFFFF) : const Color(0x59151530);
        canvas.drawCircle(o + const Offset(206, 66), 38, line);
        for (int i = 0; i < 3; i++) {
          final Offset from = o + Offset(20 + i * 14, 178);
          canvas.drawLine(from, from + const Offset(52, -52), line);
        }
        canvas.drawLine(
          o + const Offset(126, 110),
          o + const Offset(292, 110),
          line..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.page != page || old.calm != calm;
}

/// The theme of glass and text on that ground.
AppleThemeData specimenTheme(Brightness page) =>
    page == Brightness.dark ? AppleThemeData.dark() : AppleThemeData.light();

const double _smallest = 0.75;

/// [spec] as it is for each of [variants], in one row that wraps.
class Specimens extends StatelessWidget {
  const Specimens({
    super.key,
    required this.spec,
    required this.variants,
    this.most = 3,
  });

  final ComponentSpec spec;
  final List<Variant> variants;

  /// How many stand beside each other at most.
  final int most;

  @override
  Widget build(BuildContext context) {
    final Brightness page = spec.night
        ? Brightness.dark
        : Theme.of(context).brightness;
    final Shade shade = Shade.of(context);
    final AppleThemeData theme = specimenTheme(page);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Round.stage),
      child: AppleTheme(
        data: theme,
        child: DefaultTextStyle.merge(
          style: type(15, color: theme.colors.label),
          child: IconTheme.merge(
            data: IconThemeData(color: theme.colors.label),
            child: GlassScene(
              background: RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _Ground(page, calm: spec.calm),
                ),
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints room) {
                  // A wide component takes a wide cell, and none so narrow that a
                  // specimen is drawn under three quarters of its size.
                  final double least = math.max(
                    spec.size.width > 380 ? 440 : 260,
                    spec.size.width * _smallest + 2 * Gap.m,
                  );
                  final int across = (room.maxWidth / least).floor().clamp(
                    1,
                    math.min(most, math.max(1, variants.length)),
                  );
                  final double cell = (room.maxWidth / across).floorToDouble();
                  return Wrap(
                    children: <Widget>[
                      for (final Variant v in variants)
                        SizedBox(
                          width: cell,
                          child: _Specimen(
                            key: ValueKey<String>(v.name),
                            spec: spec,
                            variant: v,
                            ink: shade.ink,
                            plate: shade.surface,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Specimen extends StatefulWidget {
  const _Specimen({
    super.key,
    required this.spec,
    required this.variant,
    required this.ink,
    required this.plate,
  });

  final ComponentSpec spec;
  final Variant variant;
  final Color ink;

  /// Under the name, which lies on the ground.
  final Color plate;

  @override
  State<_Specimen> createState() => _SpecimenState();
}

class _SpecimenState extends State<_Specimen> {
  late Values _values = widget.spec.valuesOf(widget.variant);

  @override
  // Clipped, so that what dims the screen in one cell does not dim its neighbours.
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(Round.card),
    child: _cell(context),
  );

  Widget _cell(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Gap.m),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          // A tall component needs the room to be read.
          height: math.max(
            widget.spec.size.height > 230 ? 300 : 180,
            widget.spec.size.height * _smallest,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox.fromSize(
                size: widget.spec.size,
                child: GlassLayerGroup(
                  child: widget.spec.build(
                    context,
                    _values,
                    (String id, Object v) =>
                        setState(() => _values = _values.set(id, v)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.xs),
        _Name(
          colour: widget.plate,
          child: Text(widget.variant.name, style: Type.ui(widget.ink)),
        ),
      ],
    ),
  );
}

/// A small solid pill, so that a name reads on whatever shape lies under it.
class _Name extends StatelessWidget {
  const _Name({required this.colour, required this.child});

  final Color colour;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: colour, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: child,
    ),
  );
}
