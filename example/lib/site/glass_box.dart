// The one place that uses the glass package. Every box and the bar are made
// with GlassBox, so the renderer can be swapped here.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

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
  });

  /// How far the glass has appeared, 0 to 1. The renderer in place does not
  /// read it yet; the child has its own opacity.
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
        widget.hover && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return GlassSurface(
      spec: GlassOpticalSpec.resWebDefault,
      borderRadius: widget.radius,
      cornerExponent: 5,
      interactive: move,
      draggable: move,
      hoverShift: move ? widget.shift : 0,
      hoverScale: move ? widget.scale : 0,
      hoverGlow: widget.glow,
      hoverLens: widget.lens,
      focusNode: _node,
      child: KeyedSubtree(key: _child, child: widget.child),
    );
  }
}
