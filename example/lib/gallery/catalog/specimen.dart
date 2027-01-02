/// A component shown to be looked at: on a quiet ground in the appearance of the page, in
/// several of its sizes or states side by side, each with its name.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import '../design/tokens.dart';

/// The ground under specimens: nearly flat, with a few soft shapes, so that glass has
/// something to show without asking for the eye.
class _Ground extends CustomPainter {
  const _Ground(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(
      dark ? const Color(0xFF15151B) : const Color(0xFFE9E9EF),
      BlendMode.src,
    );
    void soft(double x, double y, double r, Color c) {
      final Offset at = Offset(size.width * x, size.height * y);
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[c, c.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: at, radius: r)),
      );
    }

    final double r = math.max(160, size.height);
    soft(0.16, 0.35, r, Color(dark ? 0x662563EB : 0x667AA7FF));
    soft(0.55, 0.80, r, Color(dark ? 0x557C3AED : 0x55C4A5FF));
    soft(0.88, 0.25, r, Color(dark ? 0x550E9F8A : 0x558FE3CF));
    // A few hairlines, which the rim of glass bends.
    final Paint line = Paint()
      ..color = dark ? const Color(0x14FFFFFF) : const Color(0x14000000)
      ..strokeWidth = 1;
    for (double y = 24; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.dark != dark;
}

/// The theme of glass and text on that ground.
AppleThemeData specimenTheme(Brightness page) =>
    page == Brightness.dark ? AppleThemeData.dark() : AppleThemeData.light();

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
    final Brightness page = Theme.of(context).brightness;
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
                  painter: _Ground(page == Brightness.dark),
                ),
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints room) {
                  // A wide component takes a wide cell.
                  final double least = spec.size.width > 380 ? 440 : 260;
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
                            ink: shade.dim,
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
  });

  final ComponentSpec spec;
  final Variant variant;
  final Color ink;

  @override
  State<_Specimen> createState() => _SpecimenState();
}

class _SpecimenState extends State<_Specimen> {
  late Values _values = widget.spec.valuesOf(widget.variant);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Gap.m),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 180,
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
        Text(widget.variant.name, style: Type.ui(widget.ink)),
      ],
    ),
  );
}
