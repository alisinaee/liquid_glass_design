import 'package:flutter/widgets.dart';

import '../tokens/apple_spacing.dart';
import '../tokens/apple_theme.dart';

/// How a [GlassScrollEdge] ends the content, SwiftUI's `ScrollEdgeEffectStyle`.
enum GlassScrollEdgeStyle {
  /// A gradual fade.
  soft,

  /// A sharp edge: a nearly solid band with a line, for text and pinned headers.
  hard,
}

/// Softly fades scrolling content where it runs under a floating bar. Wrap the
/// scrollable, not the bar.
/// Without a [color] the fade is a mask, which is a layer of its own: with
/// Impeller, glass inside [child] then sees only that layer and not what lies
/// behind it. Give the [color] of the page for such content.
class GlassScrollEdge extends StatelessWidget {
  /// Creates a [GlassScrollEdge].
  const GlassScrollEdge({
    super.key,
    required this.child,
    this.top = 0.0,
    this.bottom = 0.0,
    this.color,
    this.style = GlassScrollEdgeStyle.soft,
  }) : assert(top >= 0.0 && bottom >= 0.0);

  /// Scrolling content.
  final Widget child;

  /// Height of the fade at the top edge.
  final double top;

  /// Height of the fade at the bottom edge.
  final double bottom;

  /// Soft or hard. The hard one uses [color], or the background of the theme.
  final GlassScrollEdgeStyle style;

  /// The colour of the page behind [child]. With it the edges are covered by a
  /// fade of this colour instead of cutting [child] out, which needs no layer
  /// of its own: use it when [child] has glass in it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // High contrast wants a hard edge, not a haze over the text.
    final bool hard = MediaQuery.maybeHighContrastOf(context) ?? false;
    if (top == 0 && bottom == 0) return child;
    if (style == GlassScrollEdgeStyle.hard) return _hardEdges(context, solid: hard);
    if (hard) return child;
    if (color case final Color page) {
      Widget fade(double height, Alignment from, Alignment to) => IgnorePointer(
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: from,
                end: to,
                colors: <Color>[page, page.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );
      return Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          child,
          if (top > 0)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: fade(top, Alignment.topCenter, Alignment.bottomCenter),
            ),
          if (bottom > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: fade(bottom, Alignment.bottomCenter, Alignment.topCenter),
            ),
        ],
      );
    }
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect bounds) {
        final double height = bounds.height == 0 ? 1 : bounds.height;
        final double from = (top / height).clamp(0.0, 0.5);
        final double to = 1.0 - (bottom / height).clamp(0.0, 0.5);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(top == 0 ? 0xFF000000 : 0x00000000),
            const Color(0xFF000000),
            const Color(0xFF000000),
            Color(bottom == 0 ? 0xFF000000 : 0x00000000),
          ],
          stops: <double>[0.0, from, to, 1.0],
        ).createShader(bounds);
      },
      child: child,
    );
  }

  Widget _hardEdges(BuildContext context, {required bool solid}) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color page = color ?? theme.colors.systemBackground;
    final BorderSide line = BorderSide(
      color: solid ? theme.colors.label : theme.colors.separator,
      width: solid ? 1.0 : AppleSpacing.hairline(MediaQuery.devicePixelRatioOf(context)),
    );
    Widget band(double height, Border border) => IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: page.withValues(alpha: solid ? 1.0 : 0.92),
            border: border,
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        child,
        if (top > 0) Positioned(left: 0, right: 0, top: 0, child: band(top, Border(bottom: line))),
        if (bottom > 0)
          Positioned(left: 0, right: 0, bottom: 0, child: band(bottom, Border(top: line))),
      ],
    );
  }
}
