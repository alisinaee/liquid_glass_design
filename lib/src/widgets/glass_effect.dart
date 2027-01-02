import 'package:flutter/widgets.dart';

import '../engine/glass_merge_model.dart';
import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../engine/glass_tilt.dart';
import '../geometry/glass_shape.dart';
import '../tokens/apple_theme.dart';

/// The kind of a [Glass].
enum GlassVariant {
  /// The glass of the theme.
  regular,

  /// Less blurred and less veiled, for glass over pictures and video.
  clear,

  /// No glass at all.
  identity,
}

/// A description of Liquid Glass, the counterpart of SwiftUI's `Glass`.
///
/// ```dart
/// Text('Hello').glassEffect(glass: Glass.regular.tint(Colors.blue).interactive())
/// ```
@immutable
class Glass {
  const Glass._(this.variant, {this.tintColor, this.isInteractive = false});

  /// The usual glass.
  static const Glass regular = Glass._(GlassVariant.regular);

  /// Clear glass. What lies on it needs a calm or dimmed background to stay readable.
  static const Glass clear = Glass._(GlassVariant.clear);

  /// Leaves the content as it is, to turn an effect off without rebuilding it from nothing.
  static const Glass identity = Glass._(GlassVariant.identity);

  /// Which glass.
  final GlassVariant variant;

  /// The colour in it, see `GlassSurface.tint`.
  final Color? tintColor;

  /// Whether it answers to the pointer and to touch.
  final bool isInteractive;

  /// This glass with [color] in it.
  Glass tint(Color? color) => Glass._(variant, tintColor: color, isInteractive: isInteractive);

  /// This glass, answering to the pointer and to touch if [value].
  Glass interactive([bool value = true]) =>
      Glass._(variant, tintColor: tintColor, isInteractive: value);

  @override
  bool operator ==(Object other) =>
      other is Glass &&
      other.variant == variant &&
      other.tintColor == tintColor &&
      other.isInteractive == isInteractive;

  @override
  int get hashCode => Object.hash(variant, tintColor, isInteractive);
}

/// Puts [child] on glass of a [shape], the counterpart of SwiftUI's `glassEffect`.
///
/// It is a `GlassSurface`, so inside a `GlassMerge` (`GlassEffectContainer`) it flows with its
/// neighbours by [id], [union] and [transition]. There all glass has the look of the
/// `GlassMerge`, and [Glass.clear] changes nothing.
class GlassEffect extends StatefulWidget {
  /// Creates a [GlassEffect].
  const GlassEffect({
    super.key,
    this.glass = Glass.regular,
    this.shape = const GlassShape.capsule(),
    this.id,
    this.union,
    this.transition = GlassTransition.matchedGeometry,
    this.padding = EdgeInsets.zero,
    this.onPressed,
    this.semanticsLabel,
    this.tierPolicy,
    this.tilt,
    required this.child,
  });

  /// Which glass.
  final Glass glass;

  /// Its outline.
  final GlassShape shape;

  /// SwiftUI's `glassEffectID`.
  final Object? id;

  /// SwiftUI's `glassEffectUnion`.
  final Object? union;

  /// SwiftUI's `glassEffectTransition`.
  final GlassTransition transition;

  /// Space between the outline and [child].
  final EdgeInsetsGeometry padding;

  /// Makes the whole glass a button. Not used with [Glass.identity].
  final VoidCallback? onPressed;

  /// What screen readers say for it.
  final String? semanticsLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Turns it in space under the pointer, see `GlassSurface.tilt`.
  final GlassTilt? tilt;

  /// Content.
  final Widget child;

  @override
  State<GlassEffect> createState() => _GlassEffectState();
}

class _GlassEffectState extends State<GlassEffect> {
  // Keeps the state of the content when another kind of glass changes what is around it.
  final GlobalKey _content = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final GlassEffect(:Glass glass, :GlassShape shape, :EdgeInsetsGeometry padding) = widget;
    final VoidCallback? onPressed = widget.onPressed;
    final bool none = glass.variant == GlassVariant.identity;
    final bool touch = glass.isInteractive && !none;
    GlassOpticalSpec? spec;
    if (glass.variant == GlassVariant.clear) {
      final GlassOpticalSpec base = AppleTheme.of(context).glass;
      spec = base.copyWith(
        blurSigma: base.blurSigma * 0.4,
        rimBlurSigma: base.rimBlurSigma * 0.5,
        tint: base.tint * 0.35,
      );
    }
    final GlassShape outline = shape;
    final double radius = switch (outline) {
      GlassCapsuleShape() || GlassCircleShape() => AppleTheme.of(context).radii.pill,
      GlassRoundedShape() => outline.radius,
      GlassConcentricShape() => GlassContainerShape.concentricRadius(
        context,
        inset: outline.inset,
        minimum: outline.minimum,
      ),
    };
    final bool circle = outline is GlassCircleShape;

    Widget content = Padding(
      padding: padding,
      child: KeyedSubtree(key: _content, child: widget.child),
    );
    if (circle) content = GlassSquare(child: content);
    final Widget surface = GlassSurface(
      spec: spec,
      tierPolicy: widget.tierPolicy,
      borderRadius: radius,
      cornerExponent: circle ? 2.0 : 5.0,
      presence: none ? 0 : 1,
      clipBehavior: none ? Clip.none : Clip.antiAlias,
      tint: none ? null : glass.tintColor,
      reactsToTouch: touch,
      tilt: none ? null : widget.tilt,
      hoverScale: touch ? 0.025 : 0,
      hoverGlow: touch ? 0.16 : 0,
      onPressed: none ? null : onPressed,
      semanticsLabel: widget.semanticsLabel,
      glassId: widget.id,
      glassUnion: widget.union,
      glassTransition: widget.transition,
      child: content,
    );
    return outline is GlassConcentricShape
        ? Padding(padding: EdgeInsets.all(outline.inset), child: surface)
        : surface;
  }
}

/// `widget.glassEffect()`, as in SwiftUI.
extension GlassEffectModifier on Widget {
  /// Puts this widget on glass, see [GlassEffect].
  Widget glassEffect({
    Key? key,
    Glass glass = Glass.regular,
    GlassShape shape = const GlassShape.capsule(),
    Object? id,
    Object? union,
    GlassTransition transition = GlassTransition.matchedGeometry,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    GlassTilt? tilt,
  }) => GlassEffect(
    key: key,
    glass: glass,
    shape: shape,
    id: id,
    union: union,
    transition: transition,
    padding: padding,
    tilt: tilt,
    child: this,
  );
}
