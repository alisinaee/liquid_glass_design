import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'superellipse.dart';

/// The outline of a `GlassEffect`, the counterpart of the shape of SwiftUI's `glassEffect(in:)`.
@immutable
sealed class GlassShape {
  const GlassShape();

  /// Round ends, SwiftUI's `.capsule`.
  const factory GlassShape.capsule() = GlassCapsuleShape;

  /// A circle around the content, SwiftUI's `.circle`: it is as wide as it is high.
  const factory GlassShape.circle() = GlassCircleShape;

  /// Continuous corners of [radius], SwiftUI's `.rect(cornerRadius:)`.
  const factory GlassShape.roundedRectangle(double radius) = GlassRoundedShape;

  /// Corners that share their centre with those of the [GlassContainerShape] around,
  /// SwiftUI's `ConcentricRectangle`. It keeps [inset] from its surroundings.
  const factory GlassShape.concentric({double inset, double minimum}) = GlassConcentricShape;
}

/// See [GlassShape.capsule].
final class GlassCapsuleShape extends GlassShape {
  /// Creates a capsule.
  const GlassCapsuleShape();

  @override
  bool operator ==(Object other) => other is GlassCapsuleShape;

  @override
  int get hashCode => (GlassCapsuleShape).hashCode;
}

/// See [GlassShape.circle].
final class GlassCircleShape extends GlassShape {
  /// Creates a circle.
  const GlassCircleShape();

  @override
  bool operator ==(Object other) => other is GlassCircleShape;

  @override
  int get hashCode => (GlassCircleShape).hashCode;
}

/// See [GlassShape.roundedRectangle].
final class GlassRoundedShape extends GlassShape {
  /// Creates a rounded rectangle.
  const GlassRoundedShape(this.radius) : assert(radius >= 0);

  /// Corner radius.
  final double radius;

  @override
  bool operator ==(Object other) => other is GlassRoundedShape && other.radius == radius;

  @override
  int get hashCode => Object.hash(GlassRoundedShape, radius);
}

/// See [GlassShape.concentric].
final class GlassConcentricShape extends GlassShape {
  /// Creates a concentric rectangle.
  const GlassConcentricShape({this.inset = 0, this.minimum = 0})
    : assert(inset >= 0),
      assert(minimum >= 0);

  /// Distance to the edge of the container, kept free around the shape.
  final double inset;

  /// Smallest corner radius, also used where there is no container.
  final double minimum;

  @override
  bool operator ==(Object other) =>
      other is GlassConcentricShape && other.inset == inset && other.minimum == minimum;

  @override
  int get hashCode => Object.hash(inset, minimum);
}

/// Tells what lies inside how round this container is, SwiftUI's `containerShape`.
///
/// Every `GlassSurface` does so for its content. Put one around containers of your own.
class GlassContainerShape extends InheritedWidget {
  /// Creates a [GlassContainerShape].
  const GlassContainerShape({super.key, required this.radius, required super.child});

  /// Corner radius of the container.
  final double radius;

  /// The corner radius that runs alongside the container [inset] further in: its radius less
  /// [inset], and at least [minimum]. Without a container it is [minimum].
  static double concentricRadius(BuildContext context, {double inset = 0, double minimum = 0}) {
    final GlassContainerShape? container = context
        .dependOnInheritedWidgetOfExactType<GlassContainerShape>();
    return math.max(minimum, (container?.radius ?? 0) - inset);
  }

  @override
  bool updateShouldNotify(GlassContainerShape old) => old.radius != radius;
}

/// A shape [inset] inside the [GlassContainerShape] around it, with corners that fit: the
/// counterpart of SwiftUI's `ConcentricRectangle`. Its [child] is cut to it, and may nest
/// another one.
class GlassConcentricRectangle extends StatelessWidget {
  /// Creates a [GlassConcentricRectangle].
  const GlassConcentricRectangle({
    super.key,
    this.inset = 0,
    this.minimum = 0,
    this.color,
    this.child,
  }) : assert(inset >= 0),
       assert(minimum >= 0);

  /// Space kept between the container's edge and the shape.
  final double inset;

  /// Smallest corner radius.
  final double minimum;

  /// Fill of the shape.
  final Color? color;

  /// Content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final double radius = GlassContainerShape.concentricRadius(
      context,
      inset: inset,
      minimum: minimum,
    );
    final ShapeBorder shape = SuperellipseBorder(radius: radius);
    Widget content = GlassContainerShape(radius: radius, child: child ?? const SizedBox.expand());
    if (color != null) {
      content = DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: shape),
        child: content,
      );
    }
    return Padding(
      padding: EdgeInsets.all(inset),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: content,
      ),
    );
  }
}

/// Makes its child's box square, the child in the middle. Internal.
class GlassSquare extends SingleChildRenderObjectWidget {
  /// Creates a [GlassSquare].
  const GlassSquare({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSquare();
}

class _RenderSquare extends RenderShiftedBox {
  _RenderSquare() : super(null);

  double _side(double Function(RenderBox child) of) => child == null ? 0 : of(child!);

  double _longest(double width, double height) => math.max(
    _side((RenderBox c) => c.getMaxIntrinsicWidth(height)),
    _side((RenderBox c) => c.getMaxIntrinsicHeight(width)),
  );

  @override
  double computeMinIntrinsicWidth(double height) => _longest(double.infinity, height);

  @override
  double computeMaxIntrinsicWidth(double height) => _longest(double.infinity, height);

  @override
  double computeMinIntrinsicHeight(double width) => _longest(width, double.infinity);

  @override
  double computeMaxIntrinsicHeight(double width) => _longest(width, double.infinity);

  Size _sizeFor(Size inner, BoxConstraints constraints) =>
      constraints.constrain(Size.square(inner.longestSide));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(child?.getDryLayout(constraints.loosen()) ?? Size.zero, constraints);

  @override
  void performLayout() {
    child?.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(child?.size ?? Size.zero, constraints);
    if (child != null) {
      (child!.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
        size - child!.size as Offset,
      );
    }
  }
}
