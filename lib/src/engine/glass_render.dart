import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../motion/glass_body.dart';
import 'glass_glow.dart';
import 'glass_homography.dart';
import 'glass_lens.dart';
import 'glass_light.dart';
import 'glass_merge.dart';
import 'glass_merge_model.dart';
import 'glass_optical_spec.dart';
import 'glass_pose.dart';
import 'glass_renderer_tier.dart';
import 'glass_scene.dart';
import 'glass_shader_registry.dart';
import 'glass_shadow_cache.dart';
import 'glass_tilt.dart';

/// Everything a piece of glass is drawn with.
@immutable
class GlassPaint {
  /// Creates the settings of one piece of glass.
  const GlassPaint({
    required this.spec,
    required this.tier,
    required this.radius,
    required this.cornerExponent,
    required this.thickness,
    required this.presence,
    required this.hoverGlow,
    required this.hoverLens,
    required this.pixelRatio,
    required this.light,
    required this.solid,
    required this.border,
    required this.borderWidth,
    required this.focus,
    this.tint,
    this.tilt,
    this.glow,
    this.calm = false,
    this.glassId,
    this.glassUnion,
    this.glassTransition = GlassTransition.matchedGeometry,
  });

  /// The colour of the glass.
  final Color? tint;

  /// The lights that shine on it, or `null` without a `GlassGlowScope`.
  final GlassGlowField? glow;

  /// How it turns in space, or `null` if it stays flat.
  final GlassTilt? tilt;

  /// Reduced motion: it does not turn, only its light answers.
  final bool calm;

  /// Who it is inside a `GlassMerge`, and with whom it is one shape there.
  final Object? glassId, glassUnion;

  /// How it comes and goes there.
  final GlassTransition glassTransition;

  /// What the glass is like.
  final GlassOpticalSpec spec;

  /// How it is drawn.
  final GlassRendererTier tier;

  /// Corners.
  final double radius, cornerExponent;

  /// The size its thickness goes by. Its own shorter side if `null`.
  final double? thickness;

  /// How far it has appeared, and what the pointer does to it.
  final double presence, hoverGlow, hoverLens;

  /// Device pixels per logical pixel.
  final double pixelRatio;

  /// Where the light comes from.
  final GlassLight light;

  /// Colours of the solid surface.
  final Color solid, border;

  /// Width of the border of the solid surface.
  final double borderWidth;

  /// Colour of the focus ring, or `null` without focus.
  final Color? focus;
}

// Glass that shares one copy of the screen.
class _Batch {
  _Batch(this.glass, this.seen, this.id);

  /// Where each of them is on the screen.
  final Map<RenderGlass, ({Rect rect, Rect window})> seen;

  final List<RenderGlass> glass;

  /// The id of the copy that their shader filters read.
  final int id;

  bool blurred = false;

  /// The id for a blur of [sigma]: the engine blurs once for all filters that are the same.
  int blurId(double sigma) => id - 1 - (sigma * 20).round();
}

/// The pieces of glass below one `GlassLayerGroup`. Their shadows are drawn before all of them.
class GlassGroup {
  final Set<RenderGlass> _members = <RenderGlass>{};

  /// Whether its glass reads one shared copy of the screen.
  bool shareBackdrop = true;

  // Flutter's own `BackdropKey`s count up from 0, so ids below 0 are free. Every group has a
  // range of them.
  static int _groups = 0;
  final int _ids = -(++_groups) * 1000000000;

  // The glass in the order it was composed in, in this frame and in the one before.
  Set<RenderGlass> _order = <RenderGlass>{};
  Set<RenderGlass> _before = <RenderGlass>{};
  Map<RenderGlass, _Batch>? _batches;
  Layer? _shadows;

  void _newFrame() {
    if (_order.isNotEmpty) {
      _before = _order;
      _order = <RenderGlass>{};
    }
    _batches = null;
  }

  /// The glass that reads a shared copy together with [glass], or `null` if it takes its own.
  _Batch? _batchOf(RenderGlass glass) {
    if (_order.contains(glass)) _newFrame();
    _order.add(glass);
    return (_batches ??= _plan())[glass];
  }

  // A copy can be shared by glass that is drawn one after the other without lying on each other.
  // Glass that lies on glass of the run starts the next one, and so shows it. Glass that is faded
  // from outside takes a copy of its own. The order is the one of the last frame: glass that is
  // new takes its own copy once.
  Map<RenderGlass, _Batch> _plan() {
    final Map<RenderGlass, _Batch> plan = <RenderGlass, _Batch>{};
    if (!shareBackdrop) return plan;
    final List<Rect> under = <Rect>[];
    List<RenderGlass> run = <RenderGlass>[];
    final Map<RenderGlass, ({Rect rect, Rect window})> seen =
        <RenderGlass, ({Rect rect, Rect window})>{};
    int runs = 0;
    void close() {
      // For one piece alone there is nothing to share.
      if (run.length > 1) {
        final _Batch batch = _Batch(run, seen, _ids - (++runs) * 100000);
        for (final RenderGlass glass in run) {
          plan[glass] = batch;
        }
      }
      run = <RenderGlass>[];
      under.clear();
    }

    for (final RenderGlass glass in _before) {
      if (!_members.contains(glass)) continue;
      final ({Rect rect, Rect window})? on = glass._onScreen();
      if (on == null) continue;
      if (under.any(on.rect.deflate(0.5).overlaps)) close();
      under.add(on.rect);
      if (!glass._apart()) {
        run.add(glass);
        seen[glass] = on;
      }
    }
    close();
    return plan;
  }

  /// Has all its glass draw again.
  void repaint() {
    for (final RenderGlass glass in _members) {
      glass.markNeedsPaint();
    }
  }
}

/// Draws a piece of glass and its child, both where the springs of its body are.
class RenderGlass extends RenderProxyBox implements GlassReach {
  /// Creates the glass.
  RenderGlass(this._paint, this._body, this._backdrop, this._group, [this._merge]);

  GlassMergeHost? _merge;
  final LayerHandle<_FollowLayer> _follow = LayerHandle<_FollowLayer>();

  /// See [GlassPaint.tint].
  Color? get tint => _paint.tint;

  /// See [GlassPaint.glassId].
  Object? get glassId => _paint.glassId;

  /// See [GlassPaint.glassUnion].
  Object? get glassUnion => _paint.glassUnion;

  /// See [GlassPaint.glassTransition].
  GlassTransition get glassTransition => _paint.glassTransition;

  /// The shape that it brings into a `GlassMerge`.
  double get mergeRadius => _paint.radius;

  /// See [mergeRadius].
  double get mergeExponent => _paint.cornerExponent;

  /// See [mergeRadius].
  double get mergePresence => _paint.presence;

  /// Where it is in [merge], and the light of the pointer on it. `null` if it is not painted.
  ({Rect rect, double scale, Offset at, double radius, double strength})? mergeShape(
    RenderBox merge,
  ) {
    if (!hasSize || size.isEmpty || _paint.presence <= 0.004) return null;
    if (!(_follow.layer?.attached ?? false)) return null;
    for (RenderObject child = this; child != merge; child = child.parent!) {
      if (child.parent == null || !child.parent!.paintsChild(child)) return null;
    }
    final Matrix4 place = getTransformTo(merge);
    final GlassLens lens = _lens;
    return (
      rect: MatrixUtils.transformRect(place, lens.bounds),
      scale: GlassPlacement.of(place).scale,
      at: MatrixUtils.transformPoint(place, lens.center + lens.glow.at),
      radius: lens.glow.radius,
      strength: lens.glow.strength,
    );
  }

  GlassPaint _paint;
  GlassBody _body;
  GlassBackdrop? _backdrop;
  GlassGroup? _group;
  ui.FragmentShader? _shader;
  ui.FragmentShader? _shadow;
  ui.FragmentShader? _tiltShader;
  ui.FragmentShader? _glowShader;
  ui.ImageFilter? _filter;
  List<double>? _filterValues;
  final _Kept _shadowPicture = _Kept();
  final LayerHandle<_GlassLayer> _glass = LayerHandle<_GlassLayer>();
  final LayerHandle<TransformLayer> _content = LayerHandle<TransformLayer>();

  /// How it is drawn right now.
  GlassRendererTier get tier => _paint.tier;

  /// What moves it.
  GlassBody get body => _body;

  /// How far the `GlassMerge` around it has moved its content right now.
  Offset get mergeShift => _merge?.follow(this)?.shift ?? Offset.zero;

  /// The lights that it takes in this frame, where its face is flat.
  @visibleForTesting
  List<GlassLit> get lit {
    final GlassGlowField? field = _paint.glow;
    if (field == null || field.sources.isEmpty || _paint.tier == GlassRendererTier.accessible) {
      return const <GlassLit>[];
    }
    final List<GlassLamp> lamps = field.lamps();
    if (lamps.isEmpty) return const <GlassLit>[];
    final GlassPose? p = pose;
    final Matrix4 to = getTransformTo(null);
    return glassLit(
      lamps,
      toLocal: GlassHomography.of(p == null ? to : to.multiplied(p.matrix)).inverse.at,
      shapes: <Rect>[_lens.bounds],
      toward: p?.normal ?? Offset.zero,
    );
  }

  /// Where it is in space, or `null` while it lies flat.
  GlassPose? get pose {
    final GlassTilt? tilt = _paint.tilt;
    if (tilt == null || !hasSize || _merge != null) return null;
    final Offset turn = _body.turn;
    return GlassPose.of(
      tilt: tilt,
      size: size,
      centre: size.center(_body.shift),
      x: turn.dx,
      y: turn.dy,
      lift: _body.lift,
      push: _body.push,
      calm: _paint.calm,
    );
  }

  @override
  Rect get reachBounds {
    final Rect box = Offset.zero & size;
    final GlassPose? p = pose;
    return p == null ? box : MatrixUtils.transformRect(p.matrix, box);
  }

  // The content lies on the face, wherever that is.
  Matrix4 get _contentPlace {
    final GlassPose? p = pose;
    return p == null ? _place : p.matrix.multiplied(_place);
  }

  /// Takes over new settings.
  void update(
    GlassPaint paint,
    GlassBody body,
    GlassBackdrop? backdrop,
    GlassGroup? group, [
    GlassMergeHost? merge,
  ]) {
    // A piece that only changes keeps its turn among the merged ones.
    if (attached && merge == _merge) {
      _body.removeListener(markNeedsPaint);
      _group?._members.remove(this);
      _backdrop?.forget(this);
    } else if (attached) {
      _leave();
    }
    final bool turned = paint.tilt != _paint.tilt || paint.calm != _paint.calm;
    _merge = merge;
    _paint = paint;
    _body = body;
    _backdrop = backdrop;
    _group = group;
    if (attached) _join();
    markNeedsPaint();
    // What floats above the face moves with it.
    if (turned) _body.touch();
  }

  void _join() {
    _body.addListener(markNeedsPaint);
    _group?._members.add(this);
    _merge?.add(this);
  }

  void _leave() {
    _body.removeListener(markNeedsPaint);
    _group?._members.remove(this);
    _backdrop?.forget(this);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _join();
  }

  @override
  void detach() {
    _leave();
    _merge?.remove(this);
    super.detach();
  }

  @override
  void dispose() {
    _glass.layer = null;
    _follow.layer = null;
    _content.layer = null;
    _shadowPicture.dispose();
    _shader?.dispose();
    _shadow?.dispose();
    _tiltShader?.dispose();
    _glowShader?.dispose();
    super.dispose();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void performLayout() {
    super.performLayout();
    _body.size = size;
  }

  Matrix4 get _place {
    final Offset c = size.center(Offset.zero);
    final Offset s = _body.shift;
    final double x = _body.scaleX;
    final double y = _body.scaleY;
    return Matrix4(
      x,
      0,
      0,
      0,
      0,
      y,
      0,
      0,
      0,
      0,
      1,
      0, //
      c.dx + s.dx - c.dx * x,
      c.dy + s.dy - c.dy * y,
      0,
      1,
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.multiply(_contentPlace);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _contentPlace,
        position: position,
        hitTest: (BoxHitTestResult result, Offset position) =>
            super.hitTestChildren(result, position: position),
      );

  // Whether it is drawn into a picture of its own below [top], and not straight onto the screen:
  // faded, filtered or masked from outside, by opacity, a fading transition and the like.
  bool _apart({Layer? top}) {
    for (Layer? l = _glass.layer?.parent; l != null && l != top; l = l.parent) {
      if (l is OpacityLayer && (l.alpha ?? 255) < 255 ||
          l is ColorFilterLayer ||
          l is ImageFilterLayer ||
          l is ShaderMaskLayer ||
          l is BackdropFilterLayer) {
        return true;
      }
    }
    return false;
  }

  // Where it shows on the screen, and how much of the screen the clips above leave to it. `null`
  // if it is not painted at all: offstage, hidden or scrolled out of a list.
  ({Rect rect, Rect window})? _onScreen() {
    if (!hasSize || size.isEmpty || _paint.presence <= 0.004) return null;
    if (!(_glass.layer?.attached ?? false)) return null;
    Rect window = Rect.largest;
    for (RenderObject child = this; child.parent != null; child = child.parent!) {
      final RenderObject parent = child.parent!;
      if (!parent.paintsChild(child)) return null;
      final Rect? clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        window = window.intersect(MatrixUtils.transformRect(parent.getTransformTo(null), clip));
      }
    }
    // The bounds of its lens, without working out the rest of it.
    Rect bounds = Rect.fromCenter(
      center: size.center(_body.shift),
      width: size.width * _body.scaleX,
      height: size.height * _body.scaleY,
    );
    final GlassPose? p = pose;
    if (p != null) bounds = MatrixUtils.transformRect(p.matrix, bounds);
    return (rect: MatrixUtils.transformRect(getTransformTo(null), bounds), window: window);
  }

  // The blur of all glass that shares, drawn by the first of them. Only then is the copy for
  // their shaders taken, so it has the blur under every one of them.
  void _drawBlur(ui.SceneBuilder builder, _GlassLayer layer, _Batch batch) {
    batch.blurred = true;
    final Rect window = batch.seen[this]!.window.inflate(0.5);
    final Matrix4 back = Matrix4.tryInvert(getTransformTo(null)) ?? Matrix4.identity();
    batch.glass.removeWhere((RenderGlass glass) {
      if (glass == this) return false;
      final ({Rect rect, Rect window}) other = batch.seen[glass]!;
      final Rect seen = other.rect.intersect(other.window);
      return !seen.isEmpty && window.expandToInclude(seen) != window;
    });
    for (final RenderGlass glass in batch.glass) {
      final GlassLens lens = glass._lens;
      final double sigma = _step(lens.preBlur);
      if (sigma <= 0) continue;
      final Matrix4 to = back.clone()..multiply(glass.getTransformTo(null));
      final GlassPose? turned = glass.pose;
      if (turned != null) to.multiply(turned.matrix);
      layer.keep(builder.pushTransform(to.storage));
      layer.keep(builder.pushClipPath(lens.path));
      layer.keep(
        builder.pushBackdropFilter(
          ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          backdropId: batch.blurId(sigma),
        ),
      );
      builder
        ..pop()
        ..pop()
        ..pop();
    }
  }

  // Blurs are only the same if their strength is.
  static double _step(double sigma) => sigma <= 0.01 ? 0 : (sigma * 20).roundToDouble() / 20;

  GlassLens get _lens => GlassLens(
    spec: _paint.spec,
    size: size,
    body: _body,
    radius: _paint.radius,
    cornerExponent: _paint.cornerExponent,
    thickness: _paint.thickness,
    presence: _paint.presence,
    hoverGlow: _paint.hoverGlow,
    hoverLens: _paint.hoverLens,
    time: _body.time,
    tintColor: _paint.tint,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final GlassMergeHost? merge = _merge;
    if (merge != null && merge.takes(this)) {
      // The GlassMerge draws the glass. Only the content is its own, and goes with its shape.
      _glass.layer = null;
      context.pushLayer(_follow.layer ??= _FollowLayer(this), _paintContent, offset);
      return;
    }
    _follow.layer = null;
    if (_paint.tier == GlassRendererTier.sceneShader) _backdrop?.want(this, _lens.preBlur);
    context.addLayer(_glass.layer ??= _GlassLayer(this));
    _paintContent(context, offset);
  }

  void _paintContent(PaintingContext context, Offset offset) {
    _content.layer = context.pushTransform(
      true,
      offset,
      _contentPlace,
      super.paint,
      oldLayer: _content.layer,
    );
    final Color? focus = _paint.focus;
    if (focus != null) {
      final GlassPose? p = pose;
      final Path path = _lens.path;
      context.canvas.drawPath(
        p == null ? path : path.transform(p.matrix.storage),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = focus,
      );
    }
  }

  // Runs in every frame, also when only something behind the glass has changed or a scroll view
  // has moved it. So the glass always knows where on the screen it is.
  void _compose(ui.SceneBuilder builder, _GlassLayer layer) {
    if (!attached || !hasSize || size.isEmpty || _paint.presence <= 0.004) return;
    final GlassLens lens = _lens;
    final GlassPose? pose = this.pose;
    layer.free();
    // A piece of a group that is faded or filtered has its shadow go with it, so it draws that
    // itself.
    final bool ownShadow = _group == null || _apart(top: _group!._shadows?.parent);
    if (ownShadow && lens.shadowReach > 0 && _paint.tier != GlassRendererTier.accessible) {
      final double scale = _screenScale;
      // Nothing is drawn before the shader is there.
      final List<double> values = <double>[
        ...lens.shadowValues,
        if (pose != null) ...<double>[...lens.tiltedShadowValues(pose), ...pose.matrix.storage],
        scale,
        GlassShadowCache.generation.toDouble(),
        GlassShaderRegistry.isLoaded ? 1 : 0,
      ];
      _shadowPicture.add(builder, values, (Canvas canvas) {
        _drawShadow(canvas, lens, scale, pose);
      });
    }
    bool shaded = false;
    switch (_paint.tier) {
      case GlassRendererTier.impellerShader:
        // The shader would read that picture alone, which starts at another place than the
        // screen, and draw all of it shifted. So a plain blur stands in.
        shaded = !_apart() && _live(builder, layer, lens, pose);
        if (!shaded) _blurred(builder, layer, lens, pose);
      case GlassRendererTier.sceneShader:
        shaded = _fromScene(builder, lens, pose);
        if (!shaded) _blurred(builder, layer, lens, pose);
      case GlassRendererTier.fastFallback:
        _blurred(builder, layer, lens, pose);
      case GlassRendererTier.accessible:
        _picture(builder, (Canvas canvas) => _turned(canvas, pose, () => _drawSolid(canvas, lens)));
    }
    _drawGlow(builder, lens, pose, shaded);
  }

  // The coloured light on the glass, under its content. Nothing at all without a light near.
  void _drawGlow(ui.SceneBuilder builder, GlassLens lens, GlassPose? pose, bool shaded) {
    final List<GlassLit> lamps = lit;
    if (lamps.isEmpty) return;
    final ui.FragmentShader? shader = shaded
        ? _glowShader ??= GlassShaderRegistry.createGlowShader()
        : null;
    if (shader == null) {
      _picture(builder, (Canvas canvas) {
        _turned(canvas, pose, () => glassGlowEdge(canvas, lens.path, lamps, lens.alpha));
      });
      return;
    }
    final double scale = pose == null
        ? _screenScale
        : GlassHomography.of(
            getTransformTo(null).multiplied(pose.matrix),
          ).into(_paint.pixelRatio).scaleAt(lens.center);
    final List<double> values = <double>[
      lens.center.dx,
      lens.center.dy,
      math.min(lens.half.shortestSide, math.max(lens.corner.size, lens.edgeWidth)),
      0,
      lens.half.width,
      lens.half.height,
      lens.corner.size,
      lens.corner.exponent,
      ...glassLampValues(
        lamps,
        edge: lens.edgeWidth,
        pixel: 1 / math.max(scale, 0.01),
        alpha: lens.alpha * glassGlowStrength(lens.tint),
        origin: lens.center,
      ),
    ];
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    _picture(builder, (Canvas canvas) {
      _turned(canvas, pose, () {
        canvas.drawRect(lens.bounds.inflate(1.5), Paint()..shader = shader);
      });
    });
  }

  double get _screenScale => GlassPlacement.of(getTransformTo(null), _paint.pixelRatio).scale;

  static void _turned(Canvas canvas, GlassPose? pose, VoidCallback draw) {
    if (pose == null) return draw();
    canvas
      ..save()
      ..transform(pose.matrix.storage);
    draw();
    canvas.restore();
  }

  static void _picture(ui.SceneBuilder builder, void Function(Canvas) draw) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final ui.Picture picture = recorder.endRecording();
    builder.addPicture(Offset.zero, picture);
    picture.dispose();
  }

  bool _live(ui.SceneBuilder builder, _GlassLayer layer, GlassLens lens, GlassPose? pose) {
    if (!ui.ImageFilter.isShaderFilterSupported) return false;
    final Matrix4 to = getTransformTo(null);
    // Turned, or under a transform with perspective, it takes the other shader.
    final ui.FragmentShader? tilted = pose != null || GlassHomography.perspectiveIn(to)
        ? _tiltShader ??= GlassShaderRegistry.createTiltShader()
        : null;
    final ui.FragmentShader? shader = tilted ?? (_shader ??= GlassShaderRegistry.createShader());
    if (shader == null) return false;
    _Batch? batch = _group?._batchOf(this);
    if (batch != null && !batch.blurred) _drawBlur(builder, layer, batch);
    // The one that draws the blur may have found that this one is cut differently.
    if (batch != null && !batch.glass.contains(this)) batch = null;
    final bool shared = batch != null;
    // A backdrop filter counts fragments in device pixels of the whole screen.
    final List<double> values;
    if (tilted == null) {
      final GlassPlacement screen = GlassPlacement.of(to, _paint.pixelRatio);
      values = lens.uniforms(
        toFragments: screen,
        toPicture: screen,
        picture: const Size(1, 1), // the engine fills this in
        pixel: 1 / math.max(screen.scale, 0.01),
        pictureBlur: lens.preBlur,
        light: _paint.light.direction,
        blurredUnderGlassOnly: shared && lens.preBlur > 0.01,
      );
    } else {
      final GlassHomography screen = GlassHomography.of(
        pose == null ? to : to.multiplied(pose.matrix),
      ).into(_paint.pixelRatio);
      values = lens.tiltUniforms(
        fragmentOf: screen,
        pictureOf: screen,
        picture: const Size(1, 1), // the engine fills this in
        pixel: 1 / math.max(screen.scaleAt(lens.center), 0.01),
        pictureBlur: lens.preBlur,
        light: _paint.light.direction,
        pose: pose,
        blurredUnderGlassOnly: shared && lens.preBlur > 0.01,
      );
    }
    // The blur in front of the shader goes by two of the values.
    final double inner = shared ? 0 : lens.preBlur;
    values.add(inner);
    if (!listEquals(values, _filterValues)) {
      for (int i = 0; i < values.length - 1; i++) {
        shader.setFloat(i, values[i]);
      }
      ui.ImageFilter filter = ui.ImageFilter.shader(shader);
      if (inner > 0.01) {
        filter = ui.ImageFilter.compose(
          outer: filter,
          inner: ui.ImageFilter.blur(sigmaX: inner, sigmaY: inner),
        );
      }
      _filter = filter;
      _filterValues = values;
    }
    layer.keep(
      // The picture ends where the clip does, and the rim looks further than the glass is.
      builder.pushClipRect(
        pose == null
            ? lens.bounds.inflate(lens.reach)
            : MatrixUtils.transformRect(pose.matrix, lens.bounds.inflate(lens.reach)),
      ),
    );
    layer.keep(builder.pushBackdropFilter(_filter!, backdropId: batch?.id));
    builder
      ..pop()
      ..pop();
    return true;
  }

  bool _fromScene(ui.SceneBuilder builder, GlassLens lens, GlassPose? pose) {
    final GlassShot? shot = _backdrop?.shotFor(lens.preBlur);
    final RenderBox? scene = _backdrop?.scene;
    if (shot == null || scene == null) return false;
    final Matrix4 to = getTransformTo(scene);
    final ui.FragmentShader? tilted = pose != null || GlassHomography.perspectiveIn(to)
        ? _tiltShader ??= GlassShaderRegistry.createTiltShader()
        : null;
    final ui.FragmentShader? shader = tilted ?? (_shader ??= GlassShaderRegistry.createShader());
    if (shader == null) return false;
    _backdrop!.check(this, shot);
    final double screen = GlassPlacement.of(getTransformTo(null), _paint.pixelRatio).scale;
    final Size picture = Size(shot.image.width.toDouble(), shot.image.height.toDouble());
    if (tilted == null) {
      lens.upload(
        shader,
        toFragments: GlassPlacement.same,
        toPicture: GlassPlacement.of(to, shot.scale).from(shot.origin * shot.scale),
        picture: picture,
        pixel: 1 / math.max(screen, 0.01),
        pictureBlur: shot.blur,
        light: _paint.light.direction,
      );
    } else {
      // A paint shader counts fragments on the glass, so the canvas turns them.
      final GlassHomography pictureOf = GlassHomography.of(
        pose == null ? to : to.multiplied(pose.matrix),
      ).into(shot.scale, shot.origin * shot.scale);
      final double seen = pose == null
          ? screen
          : GlassHomography.of(
              getTransformTo(null).multiplied(pose.matrix),
            ).into(_paint.pixelRatio).scaleAt(lens.center);
      final List<double> values = lens.tiltUniforms(
        fragmentOf: GlassHomography.move(Offset.zero),
        pictureOf: pictureOf,
        picture: picture,
        pixel: 1 / math.max(seen, 0.01),
        pictureBlur: shot.blur,
        light: _paint.light.direction,
        pose: pose,
      );
      for (int i = 0; i < values.length; i++) {
        shader.setFloat(i, values[i]);
      }
    }
    shader.setImageSampler(0, shot.image, filterQuality: FilterQuality.low);
    _picture(builder, (Canvas canvas) {
      _turned(canvas, pose, () {
        canvas.drawRect(lens.bounds.inflate(1.5), Paint()..shader = shader);
      });
    });
    return true;
  }

  void _blurred(ui.SceneBuilder builder, _GlassLayer layer, GlassLens lens, GlassPose? pose) {
    final double sigma = math.max(lens.blur, 0.01);
    final _Batch? batch = _group?._batchOf(this);
    final Path path = lens.path;
    layer.keep(builder.pushClipPath(pose == null ? path : path.transform(pose.matrix.storage)));
    layer.keep(
      builder.pushBackdropFilter(
        ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        backdropId: batch?.blurId(_step(sigma)),
      ),
    );
    builder
      ..pop()
      ..pop();
    _picture(builder, (Canvas canvas) => _turned(canvas, pose, () => _drawBody(canvas, lens)));
  }

  // The shadow as a stretched picture. Only with Impeller, where running the shader in every
  // frame is what costs.
  GlassShadowParts? _shadowParts(GlassLens lens, double scale) =>
      ui.ImageFilter.isShaderFilterSupported && GlassShaderRegistry.isLoaded
      ? GlassShadowCache.of(lens, scale)
      : null;

  void _drawShadow(Canvas canvas, GlassLens lens, double scale, [GlassPose? pose]) {
    if (lens.shadowReach <= 0 || _paint.tier == GlassRendererTier.accessible) return;
    // The stretched picture cannot slide, so turned glass runs the shader.
    final GlassShadowParts? parts = pose == null ? _shadowParts(lens, scale) : null;
    if (parts != null) {
      (GlassShadowBatch()..add(parts, GlassShadowBatch.same)).draw(canvas);
      return;
    }
    final ui.FragmentShader? shader = _shadow ??= GlassShaderRegistry.createShadowShader();
    if (shader == null) return;
    lens.uploadShadow(shader, pose);
    final double reach = pose == null ? lens.shadowReach : lens.tiltedShadowReach(pose);
    _turned(canvas, pose, () {
      canvas.drawRect(lens.bounds.inflate(reach), Paint()..shader = shader);
    });
  }

  // What the shader does, as far as plain drawing can follow.
  void _drawBody(Canvas canvas, GlassLens lens) {
    final Path path = lens.path;
    final Rect box = lens.bounds;
    Color white(double a) => Color.fromRGBO(255, 255, 255, (a * lens.alpha).clamp(0.0, 1.0));
    if (lens.tint != 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = (lens.tint < 0 ? const Color(0xFF000000) : const Color(0xFFFFFFFF)).withValues(
            alpha: lens.tint.abs().clamp(0.0, 1.0),
          ),
      );
    }
    final List<double> colour = lens.colour;
    if (colour[3] > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.from(
            alpha: 0.82 * colour[3],
            red: colour[0],
            green: colour[1],
            blue: colour[2],
          ),
      );
    }
    if (lens.glow.strength > 0.001) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.radial(
            box.center + lens.glow.at,
            math.max(lens.glow.radius, 1),
            <Color>[white(lens.glow.strength * 0.6), white(0)],
          ),
      );
    }
    final Offset light = _paint.light.direction;
    final Offset reach = Offset(light.dx * box.width / 2, light.dy * box.height / 2);
    final double rim = _paint.spec.rimStrength;
    canvas
      ..save()
      ..clipPath(path)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(_paint.spec.rimWidth, 1 / _paint.pixelRatio) * 2
          ..shader = ui.Gradient.linear(
            box.center + reach,
            box.center - reach,
            <Color>[
              white(rim),
              white(rim * 0.12),
              white(rim * (0.12 + _paint.spec.lightFar) * 0.8),
            ],
            <double>[0, 0.5, 1],
          ),
      )
      ..restore();
  }

  void _drawSolid(Canvas canvas, GlassLens lens) {
    final Path path = lens.path;
    Color shown(Color c) => c.withValues(alpha: c.a * lens.alpha);
    final Color? tint = _paint.tint;
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = shown(
            tint == null ? _paint.solid : glassSolidTint(Color.alphaBlend(tint, _paint.solid)),
          ),
      )
      ..save()
      ..clipPath(path)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _paint.borderWidth * 2
          ..color = shown(_paint.border),
      )
      ..restore();
  }
}

/// Draws its child where something that floats [height] above the face of the glass below it
/// would be seen. Only the layer moves, the child is not painted again.
class RenderGlassDepth extends RenderProxyBox {
  /// Creates the layer.
  RenderGlassDepth(this._height);

  double _height;

  /// How far above the face it floats.
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsCompositedLayerUpdate();
    for (final RenderGlass glass in _glass) {
      glass.body.touch();
    }
  }

  // All glass below it: the nearest with a tilt is the one it floats on.
  final List<RenderGlass> _glass = <RenderGlass>[];

  @override
  bool get isRepaintBoundary => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (RenderObject? up = parent; up != null; up = up.parent) {
      if (up is RenderGlass) {
        _glass.add(up);
        up.body
          ..floating.add(this)
          ..addListener(markNeedsCompositedLayerUpdate);
      }
    }
  }

  @override
  void detach() {
    for (final RenderGlass glass in _glass) {
      glass.body
        ..floating.remove(this)
        ..removeListener(markNeedsCompositedLayerUpdate);
    }
    _glass.clear();
    super.detach();
  }

  /// Where it shows above the face of [glass], in the coordinates of the content, if it is
  /// raised there right now. The outline of the glass does not cut it there.
  Rect? raisedOn(RenderBox face) {
    if (_height <= 0 || !attached || !hasSize) return null;
    final Matrix4 up = transform;
    if (up.isIdentity()) return null;
    return MatrixUtils.transformRect(
      getTransformTo(face).multiplied(up),
      Offset.zero & size,
    ).inflate(3);
  }

  /// Where the child is drawn, from its own place. The same if there is no turned glass.
  Matrix4 get transform {
    for (final RenderGlass glass in _glass) {
      if (glass._paint.tilt == null) continue;
      final RenderBox? face = glass.child;
      final Matrix4? up = glass.pose?.above(_height);
      if (face == null || up == null) break;
      // From the flat glass to the content on it, and from there to here.
      final Matrix4 here = glass._place.multiplied(getTransformTo(face));
      final Matrix4? back = Matrix4.tryInvert(here);
      if (back == null) break;
      return back
        ..multiply(up)
        ..multiply(here);
    }
    return Matrix4.identity();
  }

  @override
  OffsetLayer updateCompositedLayer({required covariant TransformLayer? oldLayer}) =>
      (oldLayer ?? TransformLayer())..transform = transform;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.multiply(this.transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: transform,
        position: position,
        hitTest: (BoxHitTestResult result, Offset position) =>
            super.hitTestChildren(result, position: position),
      );
}

// Moves, scales and fades the content of merged glass as its shape does.
class _FollowLayer extends ContainerLayer {
  _FollowLayer(this.glass);

  final RenderGlass glass;
  final List<ui.EngineLayer> _kept = <ui.EngineLayer>[];

  void _free() {
    for (final ui.EngineLayer layer in _kept) {
      layer.dispose();
    }
    _kept.clear();
  }

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    _free();
    final GlassMergeHost? merge = glass._merge;
    final ({Offset shift, double scale, double opacity})? f = merge?.follow(glass);
    if (f == null || (f.shift == Offset.zero && f.scale == 1 && f.opacity == 1)) {
      addChildrenToScene(builder);
      return;
    }
    RenderObject? host = glass.parent;
    while (host != null && host is! RenderGlassMerge) {
      host = host.parent;
    }
    final GlassPlacement back = host == null
        ? GlassPlacement.same
        : GlassPlacement.of(glass.getTransformTo(host)).inverse;
    final Offset shift = back.at(f.shift) - back.at(Offset.zero);
    final Offset c = glass.size.center(Offset.zero);
    final Matrix4 move = Matrix4.translationValues(c.dx + shift.dx, c.dy + shift.dy, 0)
      ..multiply(Matrix4.diagonal3Values(f.scale, f.scale, 1))
      ..multiply(Matrix4.translationValues(-c.dx, -c.dy, 0));
    _kept.add(builder.pushTransform(move.storage));
    _kept.add(builder.pushOpacity((f.opacity * 255).round()));
    addChildrenToScene(builder);
    builder
      ..pop()
      ..pop();
  }

  @override
  void dispose() {
    _free();
    super.dispose();
  }
}

class _GlassLayer extends Layer {
  _GlassLayer(this.glass);

  final RenderGlass glass;
  final List<ui.EngineLayer> _kept = <ui.EngineLayer>[];

  void keep(ui.EngineLayer layer) => _kept.add(layer);

  void free() {
    for (final ui.EngineLayer layer in _kept) {
      layer.dispose();
    }
    _kept.clear();
  }

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) => glass._compose(builder, this);

  @override
  void dispose() {
    free();
    super.dispose();
  }
}

/// Draws the shadows of a group before its glass, so they darken what lies behind and never
/// another piece of glass.
class RenderGlassGroup extends RenderProxyBox {
  /// Creates the group.
  RenderGlassGroup(this.group);

  /// The pieces of glass below.
  GlassGroup group;
  final LayerHandle<_ShadowLayer> _shadows = LayerHandle<_ShadowLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    context.addLayer((_shadows.layer ??= _ShadowLayer(this))..offset = offset);
    group._shadows = _shadows.layer;
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _shadows.layer = null;
    super.dispose();
  }
}

class _ShadowLayer extends Layer {
  _ShadowLayer(this.render);

  final RenderGlassGroup render;
  Offset offset = Offset.zero;
  final _Kept _kept = _Kept();

  @override
  void dispose() {
    _kept.dispose();
    super.dispose();
  }

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    // It is composed before all glass of the group, so a new frame starts here.
    render.group._newFrame();
    final List<_Thrown> thrown = <_Thrown>[];
    final List<double> values = <double>[
      offset.dx,
      offset.dy,
      GlassShaderRegistry.isLoaded ? 1 : 0, // nothing is drawn before the shader is there
      GlassShadowCache.generation.toDouble(),
    ];
    final Layer? top = parent;
    for (final RenderGlass glass in render.group._members) {
      // Glass that is not painted throws nothing, and glass that is drawn apart draws its own.
      final ({Rect rect, Rect window})? on = glass._onScreen();
      if (on == null || glass._apart(top: top)) continue;
      final GlassLens lens = glass._lens;
      if (lens.shadowReach <= 0 || glass._paint.tier == GlassRendererTier.accessible) continue;
      final Matrix4 place = glass.getTransformTo(render);
      // A list or other clip between the group and the glass cuts its shadow as well.
      Rect? clip;
      final Rect reach = on.rect.inflate(lens.shadowReach * 2);
      if (on.window.intersect(reach) != reach) {
        final Matrix4? back = Matrix4.tryInvert(render.getTransformTo(null));
        if (back != null) clip = MatrixUtils.transformRect(back, on.window.intersect(reach));
      }
      final double scale = glass._screenScale;
      final GlassPose? pose = glass.pose;
      thrown.add((glass: glass, lens: lens, pose: pose, place: place, clip: clip, scale: scale));
      if (pose != null) {
        values.addAll(<double>[...lens.tiltedShadowValues(pose), ...pose.matrix.storage]);
      }
      values
        ..addAll(place.storage)
        ..addAll(lens.shadowValues)
        ..add(scale)
        ..addAll(<double>[clip?.left ?? 0, clip?.top ?? 0, clip?.right ?? 0, clip?.bottom ?? 0]);
    }
    if (thrown.isEmpty) return;
    _kept.add(builder, values, (Canvas canvas) {
      canvas.translate(offset.dx, offset.dy);
      final GlassShadowBatch batch = GlassShadowBatch();
      for (final _Thrown t in thrown) {
        // Those that no clip cuts go out together.
        final GlassShadowParts? parts =
            t.clip == null && t.pose == null && !GlassHomography.perspectiveIn(t.place)
            ? t.glass._shadowParts(t.lens, t.scale)
            : null;
        if (parts != null) {
          batch.add(parts, t.place.storage);
          continue;
        }
        canvas.save();
        if (t.clip != null) canvas.clipRect(t.clip!);
        canvas.transform(t.place.storage);
        t.glass._drawShadow(canvas, t.lens, t.scale, t.pose);
        canvas.restore();
      }
      batch.draw(canvas);
    });
  }
}

typedef _Thrown = ({
  RenderGlass glass,
  GlassLens lens,
  GlassPose? pose,
  Matrix4 place,
  Rect? clip,
  double scale,
});

// A picture that is recorded again only when the values that it is drawn from have changed.
class _Kept {
  ui.Picture? _picture;
  List<double>? _values;

  void add(ui.SceneBuilder builder, List<double> values, void Function(Canvas) draw) {
    if (_picture == null || !listEquals(values, _values)) {
      _picture?.dispose();
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      draw(Canvas(recorder));
      _picture = recorder.endRecording();
      _values = values;
    }
    builder.addPicture(Offset.zero, _picture!);
  }

  void dispose() {
    _picture?.dispose();
    _picture = null;
  }
}

/// The colour of text and icons on glass with this [tint].
Color glassInk(Color tint) =>
    tint.computeLuminance() < 0.32 ? const Color(0xFFFFFFFF) : const Color(0xFF000000);

/// A [tint] as a solid surface: darkened or lightened until its ink reads well on it.
Color glassSolidTint(Color tint) {
  final Color ink = glassInk(tint);
  final Color away = ink == const Color(0xFFFFFFFF)
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  Color solid = tint.withValues(alpha: 1);
  for (int i = 0; i < 12; i++) {
    final double a = solid.computeLuminance() + 0.05;
    final double b = ink.computeLuminance() + 0.05;
    if ((a > b ? a / b : b / a) >= 4.5) break;
    solid = Color.lerp(solid, away, 0.1)!;
  }
  return solid;
}
