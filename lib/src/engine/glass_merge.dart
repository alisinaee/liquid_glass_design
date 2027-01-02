import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../geometry/superellipse.dart';
import '../motion/glass_body.dart';
import '../tokens/apple_theme.dart';
import 'glass_glow.dart';
import 'glass_homography.dart';
import 'glass_layer_group.dart';
import 'glass_lens.dart';
import 'glass_light.dart';
import 'glass_merge_model.dart';
import 'glass_optical_spec.dart';
import 'glass_render.dart';
import 'glass_renderer_tier.dart';
import 'glass_scene.dart';
import 'glass_shader_registry.dart';

/// Lets the pieces of glass below flow into one shape when they come closer than [spacing],
/// the counterpart of SwiftUI's `GlassEffectContainer`.
///
/// The merged glass has one rim, one lens and one shadow. A `GlassSurface` that appears in it
/// grows out of its neighbour, one that goes melts into it, and one that jumps elsewhere
/// flows there: see `GlassSurface.glassId` and [GlassTransition]. Surfaces with the same
/// `GlassSurface.glassUnion` are one shape even at rest.
///
/// ```dart
/// GlassMerge(
///   spacing: 24,
///   child: Row(children: [
///     GlassSurface(child: first),
///     const SizedBox(width: 12),
///     GlassSurface(child: second),
///   ]),
/// )
/// ```
///
/// All of it has the look of [spec]; the looks of the surfaces in it do not count, their tint
/// does. Up to 12 pieces merge, further ones stay on their own. Turned pieces merge by the box
/// around them, and waves and the magnifier under the pointer are left out. A scroll view
/// belongs around it, not inside it. Without a glass shader, as with high contrast or on the
/// web without a `GlassScene`, every piece is drawn on its own.
class GlassMerge extends StatefulWidget {
  /// Creates a [GlassMerge].
  const GlassMerge({
    super.key,
    this.spacing = 20,
    this.spec,
    this.tint,
    this.thickness,
    this.tierPolicy,
    required this.child,
  }) : assert(spacing >= 0);

  /// Glass that is closer than this flows together.
  final double spacing;

  /// The look of the merged glass. Defaults to the theme's.
  final GlassOpticalSpec? spec;

  /// The colour of pieces that have no `GlassSurface.tint` of their own.
  final Color? tint;

  /// The size in logical pixels that its thickness goes by, see `GlassSurface.thickness`. The
  /// mean of the shorter sides of its pieces if `null`.
  final double? thickness;

  /// How it picks its renderer.
  final GlassTierPolicy? tierPolicy;

  /// The widgets with the glass.
  final Widget child;

  @override
  State<GlassMerge> createState() => _GlassMergeState();
}

/// What the pieces of glass of one `GlassMerge` share. Internal.
class GlassMergeHost {
  /// How many shapes the shader draws in one pass.
  static const int most = 12;

  final Set<RenderGlass> _members = <RenderGlass>{};

  /// How the shapes move.
  final GlassMergeModel model = GlassMergeModel();

  RenderGlassMerge? _render;
  VoidCallback? _wake;
  bool _active = false;
  final Map<RenderGlass, Object> _keys = <RenderGlass, Object>{};

  /// A piece of glass came.
  void add(RenderGlass glass) => _members.add(glass);

  /// A piece of glass left.
  void remove(RenderGlass glass) {
    _members.remove(glass);
    _keys.remove(glass);
    _render?.markNeedsPaint();
  }

  /// Whether [glass] is drawn as a part of the merged glass, and not by itself.
  bool takes(RenderGlass glass) {
    if (!_active ||
        glass.tier == GlassRendererTier.fastFallback ||
        glass.tier == GlassRendererTier.accessible) {
      return false;
    }
    int n = 0;
    for (final RenderGlass m in _members) {
      if (identical(m, glass)) return n < most;
      n++;
    }
    return false;
  }

  /// How the content of [glass] has to be moved to stay on its shape.
  ({Offset shift, double scale, double opacity})? follow(RenderGlass glass) {
    final Object? key = _keys[glass];
    if (key == null) return null;
    final ({Offset shift, double scale, double opacity})? f = model.follow(key);
    // The pieces of a union keep their sizes.
    return f == null || key is! _Union ? f : (shift: f.shift, scale: 1, opacity: f.opacity);
  }

  set _turnedOn(bool on) {
    if (on == _active) return;
    _active = on;
    model.clear();
    for (final RenderGlass glass in _members) {
      glass.markNeedsPaint();
    }
  }
}

@immutable
class _Union {
  const _Union(this.id);

  final Object id;

  @override
  bool operator ==(Object other) => other is _Union && other.id == id;

  @override
  int get hashCode => Object.hash(_Union, id);
}

/// Where the pieces of glass below a `GlassMerge` find it. Internal.
class GlassMergeScope extends InheritedWidget {
  /// Creates the scope. With `null` the glass below merges with nothing.
  const GlassMergeScope({super.key, required this.host, required super.child});

  /// The merged glass to join.
  final GlassMergeHost? host;

  /// The merged glass around [context].
  static GlassMergeHost? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassMergeScope>()?.host;

  @override
  bool updateShouldNotify(GlassMergeScope old) => old.host != host;
}

class _GlassMergeState extends State<GlassMerge> with SingleTickerProviderStateMixin {
  final GlassMergeHost _host = GlassMergeHost();
  final GlassLight _ownLight = GlassLight();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration now) {
      _host.model.step(((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05));
      _last = now;
      _host._render?.markNeedsPaint();
      if (_host.model.isSettled) _ticker.stop();
    });
    _host._wake = () {
      if (_ticker.isActive) return;
      _last = Duration.zero;
      _ticker.start();
    };
  }

  @override
  void dispose() {
    _host._wake = null;
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData? theme = AppleTheme.maybeOf(context);
    final GlassLayerGroupData? group = GlassLayerGroup.maybeOf(context);
    final GlassBackdrop? scene = GlassScene.maybeOf(context);
    final GlassGlowField? field = GlassGlowScope.maybeOf(context);
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final GlassOpticalSpec spec = widget.spec ?? theme?.glass ?? GlassOpticalSpec.resWebDefault;
    final GlassTierPolicy policy =
        widget.tierPolicy ?? group?.tierPolicy ?? theme?.tierPolicy ?? const GlassTierPolicy();
    final bool calm = media?.disableAnimations ?? false;
    if (!_asked && !GlassShaderRegistry.isLoaded && !GlassShaderRegistry.hasFailed) {
      _asked = true;
      unawaited(
        GlassShaderRegistry.load().then((ui.FragmentProgram? program) {
          if (mounted && program != null) setState(() {});
        }),
      );
    }
    final bool live = ui.ImageFilter.isShaderFilterSupported;
    GlassRendererTier tier = policy.resolve(
      impellerAvailable: live,
      sceneAvailable: scene != null,
      shaderLoaded: GlassShaderRegistry.isLoaded,
      highContrast: media?.highContrast ?? false,
      reduceMotion: calm,
      reduceTransparency: false,
    );
    if (tier == GlassRendererTier.impellerShader && !live) {
      tier = GlassRendererTier.sceneShader;
    }
    if (tier == GlassRendererTier.sceneShader && scene == null) {
      tier = GlassRendererTier.fastFallback;
    }
    if (_ownLight.angleDegrees != spec.lightAngleDegrees) {
      _ownLight
        ..angleDegrees = spec.lightAngleDegrees
        ..step(10);
    }
    _host.model.spacing = widget.spacing;
    return GlassMergeScope(
      host: _host,
      child: _Merge(
        host: _host,
        settings: _Settings(
          spec: spec,
          tier: GlassShaderRegistry.isLoaded ? tier : GlassRendererTier.fastFallback,
          spacing: widget.spacing,
          tint: widget.tint,
          thickness: widget.thickness,
          calm: calm,
          pixelRatio: media?.devicePixelRatio ?? 1,
          light: group?.light ?? _ownLight,
          scene: scene,
          glow: field,
        ),
        child: widget.child,
      ),
    );
  }
}

@immutable
class _Settings {
  const _Settings({
    required this.spec,
    required this.tier,
    required this.spacing,
    required this.tint,
    required this.thickness,
    required this.calm,
    required this.pixelRatio,
    required this.light,
    required this.scene,
    required this.glow,
  });

  final GlassOpticalSpec spec;
  final GlassRendererTier tier;
  final double spacing;
  final Color? tint;
  final double? thickness;
  final bool calm;
  final double pixelRatio;
  final GlassLight light;
  final GlassBackdrop? scene;
  final GlassGlowField? glow;

  bool get merges =>
      tier == GlassRendererTier.impellerShader || tier == GlassRendererTier.sceneShader;
}

class _Merge extends SingleChildRenderObjectWidget {
  const _Merge({required this.host, required this.settings, required super.child});

  final GlassMergeHost host;
  final _Settings settings;

  @override
  RenderGlassMerge createRenderObject(BuildContext context) => RenderGlassMerge._(host, settings);

  @override
  void updateRenderObject(BuildContext context, RenderGlassMerge renderObject) =>
      renderObject._update(settings);
}

/// Draws the merged glass below its child, from where the pieces in it are.
class RenderGlassMerge extends RenderProxyBox {
  RenderGlassMerge._(this.host, this._settings) {
    host
      .._render = this
      .._turnedOn = _settings.merges;
  }

  /// What the pieces share.
  final GlassMergeHost host;

  _Settings _settings;
  final LayerHandle<_MergeLayer> _layer = LayerHandle<_MergeLayer>();
  final GlassBody _still = GlassBody();
  ui.FragmentShader? _shader;
  ui.FragmentShader? _shadow;
  ui.FragmentShader? _glowShader;
  ui.ImageFilter? _filter;
  List<double>? _filterValues;

  /// The shapes that were drawn last.
  @visibleForTesting
  List<GlassBlob> drawn = const <GlassBlob>[];

  void _update(_Settings settings) {
    if (_settings.scene != settings.scene) _settings.scene?.forget(this);
    _settings = settings;
    host._turnedOn = settings.merges;
    markNeedsPaint();
  }

  @override
  void detach() {
    _settings.scene?.forget(this);
    super.detach();
  }

  @override
  void dispose() {
    _layer.layer = null;
    _shader?.dispose();
    _shadow?.dispose();
    _glowShader?.dispose();
    _still.dispose();
    super.dispose();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get alwaysNeedsCompositing => true;

  GlassLens _lens(double thickness) => GlassLens(
    spec: _settings.spec,
    size: Size.square(thickness),
    body: _still,
    radius: 0,
    cornerExponent: 5,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_settings.tier == GlassRendererTier.sceneShader) {
      _settings.scene?.want(this, _lens(100).preBlur);
    }
    context.addLayer(_layer.layer ??= _MergeLayer(this));
    super.paint(context, offset);
  }

  // What is there now, and the strongest light of a pointer on it.
  ({Offset at, double radius, double strength}) _gather() {
    final Map<Object, GlassMergeShape> shapes = <Object, GlassMergeShape>{};
    ({Offset at, double radius, double strength}) glow = (at: Offset.zero, radius: 1, strength: 0);
    host._keys.clear();
    for (final RenderGlass glass in host._members) {
      if (!host.takes(glass)) continue;
      final ({Rect rect, double scale, Offset at, double radius, double strength})? on = glass
          .mergeShape(this);
      if (on == null) continue;
      final Object? union = glass.glassUnion;
      final Object key = union != null ? _Union(union) : glass.glassId ?? glass;
      host._keys[glass] = key;
      final GlassMergeShape? with_ = shapes[key];
      shapes[key] = GlassMergeShape(
        rect: with_ == null ? on.rect : with_.rect.expandToInclude(on.rect),
        radius: with_?.radius ?? glass.mergeRadius * on.scale,
        cornerExponent: glass.mergeExponent,
        presence: math.max(with_?.presence ?? 0, glass.mergePresence),
        tint: with_?.tint ?? glass.tint ?? _settings.tint,
        transition: glass.glassTransition,
      );
      if (on.strength > glow.strength) {
        glow = (at: on.at, radius: on.radius, strength: on.strength);
      }
    }
    host.model.sync(shapes, calm: _settings.calm);
    if (!host.model.isSettled) host._wake?.call();
    return glow;
  }

  void _compose(ui.SceneBuilder builder, _MergeLayer layer) {
    layer.free();
    if (!attached || !_settings.merges) return;
    final ({Offset at, double radius, double strength}) glow = _gather();
    final List<GlassBlob> blobs = drawn = <GlassBlob>[
      for (final GlassBlob b in host.model.blobs)
        if (b.alpha > 0.004 && !b.rect.isEmpty) b,
    ].take(GlassMergeHost.most).toList();
    if (blobs.isEmpty) return;

    double thick = 0;
    double weight = 0;
    Rect bounds = blobs.first.rect;
    for (final GlassBlob b in blobs) {
      thick += b.rect.shortestSide * b.alpha;
      weight += b.alpha;
      bounds = bounds.expandToInclude(b.rect);
    }
    // Shapes reach for each other, and may get a little fatter than their boxes.
    bounds = bounds.inflate(_settings.spacing / 2 + 2);
    final GlassLens lens = _lens(_settings.thickness ?? thick / weight);
    final List<double> shapes = _pack(blobs, lens);

    // Faded or filtered from outside, and before the first picture of a scene, there is only a
    // plain blur of the shapes, with a shadow that has the same outline as that.
    final bool shaded = switch (_settings.tier) {
      GlassRendererTier.impellerShader => !_apart() && ui.ImageFilter.isShaderFilterSupported,
      _ => _settings.scene?.shotFor(lens.preBlur) != null && _settings.scene?.scene != null,
    };
    if (shaded && (_shader ??= GlassShaderRegistry.createMergedShader()) != null) {
      _drawShadow(builder, lens, shapes, bounds);
      _settings.tier == GlassRendererTier.impellerShader
          ? _live(builder, layer, lens, shapes, bounds, glow)
          : _fromScene(builder, lens, shapes, bounds, glow);
      _drawGlow(builder, lens, shapes, bounds, blobs, true);
    } else {
      _blurred(builder, layer, lens, blobs);
      _drawGlow(builder, lens, shapes, bounds, blobs, false);
    }
  }

  // The coloured light on the merged glass: one lit rim along the joined outline.
  void _drawGlow(
    ui.SceneBuilder builder,
    GlassLens lens,
    List<double> shapes,
    Rect bounds,
    List<GlassBlob> blobs,
    bool shaded,
  ) {
    final GlassGlowField? field = _settings.glow;
    if (field == null || field.sources.isEmpty) return;
    final Matrix4 to = getTransformTo(null);
    final List<GlassLit> lamps = glassLit(
      field.lamps(),
      toLocal: GlassHomography.of(to).inverse.at,
      shapes: <Rect>[for (final GlassBlob b in blobs) b.rect],
    );
    if (lamps.isEmpty) return;
    final ui.FragmentShader? shader = shaded
        ? _glowShader ??= GlassShaderRegistry.createMergedGlowShader()
        : null;
    if (shader == null) {
      _picture(builder, (Canvas canvas) => glassGlowEdge(canvas, _joined(blobs), lamps, 1));
      return;
    }
    final double screen = GlassPlacement.of(to, _settings.pixelRatio).scale;
    final List<double> values = <double>[
      ...glassLampValues(
        lamps,
        edge: lens.edgeWidth,
        pixel: 1 / math.max(screen, 0.01),
        alpha: glassGlowStrength(lens.tint),
      ),
      ...shapes,
    ];
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    _picture(
      builder,
      (Canvas canvas) => canvas.drawRect(bounds.inflate(1.5), Paint()..shader = shader),
    );
  }

  static Path _joined(List<GlassBlob> blobs) {
    Path path = Path();
    for (final GlassBlob b in blobs) {
      path = Path.combine(
        PathOperation.union,
        path,
        SuperellipsePath.build(b.rect, radius: b.radius, cornerExponent: b.exponent),
      );
    }
    return path;
  }

  // `uMerge`, `uShape`, `uForm` and `uColours` of the shaders.
  List<double> _pack(List<GlassBlob> blobs, GlassLens lens) {
    const int most = GlassMergeHost.most;
    final List<double> values = List<double>.filled(4 + most * 12, 0);
    values[0] = blobs.length.toDouble();
    values[1] = math.max(2 * _settings.spacing, 0.01);
    values[2] = lens.edgeWidth;
    for (int i = 0; i < blobs.length; i++) {
      final GlassBlob b = blobs[i];
      final ({double size, double exponent}) corner = SuperellipsePath.corner(
        b.radius,
        b.exponent,
        b.rect.shortestSide / 2,
      );
      values
        ..setAll(4 + i * 4, <double>[
          b.rect.center.dx,
          b.rect.center.dy,
          b.rect.width / 2,
          b.rect.height / 2,
        ])
        ..setAll(4 + most * 4 + i * 4, <double>[corner.size, corner.exponent, b.alpha, 0]);
      final Color? tint = b.tint;
      if (tint != null) {
        values.setAll(4 + most * 8 + i * 4, <double>[tint.r, tint.g, tint.b, tint.a]);
      }
    }
    return values;
  }

  void _drawShadow(ui.SceneBuilder builder, GlassLens lens, List<double> shapes, Rect bounds) {
    if (lens.shadowReach <= 0) return;
    final ui.FragmentShader? shader = _shadow ??= GlassShaderRegistry.createMergedShadowShader();
    if (shader == null) return;
    final List<double> values = <double>[...lens.shadowValues.sublist(6), ...shapes];
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    _picture(
      builder,
      (Canvas canvas) =>
          canvas.drawRect(bounds.inflate(lens.shadowReach), Paint()..shader = shader),
    );
  }

  static void _picture(ui.SceneBuilder builder, void Function(Canvas) draw) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final ui.Picture picture = recorder.endRecording();
    builder.addPicture(Offset.zero, picture);
    picture.dispose();
  }

  List<double> _uniforms(
    GlassLens lens,
    GlassPlacement toFragments,
    GlassPlacement toPicture,
    Size picture,
    double pictureBlur,
    ({Offset at, double radius, double strength}) glow,
  ) {
    final double screen = GlassPlacement.of(getTransformTo(null), _settings.pixelRatio).scale;
    return lens.mergedUniforms(
      toFragments: toFragments,
      toPicture: toPicture,
      picture: picture,
      pixel: 1 / math.max(screen, 0.01),
      pictureBlur: pictureBlur,
      light: _settings.light.direction,
      glow: glow,
    );
  }

  void _live(
    ui.SceneBuilder builder,
    _MergeLayer layer,
    GlassLens lens,
    List<double> shapes,
    Rect bounds,
    ({Offset at, double radius, double strength}) glow,
  ) {
    final ui.FragmentShader shader = _shader!;
    // A backdrop filter counts fragments in device pixels of the whole screen.
    final GlassPlacement screen = GlassPlacement.of(getTransformTo(null), _settings.pixelRatio);
    final double inner = lens.preBlur;
    final List<double> values = <double>[
      ..._uniforms(lens, screen, screen, const Size(1, 1), inner, glow),
      ...shapes,
      inner,
    ];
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
    layer.keep(builder.pushClipRect(bounds.inflate(lens.reach)));
    layer.keep(builder.pushBackdropFilter(_filter!));
    builder
      ..pop()
      ..pop();
  }

  void _fromScene(
    ui.SceneBuilder builder,
    GlassLens lens,
    List<double> shapes,
    Rect bounds,
    ({Offset at, double radius, double strength}) glow,
  ) {
    final GlassShot shot = _settings.scene!.shotFor(lens.preBlur)!;
    final RenderBox scene = _settings.scene!.scene!;
    final ui.FragmentShader shader = _shader!;
    final List<double> values = <double>[
      ..._uniforms(
        lens,
        GlassPlacement.same,
        GlassPlacement.of(getTransformTo(scene), shot.scale).from(shot.origin * shot.scale),
        Size(shot.image.width.toDouble(), shot.image.height.toDouble()),
        shot.blur,
        glow,
      ),
      ...shapes,
    ];
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    shader.setImageSampler(0, shot.image, filterQuality: FilterQuality.low);
    _picture(
      builder,
      (Canvas canvas) => canvas.drawRect(bounds.inflate(1.5), Paint()..shader = shader),
    );
  }

  // The shapes as a plain blur.
  void _blurred(ui.SceneBuilder builder, _MergeLayer layer, GlassLens lens, List<GlassBlob> blobs) {
    final Path path = _joined(blobs);
    if (lens.shadowReach > 0) {
      final [double drop, double soft, double strength, double contact] = lens.shadowValues.sublist(
        6,
      );
      Paint shade(double alpha, double sigma) => Paint()
        ..color = const Color(0xFF000000).withValues(alpha: alpha.clamp(0.0, 1.0))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);
      _picture(builder, (Canvas canvas) {
        canvas
          // Nothing under the glass itself.
          ..clipPath(
            Path.combine(
              PathOperation.difference,
              Path()..addRect(path.getBounds().inflate(lens.shadowReach)),
              path,
            ),
          )
          ..drawPath(path.shift(Offset(0, drop)), shade(strength, soft / 2))
          ..drawPath(path, shade(contact, 1.5));
      });
    }
    final double sigma = math.max(lens.blur, 0.01);
    layer.keep(builder.pushClipPath(path));
    layer.keep(builder.pushBackdropFilter(ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)));
    builder
      ..pop()
      ..pop();
    final double tint = lens.tint;
    _picture(builder, (Canvas canvas) {
      canvas.drawPath(
        path,
        Paint()
          ..color = (tint < 0 ? const Color(0xFF000000) : const Color(0xFFFFFFFF)).withValues(
            alpha: tint.abs().clamp(0.0, 1.0),
          ),
      );
    });
  }

  // Whether it is drawn into a picture of its own: faded, filtered or masked from outside.
  bool _apart() {
    for (Layer? l = _layer.layer?.parent; l != null; l = l.parent) {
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
}

class _MergeLayer extends Layer {
  _MergeLayer(this.render);

  final RenderGlassMerge render;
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
  void addToScene(ui.SceneBuilder builder) => render._compose(builder, this);

  @override
  void dispose() {
    free();
    super.dispose();
  }
}
