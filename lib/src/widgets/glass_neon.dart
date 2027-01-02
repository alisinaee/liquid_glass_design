import 'dart:math' as math;
import 'dart:ui' as ui;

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
        pixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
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
    required this.pixelRatio,
  });

  final double pixelRatio;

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
      other.light == light &&
      other.pixelRatio == pixelRatio;

  @override
  int get hashCode => Object.hash(shape, color, intensity, tube, glow, reach, light, pixelRatio);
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

  // The unlit and the lit tube as pictures. They are drawn once: warming up only changes how
  // strongly the lit one shows.
  ui.Image? _unlit, _lit;
  Size _baked = Size.zero;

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
    _drop();
    markNeedsPaint();
  }

  void _drop() {
    _unlit?.dispose();
    _lit?.dispose();
    _unlit = null;
    _lit = null;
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
    _drop();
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

  // Draws the shape once: filled, or as a line of [width].
  void _draw(Canvas canvas, Color color, {double? width, BlendMode blend = BlendMode.srcOver}) {
    final Paint paint = Paint()
      ..color = color
      ..blendMode = blend
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (width != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width;
    }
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
            ..translate(size.width, 0)
            ..scale(-1, 1);
          p.paint(canvas, Offset.zero);
          canvas.restore();
        } else {
          p.paint(canvas, Offset.zero);
        }
      case _Tube(:final Path Function(Size) path):
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = width ?? _look.tube * 0.5;
        canvas.drawPath(path(size), paint);
    }
  }

  // What [draw] draws, shown as one: at [alpha], and through [filter].
  static void _as(Canvas canvas, double alpha, ui.ImageFilter? filter, VoidCallback draw) {
    if (alpha <= 0.002) return;
    canvas.saveLayer(
      null,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0))
        ..imageFilter = filter,
    );
    draw();
    canvas.restore();
  }

  static ui.ImageFilter _soft(double sigma) =>
      ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: ui.TileMode.decal);

  // Letters of some fonts are made of parts that overlap, and a line around them would show
  // every part. So glyphs are only ever lines *under* their own fill, or lines with the fill
  // taken away again: what is seen follows the outline of the joined letter. Counters stay.

  // The joined letters, grown by half of [width].
  void _grown(Canvas canvas, Color color, double width) {
    _draw(canvas, color, width: width);
    _draw(canvas, color);
  }

  // A band outside the joined letters, from [from] to [to] away from them.
  void _band(Canvas canvas, Color color, double from, double to) {
    canvas.saveLayer(null, Paint());
    _draw(canvas, color, width: to * 2);
    if (from > 0) _draw(canvas, const Color(0xFF000000), width: from * 2, blend: BlendMode.dstOut);
    _draw(canvas, const Color(0xFF000000), blend: BlendMode.dstOut);
    canvas.restore();
  }

  // The unlit glass tube.
  void _drawUnlit(Canvas canvas) {
    final _Look look = _look;
    final double w = look.tube;
    final Color glass = Color.lerp(
      look.light ? const Color(0xFF50566A) : const Color(0xFFA6AEC2),
      look.color,
      0.22,
    )!;
    switch (look.shape) {
      case _Tube():
        _draw(canvas, glass.withValues(alpha: 0.42), width: w);
        _draw(canvas, glass.withValues(alpha: 0.16), width: w * 0.35);
      case _Glyphs(hollow: true):
        _as(canvas, 0.07, null, () => _draw(canvas, glass));
        _as(canvas, 0.45, null, () => _band(canvas, glass, 0, w * 1.1));
      case _Glyphs():
        _as(canvas, 0.44, null, () {
          _grown(canvas, glass, w * 0.9);
          // Thinner inside than at the wall.
          canvas.saveLayer(
            null,
            Paint()
              ..blendMode = BlendMode.dstOut
              ..color = const Color(0x99000000)
              ..imageFilter = ui.ImageFilter.erode(radiusX: w * 0.45, radiusY: w * 0.45),
          );
          _draw(canvas, glass);
          canvas.restore();
        });
    }
  }

  // The tube alight, at full.
  void _drawLit(Canvas canvas) {
    final _Look look = _look;
    final double w = look.tube;
    final double g = look.glow;
    final Color c = look.color;
    const Color white = Color(0xFFFFFFFF);
    final double k = math.min(look.intensity, 2);
    final double lit = math.min(look.intensity, 1);
    // On a light ground the glow is a tint, and a thin one.
    final double soft = look.light ? 0.6 : 1;
    final Color body = look.light ? Color.lerp(c, const Color(0xFF000000), 0.22)! : c;
    final Color core = Color.lerp(c, white, look.light ? 0.4 : 0.86)!;
    // The glow, in three falloffs: how strong, how wide the line and how soft.
    final List<(double, double, double)> halos = <(double, double, double)>[
      (0.38, w + g * 0.6, g * 0.8),
      (0.55, w + g * 0.22, g * 0.3),
      (0.85, w * 2.4, w * 0.9 + 0.5),
    ];
    switch (look.shape) {
      case _Tube():
        for (final (double a, double width, double sigma) in halos) {
          _as(canvas, a * k * soft, _soft(sigma), () => _draw(canvas, c, width: width));
        }
        _draw(canvas, body.withValues(alpha: lit), width: w);
        _as(canvas, lit, _soft(w * 0.08), () => _draw(canvas, core, width: w * 0.46));
      case _Glyphs(hollow: true):
        // The faint glow of the gas inside.
        _as(canvas, 0.16 * k * soft, _soft(w * 0.6), () => _draw(canvas, c));
        for (final (double a, double width, double sigma) in halos) {
          // A band holds about half of what a line on the outline would, so it is stronger.
          _as(canvas, a * k * soft * 1.5, _soft(sigma), () => _band(canvas, c, 0, width / 2));
        }
        _as(canvas, lit, null, () => _band(canvas, body, 0, w * 1.25));
        _as(canvas, lit, _soft(w * 0.08), () => _band(canvas, core, w * 0.38, w * 0.86));
      case _Glyphs():
        for (final (double a, double width, double sigma) in halos) {
          _as(canvas, a * k * soft, _soft(sigma), () => _grown(canvas, c, width));
        }
        _as(canvas, lit, null, () => _grown(canvas, body, w * 1.5));
        // The white gas, a little inside the glass wall.
        _as(
          canvas,
          lit,
          ui.ImageFilter.compose(
            outer: _soft(w * 0.12),
            inner: ui.ImageFilter.erode(radiusX: w * 0.24, radiusY: w * 0.24),
          ),
          () => _draw(canvas, core),
        );
    }
  }

  // How far the glow reaches around the box.
  double get _room => _look.glow * 2.8 + _look.tube * 2.5 + 2;

  ui.Image _bake(void Function(Canvas) draw) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final double ratio = _look.pixelRatio;
    final double room = _room;
    draw(
      Canvas(recorder)
        ..scale(ratio)
        ..translate(room, room),
    );
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      math.max(1, ((size.width + room * 2) * ratio).ceil()),
      math.max(1, ((size.height + room * 2) * ratio).ceil()),
    );
    picture.dispose();
    return image;
  }

  void _show(Canvas canvas, Offset offset, ui.Image image, double alpha) {
    final double ratio = _look.pixelRatio;
    final double room = _room;
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      (offset - Offset(room, room)) & Size(image.width / ratio, image.height / ratio),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, alpha)
        ..filterQuality = FilterQuality.medium,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    if (size != _baked) {
      _drop();
      _baked = size;
    }
    final double level = _level.value.clamp(0.0, 1.0);
    // The unlit glass tube, which the light covers as it comes.
    if (level < 1) _show(context.canvas, offset, _unlit ??= _bake(_drawUnlit), 1);
    if (level <= 0 || _look.intensity <= 0) return;
    _show(context.canvas, offset, _lit ??= _bake(_drawLit), level);
  }
}
