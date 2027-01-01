import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_knob.dart';

/// Apple HIG Liquid Glass toggle switch.
///
/// When [onChanged] is `null`, the switch renders in a disabled state and does
/// not attach gesture recognizers so ancestor tap handlers still receive taps.
class GlassSwitch extends StatefulWidget {
  /// Creates a [GlassSwitch].
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.tierPolicy,
    this.semanticsLabel,
    this.focusNode,
    this.enableHaptics = true,
  });

  /// Whether the switch is currently toggled on.
  final bool value;

  /// Callback invoked when toggled; `null` disables the switch cleanly.
  final ValueChanged<bool>? onChanged;

  /// Optional active track color override.
  final Color? activeColor;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional accessibility label.
  final String? semanticsLabel;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Whether to trigger light haptic feedback when toggled.
  final bool enableHaptics;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch> {
  bool _touched = false;

  bool get value => widget.value;
  ValueChanged<bool>? get onChanged => widget.onChanged;

  void _touch(bool touched) {
    if (mounted && _touched != touched) setState(() => _touched = touched);
  }

  static const double _width = 52.0;
  static const double _height = 31.0;
  static const double _thumbSize = 27.0;
  static const double _inset = 2.0;

  void _toggle() {
    final ValueChanged<bool>? callback = onChanged;
    if (callback == null) {
      return;
    }
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    callback(!value);
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = onChanged != null;
    final MediaQueryData? mq = MediaQuery.maybeOf(context);
    final bool reduceMotion = mq?.disableAnimations ?? false;
    final bool accessible =
        (widget.tierPolicy ?? theme.tierPolicy).resolve(
          impellerAvailable: false,
          shaderLoaded: false,
          highContrast: mq?.highContrast ?? false,
          reduceMotion: reduceMotion,
          reduceTransparency: false,
        ) ==
        GlassRendererTier.accessible;

    final Color active = widget.activeColor ?? theme.colors.green.plate;
    final Color inactiveTrack = theme.brightness == Brightness.dark
        ? (accessible ? const Color(0xFF3A3A3C) : const Color(0x47FFFFFF))
        : (accessible ? const Color(0xFFD1D1D6) : const Color(0x28000000));

    final Color trackColor = value ? active : inactiveTrack;
    final Color borderColor = value
        ? const Color(0x33FFFFFF)
        : (theme.brightness == Brightness.dark ? const Color(0x3DFFFFFF) : const Color(0x1F000000));

    final Widget visual = AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: _width,
      height: _height,
      decoration: ShapeDecoration(
        color: trackColor,
        shape: SuperellipseBorder(
          radius: _height / 2,
          side: BorderSide(color: borderColor, width: accessible ? 1.25 : 0.75),
        ),
      ),
      child: AnimatedAlign(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: GlassKnob(
            size: _thumbSize,
            touched: _touched,
            before: trackColor,
            after: trackColor,
            band: 0.74,
            reduceMotion: reduceMotion,
          ),
        ),
      ),
    );

    final Widget semanticVisual = Semantics(
      label: widget.semanticsLabel,
      toggled: value,
      enabled: enabled,
      onTap: enabled ? _toggle : null,
      child: enabled ? visual : Opacity(opacity: 0.45, child: visual),
    );

    // Crucial: when disabled, do NOT attach GestureDetector/MouseRegion so
    // ancestor tap handlers receive pointer events cleanly.
    if (!enabled) {
      return semanticVisual;
    }

    return FocusableActionDetector(
      focusNode: widget.focusNode,
      mouseCursor: SystemMouseCursors.click,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _toggle();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        onTapDown: (_) => _touch(true),
        onTapUp: (_) => _touch(false),
        onTapCancel: () => _touch(false),
        child: semanticVisual,
      ),
    );
  }
}
