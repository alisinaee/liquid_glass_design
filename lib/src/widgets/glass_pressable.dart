import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../engine/glass_tilt.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';

/// A plain, non-glass touch target for items that lie on glass: hover, press
/// and focus are shown by a highlight. Internal to the package.
class GlassPressable extends StatefulWidget {
  /// Creates a [GlassPressable].
  const GlassPressable({
    super.key,
    required this.onPressed,
    required this.child,
    this.semanticsLabel,
    this.selected,
    this.fill,
    this.radius,
    this.padding = EdgeInsets.zero,
    this.minSize = 44.0,
    this.focusNode,
    this.autofocus = false,
    this.enableHaptics = true,
  });

  /// Called on tap, Enter or Space; `null` disables the target.
  final VoidCallback? onPressed;

  /// Content.
  final Widget child;

  /// Replaces the child's own semantics when set.
  final String? semanticsLabel;

  /// Selected state exposed to screen readers.
  final bool? selected;

  /// Resting background.
  final Color? fill;

  /// Corner radius of the highlight.
  final double? radius;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Smallest width and height.
  final double minSize;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  @override
  State<GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<GlassPressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _ring = false;
  bool _focused = false;

  void _press() {
    final VoidCallback? onPressed = widget.onPressed;
    if (onPressed == null) {
      return;
    }
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    onPressed();
  }

  void _setPressed(bool value) {
    if (mounted && _pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = widget.onPressed != null;
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final bool dark = theme.brightness == Brightness.dark;

    Color fill = widget.fill ?? const Color(0x00000000);
    if (enabled && (_pressed || _hovered || _ring)) {
      final Color wash = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
      fill = Color.alphaBlend(wash.withValues(alpha: _pressed ? 0.18 : 0.09), fill);
    }
    final BorderSide side = _ring
        ? BorderSide(color: theme.colors.sky.line, width: 2.0)
        : contrast && widget.selected == true
        ? BorderSide(color: theme.colors.label, width: 1.5)
        : BorderSide.none;

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      focusable: enabled,
      focused: _focused,
      label: widget.semanticsLabel,
      excludeSemantics: widget.semanticsLabel != null,
      onTap: enabled ? _press : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        includeFocusSemantics: false,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (bool value) => setState(() => _ring = value),
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onFocusChange: (bool value) => setState(() => _focused = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _press();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: enabled ? _press : null,
          child: Opacity(
            opacity: enabled ? 1.0 : 0.4,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: widget.minSize, minHeight: widget.minSize),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: fill,
                  shape: SuperellipseBorder(radius: widget.radius ?? theme.radii.pill, side: side),
                ),
                child: Padding(
                  padding: widget.padding,
                  child: Center(widthFactor: 1.0, heightFactor: 1.0, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [GlassSurface], or a plain tinted shape when it already lies on glass,
/// because glass never lies on glass. Internal to the package.
class GlassPlate extends StatelessWidget {
  /// Creates a [GlassPlate].
  const GlassPlate({
    super.key,
    required this.child,
    required this.radius,
    this.padding = EdgeInsets.zero,
    this.tierPolicy,
    this.spec,
    this.tilt,
  });

  /// Content.
  final Widget child;

  /// Corner radius.
  final double radius;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// See [GlassSurface.tilt].
  final GlassTilt? tilt;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    if (context.findAncestorWidgetOfExactType<GlassSurface>() == null) {
      return GlassSurface(
        spec: spec ?? theme.glass,
        tierPolicy: tierPolicy,
        borderRadius: radius,
        padding: padding,
        tilt: tilt,
        child: child,
      );
    }
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0x1AFFFFFF)
            : const Color(0x0F000000),
        shape: SuperellipseBorder(
          radius: radius,
          side: contrast ? BorderSide(color: theme.colors.label) : BorderSide.none,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
