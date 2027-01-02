import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'glass_render.dart';

/// Lets the glass below it catch the coloured light of the neon and the [GlassGlow]s below it:
/// `NeonText`, `NeonIcon` and `NeonPath`.
///
/// A rim that faces a light takes its colour, brightest where it is nearest, and some of it
/// spills into the bevel and faintly over the face. Lights and glass may be anywhere below the
/// scope, also one inside the other. Without a scope, neon still glows but lights nothing, and
/// glass costs nothing extra.
///
/// ```dart
/// GlassGlowScope(
///   child: Column(children: [
///     const NeonText('OPEN', color: Color(0xFFFF2D95)),
///     const GlassCard(child: Text('Lit from above')),
///   ]),
/// )
/// ```
///
/// With a `GlassScene`, put the scope around the scene. Neon in the scene's `background` is
/// also seen through the glass; neon in its `child` lights the glass but is not bent by it.
///
/// Nothing casts a shadow: a light reaches glass through whatever lies between them, a wall, a
/// card or another piece of glass, and also through a page or sheet that covers it while both
/// stay painted. Put a scope around just the part that belongs together to keep lights apart.
///
/// A light that is removed dies down on the glass in a fifth of a second.
///
/// Each piece of glass takes the six lights that reach it most strongly. The blur-only fallback
/// has a plain coloured edge, and the solid surface of high contrast has none.
class GlassGlowScope extends StatefulWidget {
  /// Creates a [GlassGlowScope].
  const GlassGlowScope({super.key, required this.child});

  /// The widgets with the lights and the glass.
  final Widget child;

  @override
  State<GlassGlowScope> createState() => _GlassGlowScopeState();

  /// The lights of the scope around [context]. Internal.
  static GlassGlowField? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scope>()?.field;
}

class _GlassGlowScopeState extends State<GlassGlowScope> {
  final GlassGlowField _field = GlassGlowField();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Scope(
    field: _field,
    child: _Frame(field: _field, child: widget.child),
  );
}

class _Scope extends InheritedWidget {
  const _Scope({required this.field, required super.child});

  final GlassGlowField field;

  @override
  bool updateShouldNotify(_Scope old) => old.field != field;
}

class _Frame extends SingleChildRenderObjectWidget {
  const _Frame({required this.field, required super.child});

  final GlassGlowField field;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFrame(field);
}

class _RenderFrame extends RenderProxyBox {
  _RenderFrame(this.field);

  final GlassGlowField field;
  final LayerHandle<_FrameLayer> _layer = LayerHandle<_FrameLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    context.addLayer(_layer.layer ??= _FrameLayer(field));
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// It is composed before all glass of the scope: where the lights are is worked out anew after it.
class _FrameLayer extends Layer {
  _FrameLayer(this.field);

  final GlassGlowField field;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) => field._lamps = null;
}

/// A render box that gives light. Internal.
abstract interface class GlassGlowSource implements RenderBox {
  /// Where the light comes from, in its own coordinates.
  Rect get glowRect;

  /// Its colour.
  Color get glowColor;

  /// How bright it is. 0 is off.
  double get glowIntensity;

  /// How far it reaches, in logical pixels.
  double get glowReach;
}

/// A light as it is on the screen right now. Internal.
typedef GlassLamp = ({Rect rect, Color color, double intensity, double reach});

/// A light as one piece of glass sees it, in the coordinates of that glass. Internal.
typedef GlassLit = ({
  Offset at,
  Size half,
  double red,
  double green,
  double blue,
  double reach,
  double within,
});

/// The lights of one [GlassGlowScope]. Internal.
class GlassGlowField {
  /// Who gives light.
  final Set<GlassGlowSource> sources = <GlassGlowSource>{};

  List<GlassLamp>? _lamps;

  /// How long the light of one that has left takes to die.
  static const Duration fade = Duration(milliseconds: 200);

  // Where each light was seen last, and the ones that have left and are dying. Of those only the
  // place and colour are kept, not the widget.
  final Map<GlassGlowSource, GlassLamp> _seen = <GlassGlowSource, GlassLamp>{};
  final Map<GlassGlowSource, _Gone> _gone = <GlassGlowSource, _Gone>{};
  int? _frame;

  /// A light came.
  void add(GlassGlowSource source) {
    sources.add(source);
    _gone.remove(source);
    _lamps = null;
  }

  /// A light left.
  void remove(GlassGlowSource source) {
    sources.remove(source);
    _lamps = null;
    final GlassLamp? last = _seen.remove(source);
    if (last == null) return;
    _gone[source] = _Gone(last);
    _frame ??= SchedulerBinding.instance.scheduleFrameCallback(_die);
  }

  /// Whether lights are left to draw, dying ones too.
  bool get isDark => sources.isEmpty && _gone.isEmpty;

  // Every frame is composed anew, so asking for frames is all it takes to fade on the glass.
  void _die(Duration now) {
    _frame = null;
    _lamps = null;
    _gone.removeWhere((_, _Gone gone) {
      final Duration since = now - (gone.since ??= now);
      gone.left = 1 - since.inMicroseconds / fade.inMicroseconds;
      return gone.left <= 0;
    });
    if (_gone.isNotEmpty) _frame = SchedulerBinding.instance.scheduleFrameCallback(_die);
  }

  /// Stops fading.
  void dispose() {
    final int? frame = _frame;
    if (frame != null) SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    _frame = null;
    _gone.clear();
    _seen.clear();
  }

  /// The lights that are on and seen, where they are in this frame.
  List<GlassLamp> lamps() => _lamps ??= <GlassLamp>[
    for (final GlassGlowSource source in sources) ?_note(source),
    for (final _Gone gone in _gone.values)
      (
        rect: gone.lamp.rect,
        color: gone.lamp.color,
        intensity: gone.lamp.intensity * gone.left * gone.left,
        reach: gone.lamp.reach,
      ),
  ];

  GlassLamp? _note(GlassGlowSource source) {
    final GlassLamp? lamp = _see(source);
    if (lamp == null) {
      _seen.remove(source);
    } else {
      _seen[source] = lamp;
    }
    return lamp;
  }

  // Where a light is on the screen. Less of it counts where a list or another clip cuts it, and
  // where it is faded from outside.
  static GlassLamp? _see(GlassGlowSource source) {
    if (!source.attached || !source.hasSize || source.glowIntensity <= 0.002) return null;
    double seen = 1;
    Rect window = Rect.largest;
    Offset shift = Offset.zero;
    for (RenderObject child = source; child.parent != null; child = child.parent!) {
      final RenderObject parent = child.parent!;
      if (!parent.paintsChild(child)) return null;
      final Rect? clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        window = window.intersect(MatrixUtils.transformRect(parent.getTransformTo(null), clip));
      }
      if (parent is RenderOpacity) seen *= parent.opacity;
      if (parent is RenderAnimatedOpacity) seen *= parent.opacity.value;
      // The content of merged glass is moved with its shape by a layer.
      if (parent is RenderGlass) shift += parent.mergeShift;
    }
    final Matrix4 to = source.getTransformTo(null);
    final Rect full = MatrixUtils.transformRect(to, source.glowRect).shift(shift);
    final Rect cut = full.intersect(window);
    if (cut.width < 0 || cut.height < 0) return null;
    if (full.width > 0 && full.height > 0) {
      seen *= math.sqrt(cut.width * cut.height / (full.width * full.height));
    }
    if (seen <= 0.002) return null;
    final double scale =
        (MatrixUtils.transformRect(to, const Rect.fromLTWH(0, 0, 100, 100)).shortestSide) / 100;
    return (
      rect: cut,
      color: source.glowColor,
      intensity: source.glowIntensity * seen,
      reach: source.glowReach * scale,
    );
  }
}

class _Gone {
  _Gone(this.lamp);

  final GlassLamp lamp;
  Duration? since;
  double left = 1;
}

/// How many lights one piece of glass takes.
const int glassMostLamps = 6;

// The light of a lamp after a distance of [d] of its reach, as in the shader.
double _fall(double d) {
  final double f = math.max(1 - d * d, 0);
  return f * f / (1 + 3 * d * d);
}

double _smooth(double from, double to, double x) {
  final double t = ((x - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

// The distance of [p] to [box], negative inside.
double _away(Offset p, Rect box) {
  final double x = math.max(box.left - p.dx, p.dx - box.right);
  final double y = math.max(box.top - p.dy, p.dy - box.bottom);
  if (x <= 0 && y <= 0) return math.max(x, y);
  return Offset(math.max(x, 0), math.max(y, 0)).distance;
}

/// The lights that glass made of [shapes] takes, strongest first. [toLocal] leads from the
/// screen to the glass, and [toward] is where its face is turned to.
///
/// A light that is about to lose its place to another one fades to nothing first, so none pops
/// when the choice changes.
List<GlassLit> glassLit(
  List<GlassLamp> lamps, {
  required Offset Function(Offset) toLocal,
  required List<Rect> shapes,
  Offset toward = Offset.zero,
}) {
  if (lamps.isEmpty) return const <GlassLit>[];
  Rect glass = shapes.first;
  for (final Rect r in shapes) {
    glass = glass.expandToInclude(r);
  }
  final List<({double score, GlassLit lit})> found = <({double score, GlassLit lit})>[];
  for (final GlassLamp lamp in lamps) {
    final Offset middle = lamp.rect.center;
    final Offset at = toLocal(middle);
    final double scale = (toLocal(middle + const Offset(1, 0)) - at).distance;
    final Rect box = Rect.fromCenter(
      center: at,
      width: lamp.rect.width * scale,
      height: lamp.rect.height * scale,
    );
    final double reach = lamp.reach * scale;
    if (!box.isFinite || reach <= 0) continue;
    final double gap = Offset(
      math.max(0, math.max(box.left - glass.right, glass.left - box.right)),
      math.max(0, math.max(box.top - glass.bottom, glass.top - box.bottom)),
    ).distance;
    if (gap >= reach) continue;
    double intensity = lamp.intensity;
    final Offset to = at - glass.center;
    if (toward != Offset.zero && to.distance > 1) {
      // A face that turns towards a light catches more of it.
      final double turned = (toward.dx * to.dx + toward.dy * to.dy) / to.distance;
      intensity *= (1 + 1.4 * turned).clamp(0.4, 1.6);
    }
    final Color c = lamp.color;
    final double score = math.max(c.r, math.max(c.g, c.b)) * c.a * intensity * _fall(gap / reach);
    if (score <= 0.001) continue;
    double inner = double.infinity;
    for (final Rect r in shapes) {
      inner = math.min(inner, _away(at, r));
    }
    final double strength = intensity * c.a;
    found.add((
      score: score,
      lit: (
        at: at,
        half: box.size / 2,
        red: c.r * strength,
        green: c.g * strength,
        blue: c.b * strength,
        reach: reach,
        within: 1 - _smooth(-24, 16, inner),
      ),
    ));
  }
  found.sort((a, b) => b.score.compareTo(a.score));
  final double cut = found.length > glassMostLamps ? found[glassMostLamps].score : 0;
  return <GlassLit>[
    for (final ({double score, GlassLit lit}) f in found.take(glassMostLamps))
      if (f.score > cut)
        _dimmed(f.lit, cut <= 0 ? 1 : _smooth(0, 1, (f.score - cut) / (f.score * 0.35))),
  ];
}

GlassLit _dimmed(GlassLit l, double k) => k >= 1
    ? l
    : (
        at: l.at,
        half: l.half,
        red: l.red * k,
        green: l.green * k,
        blue: l.blue * k,
        reach: l.reach,
        within: l.within,
      );

/// How strong the light is on glass with this [tint]: less on light glass, which would turn
/// pale and loud with it.
double glassGlowStrength(double tint) => tint > 0 ? 0.55 : 1;

/// `uEdge`, `uLamp`, `uTone` and `uMore` of the glow shaders.
List<double> glassLampValues(
  List<GlassLit> lit, {
  required double edge,
  required double pixel,
  required double alpha,
  Offset origin = Offset.zero,
}) {
  final List<double> v = List<double>.filled(4 + glassMostLamps * 12, 0)
    ..setAll(0, <double>[edge, pixel, alpha, lit.length.toDouble()]);
  for (int i = 0; i < lit.length; i++) {
    final GlassLit l = lit[i];
    v
      ..setAll(4 + i * 4, <double>[
        l.at.dx - origin.dx,
        l.at.dy - origin.dy,
        l.half.width,
        l.half.height,
      ])
      ..setAll(4 + glassMostLamps * 4 + i * 4, <double>[l.red, l.green, l.blue, l.reach])
      ..[4 + glassMostLamps * 8 + i * 4] = l.within;
  }
  return v;
}

/// The coloured edge of glass that has no shader: along [path], by how near each light is.
void glassGlowEdge(Canvas canvas, Path path, List<GlassLit> lit, double alpha) {
  canvas
    ..save()
    ..clipPath(path);
  for (final GlassLit l in lit) {
    final double most = math.max(l.red, math.max(l.green, l.blue));
    if (most <= 0) continue;
    final Color colour = Color.from(
      alpha: math.min(most, 1) * alpha,
      red: l.red / most,
      green: l.green / most,
      blue: l.blue / most,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = ui.Gradient.radial(l.at, l.reach + l.half.longestSide, <Color>[
          colour,
          colour.withValues(alpha: 0),
        ]),
    );
  }
  canvas.restore();
}
