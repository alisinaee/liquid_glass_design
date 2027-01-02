import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// Pushes a modal glass overlay that keeps the caller's theme and direction.
/// Escape and the back button close it, and focus returns. Internal.
Future<T?> showGlassRoute<T>({
  required BuildContext context,
  required String barrierLabel,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0x73000000),
  Alignment scaleAlignment = Alignment.center,
  bool useRootNavigator = true,
}) {
  final AppleThemeData theme = AppleTheme.of(context);
  final TextDirection direction = Directionality.of(context);
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: barrierColor,
    transitionDuration: glassEntranceDuration(context, const Duration(milliseconds: 220)),
    pageBuilder: (BuildContext routeContext, _, _) => AppleTheme(
      data: theme,
      child: Directionality(
        textDirection: direction,
        child: GlassTextDefaults(child: Builder(builder: builder)),
      ),
    ),
    transitionBuilder: (BuildContext context, Animation<double> animation, _, Widget child) {
      final Animation<double> curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return ScaleTransition(
        alignment: scaleAlignment,
        scale: curved.drive(Tween<double>(begin: 0.94, end: 1.0)),
        child: GlassEntrance(animation: curved, child: child),
      );
    },
  );
}

/// How long an overlay takes to come or go: no time at all, so that nothing
/// moves, when animations are turned off. Internal.
Duration glassEntranceDuration(BuildContext context, Duration normal) =>
    (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : normal;

/// Lets the panel of an overlay below appear by [animation]. Glass must not be
/// faded from above, where it loses what lies behind it. Internal.
class GlassEntrance extends InheritedWidget {
  /// Creates a [GlassEntrance].
  const GlassEntrance({super.key, required this.animation, required super.child});

  /// From gone (`0.0`) to there (`1.0`), or `null` for a panel that just is there.
  final Animation<double>? animation;

  @override
  bool updateShouldNotify(GlassEntrance oldWidget) => oldWidget.animation != animation;
}

/// Builds the glass of a panel with the presence of the nearest [GlassEntrance]
/// and fades only what lies on it. Internal.
class GlassEntering extends StatelessWidget {
  /// Creates a [GlassEntering].
  const GlassEntering({super.key, required this.builder, required this.child});

  /// Builds the glass around [child].
  final Widget Function(double presence, Widget child) builder;

  /// Content of the panel.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double>? animation = context
        .dependOnInheritedWidgetOfExactType<GlassEntrance>()
        ?.animation;
    if (animation == null) return builder(1.0, child);
    // Panels inside this one are already there.
    final Widget content = GlassEntrance(
      animation: null,
      child: FadeTransition(opacity: animation, alwaysIncludeSemantics: true, child: child),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, _) => builder(animation.value.clamp(0.0, 1.0), content),
    );
  }
}

/// The text style of what is put over the screen. Nothing above an overlay sets
/// one in an app without a `Material`, and Flutter then underlines all text.
class GlassTextDefaults extends StatelessWidget {
  /// Creates a [GlassTextDefaults].
  const GlassTextDefaults({super.key, required this.child});

  /// Content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return DefaultTextStyle(
      style: theme.typography.body.copyWith(
        color: theme.colors.label,
        decoration: TextDecoration.none,
      ),
      child: child,
    );
  }
}

/// Puts a panel below or above [anchor], kept on the screen. Internal.
class GlassAnchorLayout extends SingleChildLayoutDelegate {
  /// Lines the panel up with the start of the anchor, or with its middle if [centered].
  const GlassAnchorLayout(
    this.anchor,
    this.safe,
    this.below,
    this.direction, {
    this.centered = false,
  });

  final Rect anchor;
  final EdgeInsets safe;
  final bool below;
  final TextDirection direction;
  final bool centered;

  static const double _gap = 6.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double room = below
        ? constraints.maxHeight - safe.bottom - anchor.bottom - _gap
        : anchor.top - safe.top - _gap;
    return BoxConstraints(
      maxWidth: math.max(0, constraints.maxWidth - safe.horizontal),
      maxHeight: math.max(44, room),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double start = centered
        ? anchor.center.dx - childSize.width / 2
        : direction == TextDirection.ltr
        ? anchor.left
        : anchor.right - childSize.width;
    final double x = start.clamp(
      safe.left,
      math.max(safe.left, size.width - safe.right - childSize.width),
    );
    final double y = below ? anchor.bottom + _gap : anchor.top - _gap - childSize.height;
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(GlassAnchorLayout old) =>
      old.anchor != anchor ||
      old.safe != safe ||
      old.below != below ||
      old.direction != direction ||
      old.centered != centered;
}
