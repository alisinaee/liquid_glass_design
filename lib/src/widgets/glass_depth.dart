import 'package:flutter/widgets.dart';

import '../engine/glass_render.dart';

/// Lets [child] float [z] logical pixels above the face of the glass with a `GlassTilt` around
/// it. As that glass turns, what floats higher moves further, in the same perspective.
///
/// It lies on the face while the glass is at rest, and always with reduced motion. Text stays
/// sharp. Without tilted glass around it, it changes nothing.
///
/// ```dart
/// GlassCard(
///   tilt: GlassTilt.card,
///   child: Column(children: [
///     GlassDepth(z: 40, child: Text('Title')),
///     GlassDepth(z: 16, child: Text('Body')),
///   ]),
/// )
/// ```
///
/// The glass cuts its content at the outline, but not what floats above it while it is turned.
class GlassDepth extends SingleChildRenderObjectWidget {
  /// Creates a floating layer.
  const GlassDepth({super.key, required this.z, required Widget super.child});

  /// How far above the face. Below 0 it lies deeper than the face.
  final double z;

  @override
  RenderGlassDepth createRenderObject(BuildContext context) => RenderGlassDepth(z);

  @override
  void updateRenderObject(BuildContext context, RenderGlassDepth renderObject) =>
      renderObject.height = z;
}
