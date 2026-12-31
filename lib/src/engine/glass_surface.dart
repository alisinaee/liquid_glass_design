import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../geometry/superellipse.dart';
import '../motion/glass_spring.dart';
import '../tokens/apple_colors.dart';
import '../tokens/apple_spacing.dart';
import '../tokens/apple_theme.dart';
import 'glass_layer_group.dart';
import 'glass_optical_spec.dart';
import 'glass_renderer_tier.dart';
import 'glass_shader_registry.dart';

/// Primary adaptive 3-tier Liquid Glass surface primitive.
///
/// Automatically selects between:
/// - [GlassRendererTier.impellerShader]: Live `ImageFilter.shader` superellipse
///   SDF refraction via [GlassShaderRegistry].
/// - [GlassRendererTier.fastFallback]: Native `BackdropFilter` blur paired with
///   a procedural specular rim, tint, and hairline border.
/// - [GlassRendererTier.accessible]: High-contrast zero-blur semantic surface
///   with a crisp `1 / devicePixelRatio` hairline border.
class GlassSurface extends StatefulWidget {
  /// Creates a [GlassSurface].
  const GlassSurface({
    super.key,
    this.spec,
    this.tierPolicy,
    this.borderRadius = 38.0,
    this.cornerExponent = 5.0,
    this.padding = EdgeInsets.zero,
    this.interactive = false,
    this.draggable = false,
    this.hoverShift = 0.0,
    this.hoverScale = 0.0,
    this.hoverGlow = 0.0,
    this.hoverLens = 0.0,
    this.onPressed,
    this.semanticsLabel,
    this.focusNode,
    required this.child,
  });

  /// Optical material specification. Defaults to the enclosing [AppleTheme]
  /// glass spec or [GlassOpticalSpec.resWebDefault].
  final GlassOpticalSpec? spec;

  /// Tier resolution policy override. Inherits from [GlassLayerGroup] or
  /// [AppleTheme] when omitted.
  final GlassTierPolicy? tierPolicy;

  /// Continuous superellipse corner radius in logical pixels.
  final double borderRadius;

  /// Superellipse corner exponent (`2.0` circle, `5.0` continuous squircle).
  final double cornerExponent;

  /// Inner padding applied around [child].
  final EdgeInsetsGeometry padding;

  /// Enables hover, focus ring, and activation feedback even when [onPressed]
  /// is null.
  final bool interactive;

  /// Enables elastic rubber-band dragging that springs back on release.
  final bool draggable;

  /// Maximum magnetic pointer shift in logical pixels while hovered.
  final double hoverShift;

  /// Fractional scale swell while hovered (e.g. `0.02` = +2%).
  final double hoverScale;

  /// Pointer-tracking interior sheen glow intensity (`0.0`..`1.0`).
  final double hoverGlow;

  /// Pointer micro-lens strength passed to Tier 1 shader.
  final double hoverLens;

  /// Optional tap / keyboard activation callback.
  final VoidCallback? onPressed;

  /// Optional accessibility label announced for the surface.
  final String? semanticsLabel;

  /// Optional external [FocusNode] for keyboard navigation.
  final FocusNode? focusNode;

  /// Content displayed inside the glass surface.
  final Widget child;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface>
    with TickerProviderStateMixin {
  FocusNode? _ownedFocusNode;
  AnimationController? _springControllerX;
  AnimationController? _springControllerY;

  ui.FragmentShader? _activeShader;
  bool _shaderRequestIssued = false;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  Offset _pointerLocal = Offset.zero;
  Offset _dragRaw = Offset.zero;
  Offset _dragOffset = Offset.zero;
  Size _lastSize = Size.zero;
  GlassRendererTier _resolvedTier = GlassRendererTier.fastFallback;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  bool get _isInteractive => widget.interactive || widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _springControllerX = AnimationController.unbounded(vsync: this)
      ..addListener(_syncSpringOffset);
    _springControllerY = AnimationController.unbounded(vsync: this)
      ..addListener(_syncSpringOffset);
    if (_isInteractive) {
      _effectiveFocusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void didUpdateWidget(GlassSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChanged);
      if (_isInteractive) {
        _effectiveFocusNode.addListener(_onFocusChanged);
      }
    } else if (_isInteractive !=
        (oldWidget.interactive || oldWidget.onPressed != null)) {
      if (_isInteractive) {
        _effectiveFocusNode.addListener(_onFocusChanged);
      } else {
        _effectiveFocusNode.removeListener(_onFocusChanged);
      }
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChanged);
    _ownedFocusNode?.dispose();
    _springControllerX?.dispose();
    _springControllerY?.dispose();
    _activeShader?.dispose();
    _activeShader = null;
    super.dispose();
  }

  void _onFocusChanged() {
    final bool hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _focused && mounted) {
      setState(() {
        _focused = hasFocus;
      });
    }
  }

  void _syncSpringOffset() {
    if (!mounted) {
      return;
    }
    setState(() {
      _dragOffset = Offset(
        _springControllerX?.value ?? 0.0,
        _springControllerY?.value ?? 0.0,
      );
    });
  }

  void _ensureShaderRequested() {
    if (_shaderRequestIssued || !ui.ImageFilter.isShaderFilterSupported) {
      return;
    }
    if (GlassShaderRegistry.isLoaded || GlassShaderRegistry.hasFailed) {
      return;
    }
    _shaderRequestIssued = true;
    unawaited(
      GlassShaderRegistry.load().then((ui.FragmentProgram? program) {
        if (mounted && program != null) {
          setState(() {});
        }
      }),
    );
  }

  void _onPanStart(DragStartDetails details) {
    _springControllerX?.stop();
    _springControllerY?.stop();
    _dragRaw = Offset.zero;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    _dragRaw += details.delta;
    final Offset banded = Offset(
      rubberBand(_dragRaw.dx, 48.0),
      rubberBand(_dragRaw.dy, 48.0),
    );
    setState(() {
      _dragOffset = banded;
    });
  }

  void _onPanEnd(DragEndDetails details, bool reduceMotion) {
    if (reduceMotion) {
      setState(() {
        _dragRaw = Offset.zero;
        _dragOffset = Offset.zero;
      });
      return;
    }
    final Offset velocity = details.velocity.pixelsPerSecond;
    final GlassSpring springX = GlassSpring(
      start: _dragOffset.dx,
      end: 0.0,
      velocity: velocity.dx * 0.08,
      frequency: 3.1,
      dampingRatio: 0.84,
    );
    final GlassSpring springY = GlassSpring(
      start: _dragOffset.dy,
      end: 0.0,
      velocity: velocity.dy * 0.08,
      frequency: 3.1,
      dampingRatio: 0.84,
    );
    _dragRaw = Offset.zero;
    unawaited(_springControllerX?.animateWith(springX));
    unawaited(_springControllerY?.animateWith(springY));
  }

  void _activate() {
    widget.onPressed?.call();
  }

  ui.ImageFilter? _buildTier1Filter({
    required GlassOpticalSpec spec,
    required Size size,
    required Offset? lightOverride,
    required double dpr,
  }) {
    if (!ui.ImageFilter.isShaderFilterSupported ||
        !GlassShaderRegistry.isLoaded) {
      return null;
    }
    _activeShader ??= GlassShaderRegistry.createShader();
    final ui.FragmentShader? shader = _activeShader;
    if (shader == null) {
      return null;
    }
    spec.applyToShader(
      shader,
      size: size,
      cornerRadius: widget.borderRadius,
      lightDirectionOverride: lightOverride,
      pointerPosition: _hovered ? _pointerLocal : null,
      glowStrength: _hovered ? widget.hoverGlow : 0.0,
      hoverLens: _hovered ? widget.hoverLens : 0.0,
      devicePixelRatio: dpr,
    );
    final ui.ImageFilter shaderFilter = ui.ImageFilter.shader(shader);
    if (spec.blurSigma > 0.01) {
      return ui.ImageFilter.compose(
        outer: shaderFilter,
        inner: ui.ImageFilter.blur(
          sigmaX: spec.blurSigma,
          sigmaY: spec.blurSigma,
        ),
      );
    }
    return shaderFilter;
  }

  Offset _computeHoverShift(Size size) {
    if (!_hovered || widget.hoverShift <= 0.0 || size.isEmpty) {
      return Offset.zero;
    }
    final double nx =
        ((_pointerLocal.dx / size.width) * 2.0 - 1.0).clamp(-1.0, 1.0);
    final double ny =
        ((_pointerLocal.dy / size.height) * 2.0 - 1.0).clamp(-1.0, 1.0);
    return Offset(nx * widget.hoverShift, ny * widget.hoverShift);
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData? theme = AppleTheme.maybeOf(context);
    final GlassLayerGroupData? group = GlassLayerGroup.maybeOf(context);
    final MediaQueryData? mediaQuery = MediaQuery.maybeOf(context);

    final AppleColorScheme colors = theme?.colors ?? AppleColorScheme.resWeb;
    final GlassOpticalSpec spec =
        widget.spec ?? theme?.glass ?? GlassOpticalSpec.resWebDefault;
    final GlassTierPolicy policy = widget.tierPolicy ??
        group?.tierPolicy ??
        theme?.tierPolicy ??
        const GlassTierPolicy();

    final bool highContrast = mediaQuery?.highContrast ?? false;
    final bool reduceMotion = mediaQuery?.disableAnimations ?? false;
    final double dpr = mediaQuery?.devicePixelRatio ?? 1.0;

    if (policy.forcedTier != GlassRendererTier.accessible &&
        policy.forcedTier != GlassRendererTier.fastFallback) {
      _ensureShaderRequested();
    }

    final GlassRendererTier resolvedTier = policy.resolve(
      impellerAvailable: ui.ImageFilter.isShaderFilterSupported,
      shaderLoaded: GlassShaderRegistry.isLoaded,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      reduceTransparency: false,
    );
    _resolvedTier = resolvedTier;

    final Offset lightDir = group?.sharedLightDirection ?? spec.lightDirection;
    final double hairline = AppleSpacing.hairline(dpr);

    final Widget innerChild = Padding(
      padding: widget.padding,
      child: widget.child,
    );

    Widget content = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(
          constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : _lastSize.width,
          constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : _lastSize.height,
        );
        final Size safeSize = size.isEmpty ? const Size(240.0, 120.0) : size;
        _lastSize = safeSize;

        return _buildSurfaceLayer(
          context: context,
          tier: resolvedTier,
          spec: spec,
          colors: colors,
          size: safeSize,
          lightDir: lightDir,
          hairline: hairline,
          dpr: dpr,
          child: innerChild,
        );
      },
    );

    final Offset shift =
        reduceMotion ? Offset.zero : _computeHoverShift(_lastSize);
    final double targetScale = reduceMotion
        ? 1.0
        : (_pressed ? 0.985 : (_hovered ? 1.0 + widget.hoverScale : 1.0));

    if (!reduceMotion &&
        (widget.hoverScale > 0.0 || widget.hoverShift > 0.0 || _pressed)) {
      content = AnimatedScale(
        scale: targetScale,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: content,
      );
    }

    final Offset totalOffset = _dragOffset + shift;
    if (totalOffset != Offset.zero) {
      content = Transform.translate(
        offset: totalOffset,
        child: content,
      );
    }

    if (widget.draggable) {
      content = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: (DragEndDetails details) => _onPanEnd(details, reduceMotion),
        child: content,
      );
    }

    if (_isInteractive) {
      content = MouseRegion(
        cursor: widget.onPressed != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (PointerEnterEvent event) {
          setState(() {
            _hovered = true;
            _pointerLocal = event.localPosition;
          });
        },
        onHover: (PointerHoverEvent event) {
          if (_hovered) {
            setState(() {
              _pointerLocal = event.localPosition;
            });
          }
        },
        onExit: (_) {
          setState(() {
            _hovered = false;
          });
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onPressed == null
              ? null
              : (_) => setState(() => _pressed = true),
          onTapCancel: widget.onPressed == null
              ? null
              : () => setState(() => _pressed = false),
          onTapUp: widget.onPressed == null
              ? null
              : (_) => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: FocusableActionDetector(
            focusNode: _effectiveFocusNode,
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            },
            actions: <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  _activate();
                  return null;
                },
              ),
            },
            child: content,
          ),
        ),
      );
    }

    if (widget.semanticsLabel != null || widget.onPressed != null) {
      content = Semantics(
        label: widget.semanticsLabel,
        button: widget.onPressed != null,
        focusable: _isInteractive,
        focused: _focused,
        onTap: widget.onPressed,
        child: content,
      );
    }

    return content;
  }

  Widget _buildSurfaceLayer({
    required BuildContext context,
    required GlassRendererTier tier,
    required GlassOpticalSpec spec,
    required AppleColorScheme colors,
    required Size size,
    required Offset lightDir,
    required double hairline,
    required double dpr,
    required Widget child,
  }) {
    final SuperellipseBorder shape = SuperellipseBorder(
      radius: widget.borderRadius,
      cornerExponent: widget.cornerExponent,
    );

    final Color focusRingColor = colors.sky.line;

    // Tier 3: Accessible high-contrast zero-blur surface.
    if (tier == GlassRendererTier.accessible) {
      final Color borderColor = _focused
          ? focusRingColor
          : colors.separator
              .withValues(alpha: math.max(colors.separator.a, 0.72));
      return ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.elevatedBackground,
            shape: shape.copyWith(
              side: BorderSide(
                color: borderColor,
                width: _focused ? 2.0 : hairline,
              ),
            ),
          ),
          child: child,
        ),
      );
    }

    // Tier 1: Impeller shader filter when supported & loaded; gracefully falls
    // back to Tier 2 blur if the runtime backend does not support shaders.
    ui.ImageFilter? filter;
    if (tier == GlassRendererTier.impellerShader) {
      filter = _buildTier1Filter(
        spec: spec,
        size: size,
        lightOverride: lightDir,
        dpr: dpr,
      );
    }
    filter ??= ui.ImageFilter.blur(
      sigmaX: math.max(0.0, spec.blurSigma),
      sigmaY: math.max(0.0, spec.blurSigma),
    );

    final bool shaderActive = tier == GlassRendererTier.impellerShader &&
        ui.ImageFilter.isShaderFilterSupported &&
        GlassShaderRegistry.isLoaded;

    return RepaintBoundary(
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: filter,
          child: CustomPaint(
            foregroundPainter: _GlassRimPainter(
              radius: widget.borderRadius,
              cornerExponent: widget.cornerExponent,
              spec: spec,
              lightDirection: lightDir,
              hairlineWidth: hairline,
              pointerLocal: _hovered ? _pointerLocal : null,
              glowStrength: _hovered ? widget.hoverGlow : 0.0,
              focused: _focused,
              focusRingColor: focusRingColor,
              skipBaseTint: shaderActive,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<GlassRendererTier>('resolvedTier', _resolvedTier),
    );
    properties.add(DoubleProperty('borderRadius', widget.borderRadius));
    properties.add(DoubleProperty('cornerExponent', widget.cornerExponent));
    properties.add(FlagProperty('interactive',
        value: _isInteractive, ifTrue: 'interactive'));
    properties.add(FlagProperty('hovered', value: _hovered, ifTrue: 'hovered'));
    properties.add(FlagProperty('focused', value: _focused, ifTrue: 'focused'));
  }
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.radius,
    required this.cornerExponent,
    required this.spec,
    required this.lightDirection,
    required this.hairlineWidth,
    required this.pointerLocal,
    required this.glowStrength,
    required this.focused,
    required this.focusRingColor,
    required this.skipBaseTint,
  });

  final double radius;
  final double cornerExponent;
  final GlassOpticalSpec spec;
  final Offset lightDirection;
  final double hairlineWidth;
  final Offset? pointerLocal;
  final double glowStrength;
  final bool focused;
  final Color focusRingColor;
  final bool skipBaseTint;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Path path = SuperellipsePath.build(
      rect,
      radius: radius,
      cornerExponent: cornerExponent,
    );

    if (!skipBaseTint) {
      final double absTint = spec.tint.abs().clamp(0.0, 1.0);
      if (absTint > 0.001) {
        final Color tintBase = spec.tint >= 0.0
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000);
        // Scale down raw optical tint for clean legibility over BackdropFilter.
        final double alpha = (absTint * 0.42).clamp(0.0, 0.55);
        canvas.drawPath(
            path, Paint()..color = tintBase.withValues(alpha: alpha));
      }

      // Directional + far-side specular rim gradient.
      final Alignment begin = Alignment(lightDirection.dx, lightDirection.dy);
      final Alignment end = Alignment(-lightDirection.dx, -lightDirection.dy);
      final double rimAlpha = (spec.rimStrength * 0.45).clamp(0.0, 0.75);
      final double farAlpha = (rimAlpha * spec.lightFar).clamp(0.0, 0.55);

      final Paint rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(hairlineWidth, spec.rimWidth)
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: <Color>[
            Color.fromRGBO(255, 255, 255, rimAlpha),
            const Color.fromRGBO(255, 255, 255, 0.06),
            Color.fromRGBO(255, 255, 255, farAlpha),
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ).createShader(rect);
      canvas.drawPath(path, rimPaint);

      // Pointer sheen glow inside the surface.
      if (pointerLocal != null && glowStrength > 0.001) {
        final double glowRadius = math.max(size.shortestSide * 0.85, 80.0);
        final Paint glowPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment(
              (pointerLocal!.dx / math.max(size.width, 1.0)) * 2.0 - 1.0,
              (pointerLocal!.dy / math.max(size.height, 1.0)) * 2.0 - 1.0,
            ),
            radius: glowRadius / math.max(size.longestSide, 1.0),
            colors: <Color>[
              Color.fromRGBO(
                  255, 255, 255, (glowStrength * 0.35).clamp(0.0, 0.4)),
              const Color.fromRGBO(255, 255, 255, 0.0),
            ],
          ).createShader(rect);
        canvas.drawPath(path, glowPaint);
      }
    }

    if (focused) {
      final Paint focusPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = focusRingColor;
      canvas.drawPath(path, focusPaint);
    }
  }

  @override
  bool shouldRepaint(_GlassRimPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.cornerExponent != cornerExponent ||
      oldDelegate.spec != spec ||
      oldDelegate.lightDirection != lightDirection ||
      oldDelegate.hairlineWidth != hairlineWidth ||
      oldDelegate.pointerLocal != pointerLocal ||
      oldDelegate.glowStrength != glowStrength ||
      oldDelegate.focused != focused ||
      oldDelegate.focusRingColor != focusRingColor ||
      oldDelegate.skipBaseTint != skipBaseTint;
}
