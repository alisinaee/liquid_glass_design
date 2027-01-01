import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../motion/glass_body.dart';
import 'glass_lens.dart';
import 'glass_light.dart';
import 'glass_optical_spec.dart';
import 'glass_renderer_tier.dart';
import 'glass_scene.dart';
import 'glass_shader_registry.dart';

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
  });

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

/// The pieces of glass below one `GlassLayerGroup`. Their shadows are drawn before all of them.
class GlassGroup {
  final Set<RenderGlass> _members = <RenderGlass>{};
}

/// Draws a piece of glass and its child, both where the springs of its body are.
class RenderGlass extends RenderProxyBox {
  /// Creates the glass.
  RenderGlass(this._paint, this._body, this._backdrop, this._group);

  GlassPaint _paint;
  GlassBody _body;
  GlassBackdrop? _backdrop;
  GlassGroup? _group;
  ui.FragmentShader? _shader;
  ui.FragmentShader? _shadow;
  final LayerHandle<_GlassLayer> _glass = LayerHandle<_GlassLayer>();
  final LayerHandle<TransformLayer> _content = LayerHandle<TransformLayer>();

  /// How it is drawn right now.
  GlassRendererTier get tier => _paint.tier;

  /// Takes over new settings.
  void update(GlassPaint paint, GlassBody body, GlassBackdrop? backdrop, GlassGroup? group) {
    if (attached) _leave();
    _paint = paint;
    _body = body;
    _backdrop = backdrop;
    _group = group;
    if (attached) _join();
    markNeedsPaint();
  }

  void _join() {
    _body.addListener(markNeedsPaint);
    _group?._members.add(this);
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
    super.detach();
  }

  @override
  void dispose() {
    _glass.layer = null;
    _content.layer = null;
    _shader?.dispose();
    _shadow?.dispose();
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
  void applyPaintTransform(RenderObject child, Matrix4 transform) => transform.multiply(_place);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _place,
        position: position,
        hitTest: (BoxHitTestResult result, Offset position) =>
            super.hitTestChildren(result, position: position),
      );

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
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    if (_paint.tier == GlassRendererTier.sceneShader) _backdrop?.want(this, _lens.preBlur);
    context.addLayer(_glass.layer ??= _GlassLayer(this));
    _content.layer = context.pushTransform(
      true,
      offset,
      _place,
      super.paint,
      oldLayer: _content.layer,
    );
    final Color? focus = _paint.focus;
    if (focus != null) {
      context.canvas.drawPath(
        _lens.path,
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
    if (_group == null) _picture(builder, (Canvas canvas) => _drawShadow(canvas, lens));
    switch (_paint.tier) {
      case GlassRendererTier.impellerShader:
        if (!_live(builder, layer, lens)) _blurred(builder, layer, lens);
      case GlassRendererTier.sceneShader:
        if (!_fromScene(builder, lens)) _blurred(builder, layer, lens);
      case GlassRendererTier.fastFallback:
        _blurred(builder, layer, lens);
      case GlassRendererTier.accessible:
        _picture(builder, (Canvas canvas) => _drawSolid(canvas, lens));
    }
  }

  static void _picture(ui.SceneBuilder builder, void Function(Canvas) draw) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final ui.Picture picture = recorder.endRecording();
    builder.addPicture(Offset.zero, picture);
    picture.dispose();
  }

  bool _live(ui.SceneBuilder builder, _GlassLayer layer, GlassLens lens) {
    if (!ui.ImageFilter.isShaderFilterSupported) return false;
    final ui.FragmentShader? shader = _shader ??= GlassShaderRegistry.createShader();
    if (shader == null) return false;
    // A backdrop filter counts fragments in device pixels of the whole screen.
    final GlassPlacement screen = GlassPlacement.of(getTransformTo(null), _paint.pixelRatio);
    lens.upload(
      shader,
      toFragments: screen,
      toPicture: screen,
      picture: const Size(1, 1), // the engine fills this in
      pixel: 1 / math.max(screen.scale, 0.01),
      pictureBlur: lens.preBlur,
      light: _paint.light.direction,
    );
    ui.ImageFilter filter = ui.ImageFilter.shader(shader);
    if (lens.preBlur > 0.01) {
      filter = ui.ImageFilter.compose(
        outer: filter,
        inner: ui.ImageFilter.blur(sigmaX: lens.preBlur, sigmaY: lens.preBlur),
      );
    }
    layer.keep(
      // The picture ends where the clip does, and the rim looks further than the glass is.
      builder.pushClipRect(lens.bounds.inflate(lens.reach)),
      builder.pushBackdropFilter(filter),
    );
    builder
      ..pop()
      ..pop();
    return true;
  }

  bool _fromScene(ui.SceneBuilder builder, GlassLens lens) {
    final GlassShot? shot = _backdrop?.shotFor(lens.preBlur);
    final RenderBox? scene = _backdrop?.scene;
    final ui.FragmentShader? shader = _shader ??= GlassShaderRegistry.createShader();
    if (shot == null || scene == null || shader == null) return false;
    final double screen = GlassPlacement.of(getTransformTo(null), _paint.pixelRatio).scale;
    lens.upload(
      shader,
      toFragments: GlassPlacement.same,
      toPicture: GlassPlacement.of(getTransformTo(scene), shot.scale),
      picture: Size(shot.image.width.toDouble(), shot.image.height.toDouble()),
      pixel: 1 / math.max(screen, 0.01),
      pictureBlur: shot.blur,
      light: _paint.light.direction,
    );
    shader.setImageSampler(0, shot.image, filterQuality: FilterQuality.low);
    _picture(
      builder,
      (Canvas canvas) => canvas.drawRect(lens.bounds.inflate(1.5), Paint()..shader = shader),
    );
    return true;
  }

  void _blurred(ui.SceneBuilder builder, _GlassLayer layer, GlassLens lens) {
    final double sigma = math.max(lens.blur, 0.01);
    layer.keep(
      builder.pushClipPath(lens.path),
      builder.pushBackdropFilter(ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)),
    );
    builder
      ..pop()
      ..pop();
    _picture(builder, (Canvas canvas) => _drawBody(canvas, lens));
  }

  void _drawShadow(Canvas canvas, GlassLens lens) {
    if (lens.shadowReach <= 0 || _paint.tier == GlassRendererTier.accessible) return;
    final ui.FragmentShader? shader = _shadow ??= GlassShaderRegistry.createShadowShader();
    if (shader == null) return;
    lens.uploadShadow(shader);
    canvas.drawRect(lens.bounds.inflate(lens.shadowReach), Paint()..shader = shader);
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
    canvas
      ..drawPath(path, Paint()..color = shown(_paint.solid))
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

class _GlassLayer extends Layer {
  _GlassLayer(this.glass);

  final RenderGlass glass;
  final List<ui.EngineLayer> _kept = <ui.EngineLayer>[];

  void keep(ui.EngineLayer clip, ui.EngineLayer filter) {
    _free();
    _kept
      ..add(clip)
      ..add(filter);
  }

  void _free() {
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
    _free();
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

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    RenderGlass._picture(builder, (Canvas canvas) {
      canvas.translate(offset.dx, offset.dy);
      for (final RenderGlass glass in render.group._members) {
        if (!glass.hasSize || glass.size.isEmpty || glass._paint.presence <= 0.004) continue;
        canvas
          ..save()
          ..transform(glass.getTransformTo(render).storage);
        glass._drawShadow(canvas, glass._lens);
        canvas.restore();
      }
    });
  }
}
