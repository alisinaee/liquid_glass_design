import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_glow.dart';
import '../tokens/apple_theme.dart';

const Color _pink = Color(0xFFFF2D95);

/// Text as a neon tube: an almost white core, a saturated tube and a wide soft glow.
///
/// Light font weights look most like bent glass. Below a [GlassGlowScope] it also lights the
/// glass near it. Screen readers read it once, as plain text.
///
/// ```dart
/// const NeonText('Open late', color: Color(0xFF00E5FF), style: TextStyle(fontSize: 48))
/// ```
///
/// When [on] changes, it warms up or dies down. Off, it stays visible as unlit glass.
class NeonText extends StatelessWidget {
  /// Creates a [NeonText].
  const NeonText(
    this.text, {
    super.key,
    this.style,
    this.color = _pink,
    this.intensity = 1,
    this.glow,
    this.reach = 200,
    this.on = true,
    this.stutter = true,
    this.textAlign = TextAlign.start,
  }) : assert(intensity >= 0),
       assert(reach >= 0);

  /// What it says.
  final String text;

  /// Font, size and weight. Its colour does not count. The weight is light if none is named.
  final TextStyle? style;

  /// The colour of the gas.
  final Color color;

  /// How bright it is, `1` as usual.
  final double intensity;

  /// How wide the glow around the tube is, in logical pixels. By the size of the text if `null`.
  final double? glow;

  /// How far its light reaches on glass, in logical pixels.
  final double reach;

  /// Whether it is lit.
  final bool on;

  /// Whether it dips twice while it warms up, as old tubes do. Never with reduced motion.
  final bool stutter;

  /// How its lines are aligned.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final TextStyle said = DefaultTextStyle.of(context).style.merge(style);
    final TextStyle font = TextStyle(
      fontFamily: said.fontFamily,
      fontFamilyFallback: said.fontFamilyFallback,
      fontSize: said.fontSize ?? 14,
      fontWeight: style?.fontWeight ?? FontWeight.w300,
      fontStyle: said.fontStyle,
      letterSpacing: said.letterSpacing,
      height: said.height,
      fontVariations: said.fontVariations,
    );
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double size = scaler.scale(font.fontSize!);
    return Semantics(
      label: text,
      textDirection: Directionality.of(context),
      child: _Neon(
        on: on,
        stutter: stutter,
        shape: _Glyphs(
          text: text,
          style: font,
          align: textAlign,
          direction: Directionality.of(context),
          scaler: scaler,
        ),
        color: color,
        intensity: intensity,
        tube: math.max(1, size * 0.045),
        glow: glow ?? 4 + size * 0.28,
        reach: reach,
      ),
    );
  }
}

/// An icon as a neon tube, see [NeonText].
///
/// The tube is bent along the outline of the glyph, with a faint glow inside, which suits solid
/// icons like `Icons.favorite`. For a glyph that is drawn with lines already, like
/// `Icons.favorite_border`, set [filled]: its lines become the tube. Icons below 24 px are
/// always filled, so that they stay legible.
class NeonIcon extends StatelessWidget {
  /// Creates a [NeonIcon].
  const NeonIcon(
    this.icon, {
    super.key,
    this.size,
    this.color = _pink,
    this.intensity = 1,
    this.glow,
    this.reach = 200,
    this.on = true,
    this.stutter = true,
    this.filled = false,
    this.semanticLabel,
  }) : assert(intensity >= 0),
       assert(reach >= 0);

  /// The icon.
  final IconData icon;

  /// Its size, that of the `IconTheme` if `null`.
  final double? size;

  /// The colour of the gas.
  final Color color;

  /// How bright it is, `1` as usual.
  final double intensity;

  /// How wide the glow is. By the [size] if `null`.
  final double? glow;

  /// How far its light reaches on glass, in logical pixels.
  final double reach;

  /// Whether it is lit.
  final bool on;

  /// Whether it dips twice while it warms up.
  final bool stutter;

  /// Whether the whole glyph is the tube, and not its outline.
  final bool filled;

  /// What screen readers say for it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double s = size ?? IconTheme.of(context).size ?? 24;
    final bool hollow = !filled && s >= 24;
    return Semantics(
      label: semanticLabel,
      child: _Neon(
        on: on,
        stutter: stutter,
        shape: _Glyphs(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: s,
            height: 1,
            fontFamily: icon.fontFamily,
            fontFamilyFallback: icon.fontFamilyFallback,
            package: icon.fontPackage,
          ),
          align: TextAlign.center,
          direction: TextDirection.ltr,
          scaler: TextScaler.noScaling,
          hollow: hollow,
          mirror: icon.matchTextDirection && Directionality.of(context) == TextDirection.rtl,
        ),
        color: color,
        intensity: intensity,
        tube: math.max(1, s * (hollow ? 0.048 : 0.03)),
        glow: glow ?? 4 + s * 0.24,
        reach: reach,
      ),
    );
  }
}

/// A neon tube bent along any path: a line, an underline, a ring or a drawing.
///
/// ```dart
/// NeonPath(
///   size: const Size(120, 120),
///   path: (size) => Path()..addOval(Offset.zero & size),
/// )
/// ```
class NeonPath extends StatelessWidget {
  /// Creates a [NeonPath].
  const NeonPath({
    super.key,
    required this.size,
    required this.path,
    this.width = 4,
    this.color = _pink,
    this.intensity = 1,
    this.glow = 16,
    this.reach = 200,
    this.on = true,
    this.stutter = true,
  }) : assert(width > 0),
       assert(intensity >= 0),
       assert(reach >= 0);

  /// How big it is in the layout.
  final Size size;

  /// The way of the tube, in a box of the laid out size.
  final Path Function(Size size) path;

  /// How thick the tube is.
  final double width;

  /// The colour of the gas.
  final Color color;

  /// How bright it is, `1` as usual.
  final double intensity;

  /// How wide the glow is.
  final double glow;

  /// How far its light reaches on glass, in logical pixels.
  final double reach;

  /// Whether it is lit.
  final bool on;

  /// Whether it dips twice while it warms up.
  final bool stutter;

  @override
  Widget build(BuildContext context) => _Neon(
    on: on,
    stutter: stutter,
    shape: _Tube(path, size),
    color: color,
    intensity: intensity,
    tube: width,
    glow: glow,
    reach: reach,
  );
}

/// How bright a tube is [at] seconds after it was switched on with a stutter, from 0 to 1. The
/// two dips are more than a third of a second apart, so it never flashes 3 times in a second.
@visibleForTesting
double neonWarmUp(double at) {
  const List<(double, double)> way = <(double, double)>[
    (0, 0), (0.16, 0.5), (0.26, 0.28), (0.58, 0.78), (0.68, 0.55), (1.3, 1), //
  ];
  for (int i = 1; i < way.length; i++) {
    if (at < way[i].$1) {
      final double t = Curves.easeInOut.transform(
        (at - way[i - 1].$1) / (way[i].$1 - way[i - 1].$1),
      );
      return way[i - 1].$2 + (way[i].$2 - way[i - 1].$2) * t;
    }
  }
  return 1;
}

// Turns switching it on and off into a brightness over time.
class _Neon extends StatefulWidget {
  const _Neon({
    required this.on,
    required this.stutter,
    required this.shape,
    required this.color,
    required this.intensity,
    required this.tube,
    required this.glow,
    required this.reach,
  });

  final bool on, stutter;
  final _Shape shape;
  final Color color;
  final double intensity, tube, glow, reach;

  @override
  State<_Neon> createState() => _NeonState();
}

class _NeonState extends State<_Neon> with SingleTickerProviderStateMixin {
  late final AnimationController _run;
  late final ValueNotifier<double> _level = ValueNotifier<double>(widget.on ? 1 : 0);
  double _from = 0;
  bool _stutters = false;
  Duration? _switched;

  @override
  void initState() {
    super.initState();
    // With reduced motion it still fades, and not in an instant.
    _run = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve)
      ..addListener(_step);
  }

  void _step() {
    final double to = widget.on ? 1 : 0;
    final double seconds = _run.value * _run.duration!.inMicroseconds / 1e6;
    _level.value = _stutters
        ? neonWarmUp(seconds)
        : _from + (to - _from) * Curves.easeInOut.transform(_run.value);
  }

  @override
  void didUpdateWidget(_Neon old) {
    super.didUpdateWidget(old);
    if (widget.on == old.on) return;
    final bool calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    // Switched back and forth quickly, it only ever gets a little brighter or dimmer.
    final bool hasty = _switched != null && now - _switched! < const Duration(milliseconds: 500);
    _switched = now;
    _from = _level.value;
    _stutters = widget.on && widget.stutter && !calm && !hasty && _from < 0.05;
    _run
      ..duration = Duration(
        milliseconds: _stutters || hasty
            ? 1300
            : widget.on
            ? 500
            : 400,
      )
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _run.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Brightness ground =
        AppleTheme.maybeOf(context)?.brightness ??
        MediaQuery.maybePlatformBrightnessOf(context) ??
        Brightness.dark;
    return _NeonBox(
      look: _Look(
        shape: widget.shape,
        color: widget.color,
        intensity: widget.intensity,
        tube: widget.tube,
        glow: widget.glow,
        reach: widget.reach,
        light: ground == Brightness.light,
      ),
      level: _level,
      field: GlassGlowScope.maybeOf(context),
    );
  }
}

@immutable
class _Look {
  const _Look({
    required this.shape,
    required this.color,
    required this.intensity,
    required this.tube,
    required this.glow,
    required this.reach,
    required this.light,
  });

  final _Shape shape;
  final Color color;
  final double intensity, tube, glow, reach;
  final bool light;

  @override
  bool operator ==(Object other) =>
      other is _Look &&
      other.shape == shape &&
      other.color == color &&
      other.intensity == intensity &&
      other.tube == tube &&
      other.glow == glow &&
      other.reach == reach &&
      other.light == light;

  @override
  int get hashCode => Object.hash(shape, color, intensity, tube, glow, reach, light);
}

// What the tube is bent into.
sealed class _Shape {
  const _Shape();
}

class _Glyphs extends _Shape {
  const _Glyphs({
    required this.text,
    required this.style,
    required this.align,
    required this.direction,
    required this.scaler,
    this.mirror = false,
    this.hollow = false,
  });

  final String text;
  final TextStyle style;
  final TextAlign align;
  final TextDirection direction;
  final TextScaler scaler;
  final bool mirror;

  // The tube runs along the outline of the glyphs.
  final bool hollow;

  @override
  bool operator ==(Object other) =>
      other is _Glyphs &&
      other.text == text &&
      other.style == style &&
      other.align == align &&
      other.direction == direction &&
      other.scaler == scaler &&
      other.mirror == mirror &&
      other.hollow == hollow;

  @override
  int get hashCode => Object.hash(text, style, align, direction, scaler, mirror, hollow);
}

class _Tube extends _Shape {
  const _Tube(this.path, this.size);

  final Path Function(Size) path;
  final Size size;

  @override
  bool operator ==(Object other) => other is _Tube && other.path == path && other.size == size;

  @override
  int get hashCode => Object.hash(path, size);
}

class _NeonBox extends LeafRenderObjectWidget {
  const _NeonBox({required this.look, required this.level, required this.field});

  final _Look look;
  final ValueListenable<double> level;
  final GlassGlowField? field;

  @override
  _RenderNeon createRenderObject(BuildContext context) => _RenderNeon(look, level, field);

  @override
  void updateRenderObject(BuildContext context, _RenderNeon renderObject) =>
      renderObject.update(look, field);
}

class _RenderNeon extends RenderBox implements GlassGlowSource {
  _RenderNeon(this._look, this._level, this._field);

  _Look _look;
  final ValueListenable<double> _level;
  GlassGlowField? _field;
  TextPainter? _text;

  void update(_Look look, GlassGlowField? field) {
    if (field != _field) {
      _field?.remove(this);
      _field = field;
      if (attached) _field?.add(this);
      markNeedsPaint();
    }
    if (look == _look) return;
    if (look.shape != _look.shape) {
      _text?.dispose();
      _text = null;
      markNeedsLayout();
    }
    _look = look;
    markNeedsPaint();
  }

  @override
  Color get glowColor => _look.color;

  @override
  double get glowIntensity => _look.intensity * _level.value;

  @override
  double get glowReach => _look.reach;

  @override
  Rect get glowRect {
    final Rect box = Offset.zero & size;
    // A line of text has room above and below its letters.
    return _look.shape is _Glyphs ? box.deflate(size.shortestSide * 0.18) : box;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _level.addListener(markNeedsPaint);
    _field?.add(this);
  }

  @override
  void detach() {
    _level.removeListener(markNeedsPaint);
    _field?.remove(this);
    super.detach();
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  @override
  bool get isRepaintBoundary => true;

  TextPainter _painter(_Glyphs g) => _text ??= TextPainter(
    text: TextSpan(text: g.text, style: g.style),
    textAlign: g.align,
    textDirection: g.direction,
    textScaler: g.scaler,
  );

  Size _sized(BoxConstraints c) {
    switch (_look.shape) {
      case final _Glyphs g:
        final TextPainter p = _painter(g)
          ..text = TextSpan(text: g.text, style: g.style)
          ..layout(minWidth: c.minWidth, maxWidth: c.maxWidth);
        return c.constrain(p.size);
      case _Tube(:final Size size):
        return c.constrain(size);
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sized(constraints);

  @override
  void performLayout() => size = _sized(constraints);

  @override
  bool hitTestSelf(Offset position) => true;

  // Draws the shape once: filled, or as a line of [width], softened by [blur].
  void _draw(Canvas canvas, Offset offset, Color color, {double? width, double blur = 0}) {
    if (color.a <= 0.002) return;
    final Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (width != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width;
    }
    if (blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    switch (_look.shape) {
      case final _Glyphs g:
        final TextPainter p = _painter(g)
          ..text = TextSpan(
            text: g.text,
            // A style with a paint takes no colour.
            style: g.style.copyWith(foreground: paint),
          )
          ..layout(minWidth: constraints.minWidth, maxWidth: constraints.maxWidth);
        if (g.mirror) {
          canvas
            ..save()
            ..translate(offset.dx * 2 + size.width, 0)
            ..scale(-1, 1);
          p.paint(canvas, offset);
          canvas.restore();
        } else {
          p.paint(canvas, offset);
        }
      case _Tube(:final Path Function(Size) path):
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = width ?? _look.tube * 0.5;
        canvas.drawPath(path(size).shift(offset), paint);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final Canvas canvas = context.canvas;
    final _Look look = _look;
    final double level = _level.value.clamp(0.0, 1.0);
    final bool tube = look.shape is _Tube;
    final bool hollow = look.shape is _Glyphs && (look.shape as _Glyphs).hollow;
    final double w = look.tube;
    final double g = look.glow;
    final Color c = look.color;
    const Color white = Color(0xFFFFFFFF);

    // The unlit glass tube, which the light covers as it comes.
    final Color glass = Color.lerp(
      look.light ? const Color(0xFF50566A) : const Color(0xFFA6AEC2),
      c,
      0.22,
    )!;
    if (level < 1) {
      _draw(canvas, offset, glass.withValues(alpha: 0.42), width: tube ? w : w * 0.9);
      _draw(
        canvas,
        offset,
        glass.withValues(alpha: hollow ? 0.07 : 0.16),
        width: tube ? w * 0.35 : null,
      );
    }
    if (level <= 0 || look.intensity <= 0) return;

    final double k = level * math.min(look.intensity, 2);
    // On a light ground the glow is a tint, and a thin one.
    final double soft = look.light ? 0.6 : 1;
    Color at(Color colour, double a) =>
        colour.withValues(alpha: (a * k * colour.a).clamp(0.0, 1.0));
    // The faint glow of the gas inside an outlined glyph.
    if (hollow) _draw(canvas, offset, at(c, 0.16 * soft), blur: w * 0.6);
    _draw(canvas, offset, at(c, 0.38 * soft), width: w + g * 0.6, blur: g * 0.8);
    _draw(canvas, offset, at(c, 0.55 * soft), width: w + g * 0.22, blur: g * 0.3);
    _draw(canvas, offset, at(c, 0.85 * soft), width: w * 2.4, blur: w * 0.9 + 0.5);
    final Color body = look.light ? Color.lerp(c, const Color(0xFF000000), 0.22)! : c;
    final Color core = Color.lerp(c, white, look.light ? 0.4 : 0.86)!;
    final double lit = level * math.min(look.intensity, 1);
    Color shown(Color colour) => colour.withValues(alpha: lit);
    if (tube || hollow) {
      _draw(canvas, offset, shown(body), width: tube ? w : w * 1.25);
      _draw(canvas, offset, shown(core), width: w * 0.46, blur: w * 0.08);
    } else {
      _draw(canvas, offset, shown(body), width: w * 1.5);
      _draw(canvas, offset, shown(core));
      // The glass wall of the tube: colour around the white core.
      _draw(
        canvas,
        offset,
        shown(c).withValues(alpha: lit * 0.75),
        width: w * 0.55,
        blur: w * 0.22,
      );
    }
  }
}
