import 'package:flutter/widgets.dart';

import 'glass_renderer_tier.dart';

/// Shared coordination configuration inherited by descendant [GlassSurface]
/// widgets within a [GlassLayerGroup].
@immutable
class GlassLayerGroupData {
  /// Creates a [GlassLayerGroupData] snapshot.
  const GlassLayerGroupData({
    required this.mergeRadius,
    required this.enableDynamicResolution,
    this.tierPolicy,
    this.sharedLightDirection,
  });

  /// Tier resolution policy shared across sibling surfaces.
  final GlassTierPolicy? tierPolicy;

  /// Smooth-union merge radius passed to grouped surfaces.
  final double mergeRadius;

  /// Optional normalized directional light shared across sibling surfaces.
  final Offset? sharedLightDirection;

  /// Whether dynamic resolution scaling is enabled for this group.
  final bool enableDynamicResolution;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassLayerGroupData &&
        other.tierPolicy == tierPolicy &&
        other.mergeRadius == mergeRadius &&
        other.sharedLightDirection == sharedLightDirection &&
        other.enableDynamicResolution == enableDynamicResolution;
  }

  @override
  int get hashCode => Object.hash(
        tierPolicy,
        mergeRadius,
        sharedLightDirection,
        enableDynamicResolution,
      );
}

class _GlassLayerGroupScope extends InheritedWidget {
  const _GlassLayerGroupScope({
    required this.data,
    required super.child,
  });

  final GlassLayerGroupData data;

  @override
  bool updateShouldNotify(_GlassLayerGroupScope oldWidget) =>
      oldWidget.data != data;
}

/// Groups sibling [GlassSurface] widgets so they share a [GlassTierPolicy],
/// [mergeRadius], [sharedLightDirection], and backdrop coordination scope.
class GlassLayerGroup extends StatefulWidget {
  /// Creates a [GlassLayerGroup].
  const GlassLayerGroup({
    super.key,
    this.tierPolicy,
    this.mergeRadius = 0.0,
    this.sharedLightDirection,
    this.enableDynamicResolution = false,
    required this.child,
  });

  /// Shared rendering tier policy for descendant [GlassSurface] widgets.
  final GlassTierPolicy? tierPolicy;

  /// Smooth-union merge radius in logical pixels.
  final double mergeRadius;

  /// Optional shared light direction vector for consistent specular rims.
  final Offset? sharedLightDirection;

  /// Enables adaptive resolution coordination hints for heavy scenes.
  final bool enableDynamicResolution;

  /// Subtree containing sibling [GlassSurface] widgets.
  final Widget child;

  /// Returns the nearest ancestor [GlassLayerGroupData], or `null` if none.
  static GlassLayerGroupData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GlassLayerGroupScope>()?.data;

  /// Returns the nearest ancestor [GlassLayerGroupData].
  static GlassLayerGroupData of(BuildContext context) {
    final GlassLayerGroupData? data = maybeOf(context);
    assert(data != null, 'No GlassLayerGroup found in context.');
    return data!;
  }

  @override
  State<GlassLayerGroup> createState() => _GlassLayerGroupState();
}

class _GlassLayerGroupState extends State<GlassLayerGroup> {
  @override
  Widget build(BuildContext context) {
    final GlassLayerGroupData data = GlassLayerGroupData(
      tierPolicy: widget.tierPolicy,
      mergeRadius: widget.mergeRadius,
      sharedLightDirection: widget.sharedLightDirection,
      enableDynamicResolution: widget.enableDynamicResolution,
    );

    return _GlassLayerGroupScope(
      data: data,
      child: RepaintBoundary(child: widget.child),
    );
  }
}
