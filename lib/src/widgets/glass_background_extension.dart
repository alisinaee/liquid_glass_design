import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Carries [child] on under the bars and sidebars around it by mirroring and blurring it at its
/// edges, the counterpart of SwiftUI's `backgroundExtensionEffect`.
///
/// It fills its room. [child] gets that room less [extent]; the strips left over show its
/// mirror image, so that nothing of it is hidden under what floats there.
///
/// ```dart
/// GlassBackgroundExtension(
///   extent: const EdgeInsetsDirectional.only(start: 272),
///   child: Image.asset('hero.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// The mirror images are further copies of [child], built once for each strip. So it is meant
/// for pictures, gradients and the like: nothing with a `GlobalKey` or with work of its own.
/// They take no touch or focus and screen readers do not see them.
class GlassBackgroundExtension extends StatelessWidget {
  /// Creates a [GlassBackgroundExtension].
  const GlassBackgroundExtension({
    super.key,
    required this.extent,
    this.blurSigma = 18.0,
    required this.child,
  }) : assert(blurSigma >= 0);

  /// How far it is carried on at each side. Give it room with a bounded size.
  final EdgeInsetsGeometry extent;

  /// Blur of the mirror images.
  final double blurSigma;

  /// The picture.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets e = extent.resolve(Directionality.maybeOf(context) ?? TextDirection.ltr);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        assert(constraints.hasBoundedWidth && constraints.hasBoundedHeight);
        final Size room = constraints.biggest;
        final Size size = e.deflateSize(room);
        // Where each row and column of the three by three lies.
        (double, double) span(int i, double before, double inner, double after) => switch (i) {
          -1 => (0, before),
          0 => (before, inner),
          _ => (before + inner, after),
        };
        Widget mirror(int x, int y) {
          final (double left, double width) = span(x, e.left, size.width, e.right);
          final (double top, double height) = span(y, e.top, size.height, e.bottom);
          return Positioned(
            left: left,
            top: top,
            width: width,
            height: height,
            child: ExcludeSemantics(
              child: ExcludeFocus(
                child: IgnorePointer(
                  child: TickerMode(
                    enabled: false,
                    child: ClipRect(
                      child: OverflowBox(
                        // The edge that the strip shares with the child stays where the two meet.
                        alignment: Alignment(-x.toDouble(), -y.toDouble()),
                        minWidth: size.width,
                        maxWidth: size.width,
                        minHeight: size.height,
                        maxHeight: size.height,
                        child: ImageFiltered(
                          enabled: blurSigma > 0,
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: blurSigma,
                            sigmaY: blurSigma,
                            tileMode: TileMode.clamp,
                          ),
                          child: Transform.flip(flipX: x != 0, flipY: y != 0, child: child),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        bool has(int x, int y) =>
            (x == 0 || (x < 0 ? e.left : e.right) > 0) &&
            (y == 0 || (y < 0 ? e.top : e.bottom) > 0);

        return SizedBox.fromSize(
          size: room,
          child: Stack(
            children: <Widget>[
              for (int y = -1; y <= 1; y++)
                for (int x = -1; x <= 1; x++)
                  if ((x != 0 || y != 0) && has(x, y)) mirror(x, y),
              Positioned(
                key: const ValueKey<String>('child'),
                left: e.left,
                top: e.top,
                width: size.width,
                height: size.height,
                child: child,
              ),
            ],
          ),
        );
      },
    );
  }
}
