import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';
import 'glass_route.dart';

/// A height that a sheet rests at, SwiftUI's `PresentationDetent`.
@immutable
class GlassSheetDetent {
  /// A share of the room, SwiftUI's `.fraction`.
  const GlassSheetDetent.fraction(double this._fraction)
    : _height = null,
      assert(_fraction > 0 && _fraction <= 1);

  /// So many logical pixels, SwiftUI's `.height`.
  const GlassSheetDetent.height(double this._height) : _fraction = null, assert(_height > 0);

  /// Half of the room.
  static const GlassSheetDetent medium = GlassSheetDetent.fraction(0.5);

  /// All of it: the sheet then reaches the edges of the screen.
  static const GlassSheetDetent large = GlassSheetDetent.fraction(1);

  final double? _fraction;
  final double? _height;

  /// Its height where there is [room].
  double resolve(double room) => math.min(room, _height ?? room * _fraction!);

  @override
  bool operator ==(Object other) =>
      other is GlassSheetDetent && other._fraction == _fraction && other._height == _height;

  @override
  int get hashCode => Object.hash(_fraction, _height);
}

// One detent up or down.
class _StepIntent extends Intent {
  const _StepIntent(this.by);

  final int by;
}

/// The sheet of `showGlassSheet` with detents. Internal.
class GlassDetentSheet extends StatefulWidget {
  /// Creates a [GlassDetentSheet].
  const GlassDetentSheet({
    super.key,
    required this.detents,
    required this.child,
    this.initialDetent,
    this.dismissible = true,
    this.tierPolicy,
  });

  /// The heights it rests at.
  final List<GlassSheetDetent> detents;

  /// Where it starts, the lowest if `null`.
  final GlassSheetDetent? initialDetent;

  /// Whether dragging it down closes it.
  final bool dismissible;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Contents.
  final Widget child;

  @override
  State<GlassDetentSheet> createState() => _GlassDetentSheetState();
}

class _GlassDetentSheetState extends State<GlassDetentSheet> with SingleTickerProviderStateMixin {
  // The height in logical pixels, between the detents while it is dragged.
  late final AnimationController _height = AnimationController.unbounded(vsync: this);
  late GlassSheetDetent _at = widget.initialDetent ?? widget.detents.first;
  double? _room;
  bool _dragging = false;
  bool _ring = false;

  static const double _margin = 8.0;

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  // The detents from low to high.
  List<GlassSheetDetent> _sorted(double room) => <GlassSheetDetent>[...widget.detents]
    ..sort((GlassSheetDetent a, GlassSheetDetent b) => a.resolve(room).compareTo(b.resolve(room)));

  void _settle(GlassSheetDetent detent) {
    setState(() => _at = detent);
    final double to = detent.resolve(_room!);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _height.value = to;
    } else {
      _height.animateTo(
        to,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _step(int by) {
    final List<GlassSheetDetent> all = _sorted(_room!);
    _settle(all[(all.indexOf(_at) + by).clamp(0, all.length - 1)]);
  }

  void _dragEnd(DragEndDetails details) {
    _dragging = false;
    final double room = _room!;
    final List<GlassSheetDetent> all = _sorted(room);
    // Where the fling would carry it.
    final double end = _height.value - (details.primaryVelocity ?? 0) * 0.2;
    if (widget.dismissible && end < all.first.resolve(room) * 0.6) {
      Navigator.of(context).maybePop();
      return;
    }
    double off(GlassSheetDetent d) => (d.resolve(room) - end).abs();
    _settle(all.reduce((GlassSheetDetent a, GlassSheetDetent b) => off(a) <= off(b) ? a : b));
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double room =
            constraints.maxHeight - media.padding.top - media.viewInsets.bottom - 10.0;
        if (_room != room) {
          _room = room;
          if (!_dragging) {
            _height
              ..stop()
              ..value = _at.resolve(room);
          }
        }
        return AnimatedBuilder(
          animation: _height,
          builder: (BuildContext context, _) => _panel(context, theme, media, room),
        );
      },
    );
  }

  Widget _panel(BuildContext context, AppleThemeData theme, MediaQueryData media, double room) {
    final double height = _height.value.clamp(0.0, room);
    // Floating and inset when low, grown to the edges at full height.
    final double grown = ((height / room - 0.75) * 4).clamp(0.0, 1.0);
    final double inset = _margin * (1 - grown);
    final double radius = theme.radii.card;
    // At the top, the round corners below are pushed off the screen.
    final double under = media.viewInsets.bottom > 0 ? 0 : radius * grown;
    final List<GlassSheetDetent> all = _sorted(room);
    final int index = all.indexOf(_at);
    String say(int i) =>
        '${(all[i.clamp(0, all.length - 1)].resolve(room) / room * 100).round()} %';

    final Widget grabber = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.resizeUpDown,
      onShowFocusHighlight: (bool value) => setState(() => _ring = value),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
      },
      actions: <Type, Action<Intent>>{
        _StepIntent: CallbackAction<_StepIntent>(
          onInvoke: (_StepIntent intent) {
            _step(intent.by);
            return null;
          },
        ),
      },
      child: Semantics(
        container: true,
        slider: true,
        label: 'Sheet height',
        value: say(index),
        increasedValue: say(index + 1),
        decreasedValue: say(index - 1),
        onIncrease: () => _step(1),
        onDecrease: () => _step(-1),
        child: SizedBox(
          height: 30.0,
          width: 88.0,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _ring ? theme.colors.sky.line : theme.colors.label.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(999.0),
              ),
              child: const SizedBox(width: 40.0, height: 4.0),
            ),
          ),
        ),
      ),
    );

    // A stack, so that it may reach below the screen.
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: inset,
          right: inset,
          bottom: media.viewInsets.bottom + inset - under,
          // Never less than the grabber needs.
          height: math.max(56.0, height - inset) + under,
          child: GestureDetector(
            // Screen readers change the height at the grabber.
            excludeFromSemantics: true,
            onVerticalDragStart: (_) {
              _dragging = true;
              _height.stop();
            },
            onVerticalDragUpdate: (DragUpdateDetails d) =>
                _height.value = (_height.value - d.delta.dy).clamp(0.0, room),
            onVerticalDragEnd: _dragEnd,
            child: GlassEntering(
              builder: (double presence, Widget child) => GlassSurface(
                spec: theme.glass,
                tierPolicy: widget.tierPolicy,
                borderRadius: lerpDouble(radius, radius * 0.8, grown)!,
                padding: EdgeInsets.fromLTRB(20.0, 0, 20.0, 20.0 + under),
                presence: presence,
                child: child,
              ),
              child: Column(
                children: <Widget>[
                  grabber,
                  Expanded(
                    child: ClipRect(
                      child: Align(alignment: Alignment.topCenter, child: widget.child),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
