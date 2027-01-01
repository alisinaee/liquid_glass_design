import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A picture of what lies behind the glass, blurred a little already.
@immutable
class GlassShot {
  /// Creates a picture that is [scale] times as big as the scene in logical pixels.
  const GlassShot(this.image, this.scale, this.blur);

  /// The picture.
  final ui.Image image;

  /// Picture pixels per logical pixel.
  final double scale;

  /// The blur it has, in logical pixels.
  final double blur;
}

/// Takes the pictures of a [GlassScene] that the glass in it asks for.
class GlassBackdrop {
  static const List<double> _steps = <double>[
    0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 5, 6, 8, 10, 12, 16, 20, 26, 32, //
  ];

  final Map<Object, double> _wants = <Object, double>{};
  final Map<double, GlassShot> _shots = <double, GlassShot>{};
  _CaptureLayer? _layer;

  /// What the pictures show.
  RenderBox? scene;

  static double _step(double blur) =>
      _steps.lastWhere((double s) => s <= blur + 1e-3, orElse: () => 0);

  /// Asks for a picture with at most this much [blur] for [glass], from this frame on.
  void want(Object glass, double blur) {
    final double step = _step(blur);
    _wants[glass] = step;
    if (!_shots.containsKey(step)) _layer?.retake();
  }

  /// [glass] is gone.
  void forget(Object glass) => _wants.remove(glass);

  /// The picture that was asked for with [want].
  GlassShot? shotFor(double blur) => _shots[_step(blur)];

  void _take(_CaptureLayer layer) {
    final List<GlassShot> old = _shots.values.toList();
    _shots.clear();
    if (!layer.area.isEmpty) {
      for (final double blur in _wants.values.toSet()) {
        _shots[blur] = layer.shoot(blur);
      }
    }
    for (final GlassShot shot in old) {
      shot.image.dispose();
    }
  }

  /// Frees the pictures.
  void dispose() {
    for (final GlassShot shot in _shots.values) {
      shot.image.dispose();
    }
    _shots.clear();
    _wants.clear();
  }
}

class _CaptureLayer extends OffsetLayer {
  GlassBackdrop? backdrop;
  Size area = Size.zero;
  double pixelRatio = 1;

  void retake() => markNeedsAddToScene();

  // A blurred picture has no fine detail, so it can be small.
  GlassShot shoot(double blur) {
    final double scale = (2 / math.max(blur, 0.5)).clamp(0.35, math.max(pixelRatio, 0.35));
    final ui.SceneBuilder builder = ui.SceneBuilder();
    final List<ui.EngineLayer> used = <ui.EngineLayer>[
      builder.pushTransform(Matrix4.diagonal3Values(scale, scale, 1).storage),
      if (blur > 0)
        builder.pushImageFilter(
          ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: ui.TileMode.clamp),
        ),
    ];
    addChildrenToScene(builder);
    for (int i = 0; i < used.length; i++) {
      builder.pop();
    }
    final ui.Scene scene = builder.build();
    final ui.Image image = scene.toImageSync(
      math.max(1, (area.width * scale).ceil()),
      math.max(1, (area.height * scale).ceil()),
    );
    scene.dispose();
    for (final ui.EngineLayer layer in used) {
      layer.dispose();
    }
    return GlassShot(image, scale, blur);
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    backdrop?._take(this);
    super.addToScene(builder);
  }
}

class _RenderCapture extends RenderProxyBox {
  _RenderCapture(this._backdrop, this._pixelRatio);

  GlassBackdrop _backdrop;
  double _pixelRatio;

  void update(GlassBackdrop backdrop, double pixelRatio) {
    if (backdrop == _backdrop && pixelRatio == _pixelRatio) return;
    _backdrop = backdrop;
    _pixelRatio = pixelRatio;
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  OffsetLayer updateCompositedLayer({required covariant OffsetLayer? oldLayer}) {
    final _CaptureLayer layer = oldLayer is _CaptureLayer ? oldLayer : _CaptureLayer();
    _backdrop
      .._layer = layer
      ..scene = this;
    return layer
      ..backdrop = _backdrop
      ..area = size
      ..pixelRatio = _pixelRatio;
  }

  @override
  void detach() {
    if (_backdrop.scene == this) {
      _backdrop
        .._layer = null
        ..scene = null;
    }
    super.detach();
  }
}

class _Capture extends SingleChildRenderObjectWidget {
  const _Capture(this.backdrop, {required super.child});

  final GlassBackdrop backdrop;

  @override
  _RenderCapture createRenderObject(BuildContext context) =>
      _RenderCapture(backdrop, MediaQuery.maybeDevicePixelRatioOf(context) ?? 1);

  @override
  void updateRenderObject(BuildContext context, covariant RenderProxyBox renderObject) =>
      (renderObject as _RenderCapture)
          .update(backdrop, MediaQuery.maybeDevicePixelRatioOf(context) ?? 1);
}

/// Lets glass bend light where Flutter cannot read the screen: on the web and with Skia.
///
/// Put what lies behind the glass into [background], and everything with glass into [child]:
///
/// ```dart
/// GlassScene(
///   background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
///   child: Center(child: GlassSurface(child: Text('Hello'))),
/// )
/// ```
///
/// The glass sees [background] only, also while it moves, and not what [child] draws between the
/// two. With Impeller the glass reads the live screen instead, and this widget costs nothing.
class GlassScene extends StatefulWidget {
  /// Creates a scene for the glass in [child].
  const GlassScene({super.key, required this.background, required this.child});

  /// What the glass looks at. Fills the scene.
  final Widget background;

  /// What is drawn above, with the glass in it.
  final Widget child;

  @override
  State<GlassScene> createState() => _GlassSceneState();

  /// The pictures of the scene around [context], for `GlassSurface`.
  static GlassBackdrop? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GlassSceneScope>()?.backdrop;
}

class _GlassSceneState extends State<GlassScene> {
  final GlassBackdrop _backdrop = GlassBackdrop();

  @override
  void dispose() {
    _backdrop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GlassSceneScope(
        backdrop: _backdrop,
        child: Stack(
          alignment: Alignment.topLeft,
          fit: StackFit.passthrough,
          children: <Widget>[
            Positioned.fill(child: _Capture(_backdrop, child: widget.background)),
            widget.child,
          ],
        ),
      );
}

class _GlassSceneScope extends InheritedWidget {
  const _GlassSceneScope({required this.backdrop, required super.child});

  final GlassBackdrop backdrop;

  @override
  bool updateShouldNotify(_GlassSceneScope old) => old.backdrop != backdrop;
}
