import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_glow.dart';

/// A light that glass catches but that is not drawn itself: for a coloured button, a screen, a
/// cursor or anything else that should light the glass around it.
///
/// It is as big as its [child] and lies where that is. It needs a [GlassGlowScope] around it.
///
/// ```dart
/// GlassGlow(
///   color: const Color(0xFF30D158),
///   child: const StatusDot(),
/// )
/// ```
///
/// Changes of colour and brightness are eased, and it fades in when it first appears.
class GlassGlow extends StatelessWidget {
  /// Creates a [GlassGlow].
  const GlassGlow({
    super.key,
    required this.color,
    this.intensity = 1,
    this.radius = 200,
    this.child = const SizedBox.shrink(),
  }) : assert(intensity >= 0),
       assert(radius >= 0);

  /// The colour of the light.
  final Color color;

  /// How bright it is. `0` is off, `1` is a neon tube.
  final double intensity;

  /// How far it reaches around its child, in logical pixels.
  final double radius;

  /// What gives the light. Without one it is a point.
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<_Light>(
    tween: _LightTween(
      begin: (color: color, intensity: 0),
      end: (color: color, intensity: intensity),
    ),
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeInOut,
    builder: (BuildContext context, _Light light, Widget? child) => _Lamp(
      field: GlassGlowScope.maybeOf(context),
      color: light.color,
      intensity: light.intensity,
      radius: radius,
      child: child,
    ),
    child: child,
  );
}

typedef _Light = ({Color color, double intensity});

class _LightTween extends Tween<_Light> {
  _LightTween({super.begin, super.end});

  @override
  _Light lerp(double t) => (
    color: Color.lerp(begin!.color, end!.color, t)!,
    intensity: lerpDouble(begin!.intensity, end!.intensity, t)!,
  );
}

class _Lamp extends SingleChildRenderObjectWidget {
  const _Lamp({
    required this.field,
    required this.color,
    required this.intensity,
    required this.radius,
    super.child,
  });

  final GlassGlowField? field;
  final Color color;
  final double intensity, radius;

  @override
  _RenderLamp createRenderObject(BuildContext context) =>
      _RenderLamp(field, color, intensity, radius);

  @override
  void updateRenderObject(BuildContext context, _RenderLamp renderObject) =>
      renderObject.update(field, color, intensity, radius);
}

class _RenderLamp extends RenderProxyBox implements GlassGlowSource {
  _RenderLamp(this._field, this.glowColor, this.glowIntensity, this.glowReach);

  GlassGlowField? _field;

  @override
  Color glowColor;

  @override
  double glowIntensity;

  @override
  double glowReach;

  @override
  Rect get glowRect => Offset.zero & size;

  void update(GlassGlowField? field, Color color, double intensity, double reach) {
    if (field != _field) {
      _field?.remove(this);
      _field = field;
      if (attached) _field?.add(this);
    } else if (color == glowColor && intensity == glowIntensity && reach == glowReach) {
      return;
    }
    glowColor = color;
    glowIntensity = intensity;
    glowReach = reach;
    // Nothing to draw, but the glass has to see it.
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _field?.add(this);
  }

  @override
  void detach() {
    _field?.remove(this);
    super.detach();
  }
}
