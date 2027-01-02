import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../motion/glass_spring.dart';
import '../tokens/apple_theme.dart';

/// One action behind a row of [GlassSwipeActions].
@immutable
class GlassSwipeAction {
  /// Creates a [GlassSwipeAction].
  const GlassSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.destructive = false,
  });

  /// Name of the action, shown and read out.
  final String label;

  /// Called when chosen.
  final VoidCallback onPressed;

  /// Icon above the label.
  final Widget? icon;

  /// Fill of its button; blue, or red when [destructive], by default.
  final Color? color;

  /// Whether it removes something. Delete and Backspace run it.
  final bool destructive;
}

/// Actions behind a list row that a swipe brings out, the counterpart of
/// SwiftUI's `swipeActions`.
///
/// The first action of a side lies at the edge, and a long swipe runs it. With
/// the keyboard, focus the row: the left and right arrows bring out the side
/// they point away from, Escape closes, and Delete runs a destructive action.
/// Screen readers get the actions as actions of the row.
class GlassSwipeActions extends StatefulWidget {
  /// Creates a [GlassSwipeActions].
  const GlassSwipeActions({
    super.key,
    required this.child,
    this.leading = const <GlassSwipeAction>[],
    this.trailing = const <GlassSwipeAction>[],
    this.allowsFullSwipe = true,
    this.actionWidth = 80.0,
    this.enableHaptics = true,
  });

  /// The row, usually a `GlassListTile`.
  final Widget child;

  /// Actions at the start of the row.
  final List<GlassSwipeAction> leading;

  /// Actions at the end of the row.
  final List<GlassSwipeAction> trailing;

  /// Whether a long swipe runs the first action of that side.
  final bool allowsFullSwipe;

  /// Width of one action.
  final double actionWidth;

  /// Whether to emit a haptic when a full swipe is reached.
  final bool enableHaptics;

  @override
  State<GlassSwipeActions> createState() => _GlassSwipeActionsState();
}

// Towards the leading side (-1) or the trailing side (1).
class _SwipeIntent extends Intent {
  const _SwipeIntent(this.towards);

  final int towards;
}

class _DeleteIntent extends Intent {
  const _DeleteIntent();
}

class _GlassSwipeActionsState extends State<GlassSwipeActions> with SingleTickerProviderStateMixin {
  // How far the row has moved towards the end: positive shows the leading side.
  late final AnimationController _shift = AnimationController.unbounded(vsync: this);
  final FocusNode _node = FocusNode(debugLabel: 'GlassSwipeActions');
  final FocusNode _first = FocusNode(debugLabel: 'GlassSwipeActions action');
  double _width = 0;
  // Where it rests: -1 trailing out, 0 closed, 1 leading out.
  int _rest = 0;
  bool _full = false;
  bool _ring = false;

  List<GlassSwipeAction> _side(double shift) => shift > 0 ? widget.leading : widget.trailing;

  void _settle(int rest, {double velocity = 0}) {
    if (_rest != rest) setState(() => _rest = rest);
    final double end = rest == 0
        ? 0
        : rest *
              math.min(
                _width,
                widget.actionWidth * (rest > 0 ? widget.leading : widget.trailing).length,
              );
    _full = false;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _shift.value = end;
      return;
    }
    unawaited(
      _shift
          .animateWith(
            GlassSpring(
              start: _shift.value,
              end: end,
              velocity: velocity,
              frequency: 3.0,
              positionTolerance: 0.3,
              velocityTolerance: 5,
            ),
          )
          .then((_) => _shift.value = end),
    );
  }

  void _run(GlassSwipeAction action) {
    _close();
    action.onPressed();
  }

  void _close() {
    // Focus goes back to the row from a button that is about to go.
    if (_first.hasFocus || (_node.hasFocus && !_node.hasPrimaryFocus)) _node.requestFocus();
    _settle(0);
  }

  void _drag(DragUpdateDetails details) {
    final double sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    double next = _shift.value + (details.primaryDelta ?? 0) * sign;
    if (_side(next).isEmpty) next = 0;
    next = next.clamp(-_width, _width);
    _shift.value = next;
    final bool full = widget.allowsFullSwipe && next.abs() > _width * 0.6;
    if (full != _full) {
      setState(() => _full = full);
      if (full && widget.enableHaptics) HapticFeedback.mediumImpact();
    }
  }

  void _dragEnd(DragEndDetails details) {
    final double sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final double velocity = (details.primaryVelocity ?? 0) * sign;
    final double shift = _shift.value;
    if (shift == 0) return _settle(0);
    if (_full) return _run(_side(shift).first);
    final double open = widget.actionWidth * _side(shift).length;
    // Where it would coast to decides.
    final double ahead = shift + velocity * 0.15;
    final bool stays = ahead.sign == shift.sign && ahead.abs() > open / 2;
    _settle(stays ? shift.sign.toInt() : 0, velocity: velocity);
  }

  void _swipe(int side) {
    // The arrow that brought a side out puts it back first.
    if (_rest != 0 && _rest != (side > 0 ? -1 : 1)) return _close();
    final List<GlassSwipeAction> actions = side > 0 ? widget.trailing : widget.leading;
    if (actions.isEmpty) return;
    _settle(-side);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _first.requestFocus();
    });
  }

  // A row with nothing to focus is a stop of its own.
  void _checkStop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _node.skipTraversal = _node.traversalDescendants.isNotEmpty;
    });
  }

  @override
  void initState() {
    super.initState();
    _checkStop();
  }

  @override
  void didUpdateWidget(GlassSwipeActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkStop();
  }

  @override
  void dispose() {
    _shift.dispose();
    _node.dispose();
    _first.dispose();
    super.dispose();
  }

  Widget _actions(BuildContext context, double shift) {
    final AppleThemeData theme = AppleTheme.of(context);
    final List<GlassSwipeAction> actions = _side(shift);
    final bool leading = shift > 0;
    // The first lies at the edge.
    final List<GlassSwipeAction> shown = _full
        ? <GlassSwipeAction>[actions.first]
        : leading
        ? actions
        : actions.reversed.toList();
    return PositionedDirectional(
      top: 0,
      bottom: 0,
      start: leading ? 0 : null,
      end: leading ? null : 0,
      width: shift.abs(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final GlassSwipeAction action in shown)
            Expanded(
              child: _ActionButton(
                action: action,
                focusNode: action == actions.first ? _first : null,
                onPressed: () => _run(action),
                style: theme.typography.footnote,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<GlassSwipeAction> all = <GlassSwipeAction>[...widget.leading, ...widget.trailing];
    final GlassSwipeAction? delete = all.where((GlassSwipeAction a) => a.destructive).firstOrNull;

    final Widget row = MergeSemantics(
      child: Semantics(
        customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
          for (final GlassSwipeAction action in all)
            CustomSemanticsAction(label: action.label): () => _run(action),
        },
        child: widget.child,
      ),
    );

    return TapRegion(
      onTapOutside: _rest == 0 ? null : (_) => _settle(0),
      child: Shortcuts(
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _SwipeIntent(rtl ? -1 : 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): _SwipeIntent(rtl ? 1 : -1),
          if (_rest != 0) const SingleActivator(LogicalKeyboardKey.escape): const DismissIntent(),
          if (delete != null) ...<ShortcutActivator, Intent>{
            const SingleActivator(LogicalKeyboardKey.delete): const _DeleteIntent(),
            const SingleActivator(LogicalKeyboardKey.backspace): const _DeleteIntent(),
          },
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            _SwipeIntent: CallbackAction<_SwipeIntent>(
              onInvoke: (_SwipeIntent intent) {
                _swipe(intent.towards);
                return null;
              },
            ),
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                _close();
                return null;
              },
            ),
            _DeleteIntent: CallbackAction<_DeleteIntent>(
              onInvoke: (_) {
                _run(delete!);
                return null;
              },
            ),
          },
          child: Focus(
            focusNode: _node,
            includeSemantics: false,
            onFocusChange: (bool focused) {
              setState(() => _ring = _node.hasPrimaryFocus);
              if (!focused && _rest != 0) _settle(0);
            },
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                _width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onHorizontalDragStart: (_) => _shift.stop(),
                  onHorizontalDragUpdate: _drag,
                  onHorizontalDragEnd: _dragEnd,
                  onHorizontalDragCancel: () => _settle(_rest),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: _ring ? Border.all(color: theme.colors.sky.line, width: 2.0) : null,
                    ),
                    child: ClipRect(
                      child: AnimatedBuilder(
                        animation: _shift,
                        child: row,
                        builder: (BuildContext context, Widget? content) {
                          final double shift = _shift.value;
                          return Stack(
                            children: <Widget>[
                              Transform.translate(
                                offset: Offset(rtl ? -shift : shift, 0),
                                child: content,
                              ),
                              if (shift.abs() > 0.5 && _side(shift).isNotEmpty)
                                _actions(context, shift),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.action,
    required this.focusNode,
    required this.onPressed,
    required this.style,
  });

  final GlassSwipeAction action;
  final FocusNode? focusNode;
  final VoidCallback onPressed;
  final TextStyle style;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _ring = false;

  @override
  Widget build(BuildContext context) {
    final GlassSwipeAction action = widget.action;
    // Deep enough for white text.
    final Color fill =
        action.color ?? (action.destructive ? const Color(0xFFC8251C) : const Color(0xFF0066D6));
    final Color ink = fill.computeLuminance() > 0.4
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    return Semantics(
      container: true,
      button: true,
      label: action.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        includeFocusSemantics: false,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool value) => setState(() => _ring = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onPressed,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: _ring ? Border.all(color: ink, width: 2.0) : null),
            child: ColoredBox(
              color: fill,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Center(
                  // Large text is made to fit the row, whose height it keeps.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (action.icon != null)
                          IconTheme.merge(
                            data: IconThemeData(color: ink, size: 18.0),
                            child: action.icon!,
                          ),
                        Text(
                          action.label,
                          maxLines: 1,
                          style: widget.style.copyWith(color: ink, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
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
