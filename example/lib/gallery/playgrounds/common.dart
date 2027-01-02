/// What the live stages share.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import '../entry.dart';

/// The colour of text and icons on the stage.
Color inkOf(BuildContext context) => AppleTheme.of(context).colors.label;

/// [tilt], or none for who asked for less motion.
GlassTilt? tiltOf(BuildContext context, GlassTilt tilt) =>
    MediaQuery.disableAnimationsOf(context) ? null : tilt;

/// A line of text in the colour of the stage.
Widget say(
  BuildContext context,
  String text, {
  double size = 15,
  FontWeight weight = FontWeight.w600,
  double dim = 1,
  int maxLines = 1,
}) => Text(
  text,
  maxLines: maxLines,
  overflow: TextOverflow.ellipsis,
  style: AppleTheme.of(context).typography.subheadline.copyWith(
    color: inkOf(context).withValues(alpha: dim),
    fontSize: size,
    fontWeight: weight,
  ),
);

/// A title with a quieter line below.
Widget titled(BuildContext context, String title, String line) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
    say(context, title, size: 17, weight: FontWeight.w700),
    say(context, line, size: 13, weight: FontWeight.w400, dim: 0.85),
  ],
);

/// Content that is not glass: a calm pane under text, over the background.
Widget pane(
  BuildContext context,
  Widget child, {
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 10,
  ),
  double radius = 18,
}) => Plate(padding: padding, radius: radius, child: child);

/// [code] if [value] differs from [usual], else nothing: code stays minimal.
String? unless(Object value, Object usual, String code) =>
    value == usual ? null : code;

/// A number as it is written in code.
String n(double v, [int digits = 0]) => v.toStringAsFixed(digits);

/// A colour of the controls as code, or nothing where "none" is chosen.
String? colourCode(Color? c, {bool constant = true}) =>
    c == null ? null : '${constant ? 'const ' : ''}${dartColour(c)}';

/// Takes a drag the moment the finger comes down, so that the page does not scroll away
/// with what is being moved.
class Grab extends StatelessWidget {
  const Grab({
    super.key,
    required this.child,
    required this.onMove,
    this.onEnd,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;

  /// Where the finger is, in the child, and how far it came since the last call.
  final void Function(Offset at, Offset by) onMove;
  final void Function(Offset velocity)? onEnd;
  final HitTestBehavior behavior;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: behavior,
    gestures: <Type, GestureRecognizerFactory>{
      _Eager: GestureRecognizerFactoryWithHandlers<_Eager>(_Eager.new, (
        _Eager r,
      ) {
        r
          ..onDown = ((DragDownDetails d) =>
              onMove(d.localPosition, Offset.zero))
          ..onUpdate = ((DragUpdateDetails d) =>
              onMove(d.localPosition, d.delta))
          ..onEnd = ((DragEndDetails d) =>
              onEnd?.call(d.velocity.pixelsPerSecond));
      }),
    },
    child: child,
  );
}

class _Eager extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Shows the actions of the [GlassSwipeActions] around it, as a swipe of [by] pixels
/// would, so that a still stage and a picture show them.
class SwipeOpen extends StatefulWidget {
  const SwipeOpen({super.key, required this.by, required this.child});

  /// Towards the end if positive; 0 leaves the row closed.
  final double by;
  final Widget child;

  @override
  State<SwipeOpen> createState() => _SwipeOpenState();
}

class _SwipeOpenState extends State<SwipeOpen> {
  @override
  void initState() {
    super.initState();
    if (widget.by == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The row's own drag handlers, so that nothing takes the focus.
      final GestureDetector? drag = context
          .findAncestorWidgetOfExactType<GestureDetector>();
      drag?.onHorizontalDragUpdate?.call(
        DragUpdateDetails(
          delta: Offset(widget.by, 0),
          primaryDelta: widget.by,
          globalPosition: Offset.zero,
        ),
      );
      drag?.onHorizontalDragEnd?.call(DragEndDetails());
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
