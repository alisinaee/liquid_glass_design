/// A control that lies on a piece of glass: it takes the pointer from the piece, shows hover,
/// focus and press, answers keys and tells a screen reader what it is.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'look.dart';

class OnGlass extends StatefulWidget {
  const OnGlass({
    super.key,
    required this.label,
    required this.ink,
    required this.claim,
    required this.child,
    this.onTap,
    this.onDrag,
    this.onDragStart,
    this.onStep,
    this.value,
    this.more,
    this.less,
    this.toggled,
    this.selected,
    this.radius = 999,
  });

  final String label;
  final Color ink;

  /// Says that this pointer is the control's, so that the piece under it is not dragged.
  final ValueChanged<int> claim;

  final VoidCallback? onTap;

  /// Where a drag is, and the size of the control.
  final void Function(Offset at, Size size)? onDrag, onDragStart;

  /// One step down or up, by the arrows or a screen reader. With it this is a slider.
  final ValueChanged<int>? onStep;

  /// What a slider says it is at, and would be after a step.
  final String? value, more, less;
  final bool? toggled, selected;
  final double radius;
  final Widget child;

  @override
  State<OnGlass> createState() => _OnGlassState();
}

class _OnGlassState extends State<OnGlass> {
  bool _hover = false, _focus = false, _down = false;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    final ValueChanged<int>? step = widget.onStep;
    if (step != null) {
      if (key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.arrowUp) {
        step(1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowDown) {
        step(-1);
        return KeyEventResult.handled;
      }
    }
    if (widget.onTap != null &&
        (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter)) {
      widget.onTap!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _press(bool down) {
    if (mounted && down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final bool slider = widget.onStep != null;
    final void Function(Offset, Size)? drag = widget.onDrag;
    Size size() => context.size!;
    return Semantics(
      container: true,
      label: widget.label,
      slider: slider,
      button: !slider && widget.toggled == null,
      toggled: widget.toggled,
      selected: widget.selected,
      value: widget.value,
      increasedValue: widget.more,
      decreasedValue: widget.less,
      onIncrease: slider ? () => widget.onStep!(1) : null,
      onDecrease: slider ? () => widget.onStep!(-1) : null,
      onTap: widget.onTap,
      child: Focus(
        onKeyEvent: _key,
        onFocusChange: (bool on) => setState(() => _focus = on),
        child: Builder(
          builder: (BuildContext context) => Listener(
            onPointerDown: (PointerDownEvent e) {
              widget.claim(e.pointer);
              Focus.of(context).requestFocus();
              _press(true);
            },
            onPointerUp: (_) => _press(false),
            onPointerCancel: (_) => _press(false),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hover = true),
              onExit: (_) => setState(() => _hover = false),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                gestures: <Type, GestureRecognizerFactory>{
                  if (widget.onTap != null)
                    TapGestureRecognizer:
                        GestureRecognizerFactoryWithHandlers<
                          TapGestureRecognizer
                        >(
                          TapGestureRecognizer.new,
                          (TapGestureRecognizer r) => r.onTap = widget.onTap,
                        ),
                  if (drag != null)
                    PanGestureRecognizer:
                        GestureRecognizerFactoryWithHandlers<
                          PanGestureRecognizer
                        >(
                          PanGestureRecognizer.new,
                          (PanGestureRecognizer r) => r
                            // Before the page or the stage take the drag.
                            ..gestureSettings = const DeviceGestureSettings(
                              touchSlop: 2,
                            )
                            ..dragStartBehavior = DragStartBehavior.down
                            ..onDown = ((DragDownDetails d) => widget
                                .onDragStart
                                ?.call(d.localPosition, size()))
                            ..onUpdate = ((DragUpdateDetails d) =>
                                drag(d.localPosition, size())),
                        ),
                },
                child: AnimatedScale(
                  scale: _down && !slider ? 0.95 : 1,
                  duration: const Duration(milliseconds: 120),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(widget.radius),
                      color: widget.ink.withValues(
                        alpha: _down
                            ? 0.14
                            : _hover
                            ? 0.07
                            : 0,
                      ),
                      border: Border.all(
                        color: _focus ? amber : const Color(0x00000000),
                        width: 2,
                      ),
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How bright the three neon tubes are, and where the set stands on the screen.
typedef NeonState = ({
  double cyan,
  double pink,
  double amber,
  Offset origin,
  double scale,
  bool wide,
});

/// The light of the neon tubes of the set, which is painted by a shader, for the glass to
/// catch: lights where the tubes are, that are not drawn themselves.
class NeonLight extends StatelessWidget {
  const NeonLight(this.state, {super.key});

  final NeonState state;

  @override
  Widget build(BuildContext context) {
    final NeonState n = state;
    final double sx = n.wide ? 1.75 : 1;
    Widget tube(Rect at, Color color, double level) {
      final Rect r = Rect.fromPoints(
        n.origin + at.topLeft * n.scale,
        n.origin + at.bottomRight * n.scale,
      );
      return Positioned.fromRect(
        rect: r,
        child: GlassGlow(
          color: color,
          intensity: level * 0.9,
          radius: 150 * n.scale,
          child: const SizedBox.expand(),
        ),
      );
    }

    const Color pink = Color(0xFFFF1A9E);
    final double ring = -44 * sx;
    // As studio.frag draws them; the ring as three short pieces of it.
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          tube(
            Rect.fromLTWH(118 * sx - 2, -252, 4, 364),
            const Color(0xFF0DDBFF),
            n.cyan,
          ),
          tube(
            Rect.fromLTRB(-150 * sx, 170, 72 * sx, 174),
            const Color(0xFFFFA829),
            n.amber,
          ),
          tube(Rect.fromLTWH(ring - 160, -116, 4, 100), pink, n.pink),
          tube(Rect.fromLTWH(ring + 156, -116, 4, 100), pink, n.pink),
          tube(Rect.fromLTWH(ring - 50, -226, 100, 4), pink, n.pink),
        ],
      ),
    );
  }
}
