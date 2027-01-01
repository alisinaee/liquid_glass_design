// The one place that uses the glass package. Every box and the bar are made
// with GlassBox, so the renderer can be swapped here.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'pull.dart';

/// What all glass on the site has in common.
class GlassLook extends InheritedWidget {
  const GlassLook({
    super.key,
    this.lane = 148,
    this.float = 0,
    this.stretch = 1,
    this.box = 480,
    required super.child,
  });

  /// Height of a big row in px: larger letters need a wider blur.
  final double lane;

  /// How far the boxes float up and down, in px.
  final double float;

  /// How far they stretch when they are pulled, 1 is the usual setting.
  final double stretch;

  /// Shorter side of the hero box, which the look is tuned on. All boxes are as thick as it.
  final double box;

  static GlassLook? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassLook>();

  @override
  bool updateShouldNotify(GlassLook old) =>
      old.lane != lane ||
      old.float != float ||
      old.stretch != stretch ||
      old.box != box;
}

/// How much of a place is still there while it leaves, 1 to 0.
class Leaving extends InheritedWidget {
  const Leaving({super.key, required this.left, required super.child});
  final double left;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Leaving>()?.left ?? 1;

  @override
  bool updateShouldNotify(Leaving old) => old.left != left;
}

class GlassBox extends StatefulWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.radius = 38,
    this.hover = true,
    this.shift = 8,
    this.scale = 0.02,
    this.glow = 0.3,
    this.lens = 0.3,
    this.presence = 1,
    this.bar = false,
    this.side = 1,
    this.nudge,
  });

  /// A new value gives it a short squeeze.
  final Object? nudge;

  /// A thin piece of its own, and not one of the boxes.
  final bool bar;

  /// -1 for a box on the left, 1 for one on the right.
  final double side;

  /// How far the glass has appeared, 0 to 1. The child has its own opacity.
  final double presence;

  final Widget child;
  final double radius;

  /// Whether it drifts after the mouse, glows, and can be pulled.
  final bool hover;
  final double shift, scale, glow, lens;

  @override
  State<GlassBox> createState() => _GlassBoxState();
}

class _GlassBoxState extends State<GlassBox> {
  // A box is no stop for the keyboard; only what is in it is.
  final _node = FocusNode(skipTraversal: true);

  // The surface puts widgets around its child while it moves. The child keeps
  // its state, such as how far it is scrolled.
  final _child = GlobalKey();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final move =
        widget.hover &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final look = GlassLook.of(context);
    final soft = ((look?.lane ?? 148) / 148).clamp(0.5, 1.6);
    final left = Leaving.of(context);
    const usual = GlassOpticalSpec.resWebDefault;
    final glass = GlassSurface(
      spec: usual.copyWith(
        blurSigma: usual.blurSigma * soft,
        rimBlurSigma: usual.rimBlurSigma * soft,
      ),
      thickness: widget.bar ? null : look?.box,
      presence: widget.presence * left,
      float: widget.bar ? 0 : look?.float ?? 0,
      floatPhase: widget.side,
      stretch: look?.stretch ?? 1,
      clipBehavior: Clip.none,
      borderRadius: widget.radius,
      cornerExponent: 5,
      interactive: move,
      hoverShift: move ? widget.shift : 0,
      hoverScale: move ? widget.scale : 0,
      hoverGlow: widget.glow,
      hoverLens: widget.lens,
      focusNode: _node,
      child: Opacity(
        opacity: left,
        child: KeyedSubtree(key: _child, child: widget.child),
      ),
    );
    // Pulling is done here and not by the surface: the bar gives way less
    // than a box, and a box pushes its neighbours.
    return Pull(
      give: widget.bar ? Give.bar : Give.box,
      flex: look?.stretch ?? 1,
      radius: widget.radius,
      nudge: widget.nudge,
      child: glass,
    );
  }
}
