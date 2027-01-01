import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_overlays.dart';
import 'glass_pressable.dart';
import 'glass_route.dart';

/// A button that pulls down a [GlassContextMenu] anchored to itself. On its
/// own it is a glass capsule; inside glass it is a plain item.
class GlassMenuButton extends StatelessWidget {
  /// Creates a [GlassMenuButton].
  const GlassMenuButton({
    super.key,
    required this.items,
    required this.child,
    required this.semanticsLabel,
    this.menuWidth = 232.0,
    this.enabled = true,
    this.tierPolicy,
    this.spec,
    this.focusNode,
    this.enableHaptics = true,
  });

  /// Menu entries; the menu closes before an entry's callback runs.
  final List<GlassMenuItem> items;

  /// Icon or text of the button.
  final Widget child;

  /// Accessibility label of the button.
  final String semanticsLabel;

  /// Width of the menu, narrowed on small screens.
  final double menuWidth;

  /// Whether the menu can be opened.
  final bool enabled;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  void _open(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final RenderBox button = context.findRenderObject()! as RenderBox;
    final RenderBox overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final Rect anchor = button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    final bool below = anchor.center.dy < overlay.size.height / 2;

    showGlassRoute<void>(
      context: context,
      barrierLabel: 'Dismiss menu',
      barrierColor: const Color(0x00000000),
      scaleAlignment: Alignment(
        (anchor.center.dx / overlay.size.width) * 2 - 1,
        (anchor.center.dy / overlay.size.height) * 2 - 1,
      ),
      builder: (BuildContext menuContext) {
        final EdgeInsets safe = MediaQuery.paddingOf(menuContext) + const EdgeInsets.all(8.0);
        return CustomSingleChildLayout(
          delegate: _MenuLayout(anchor, safe, below, Directionality.of(menuContext)),
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            child: FocusScope(
              autofocus: true,
              child: SingleChildScrollView(
                child: GlassContextMenu(
                  width: math.min(menuWidth, MediaQuery.sizeOf(menuContext).width - 16.0),
                  tierPolicy: tierPolicy,
                  spec: spec,
                  items: <GlassMenuItem>[
                    for (final GlassMenuItem item in items)
                      GlassMenuItem(
                        label: item.label,
                        icon: item.icon,
                        destructive: item.destructive,
                        onSelected: () {
                          Navigator.of(menuContext).pop();
                          item.onSelected();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassPlate(
      radius: theme.radii.pill,
      tierPolicy: tierPolicy,
      spec: spec,
      // The builder gives the render box of this button to anchor the menu to.
      child: Builder(
        builder: (BuildContext anchor) => GlassPressable(
          onPressed: enabled ? () => _open(anchor) : null,
          semanticsLabel: semanticsLabel,
          focusNode: focusNode,
          enableHaptics: enableHaptics,
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: IconTheme.merge(
            data: IconThemeData(color: theme.colors.label, size: 19.0),
            child: DefaultTextStyle.merge(
              style: theme.typography.subheadline.copyWith(
                color: theme.colors.label,
                fontWeight: FontWeight.w600,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchor, this.safe, this.below, this.direction);

  final Rect anchor;
  final EdgeInsets safe;
  final bool below;
  final TextDirection direction;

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
    final double start = direction == TextDirection.ltr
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
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor || old.safe != safe || old.below != below || old.direction != direction;
}
