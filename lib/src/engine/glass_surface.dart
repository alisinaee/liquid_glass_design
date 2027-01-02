import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../geometry/glass_shape.dart';
import '../geometry/superellipse.dart';
import '../motion/glass_body.dart';
import '../tokens/apple_colors.dart';
import '../tokens/apple_spacing.dart';
import '../tokens/apple_theme.dart';
import 'glass_glow.dart';
import 'glass_layer_group.dart';
import 'glass_light.dart';
import 'glass_merge.dart';
import 'glass_merge_model.dart';
import 'glass_optical_spec.dart';
import 'glass_render.dart';
import 'glass_renderer_tier.dart';
import 'glass_scene.dart';
import 'glass_shader_registry.dart';
import 'glass_tilt.dart';

/// A piece of Liquid Glass with [child] on it.
///
/// It bends, blurs and tints what lies behind it, catches light on its rim and throws a shadow.
/// The best renderer that works is picked by itself, see [GlassRendererTier]: on the web and with
/// Skia, put a `GlassScene` around it to get the same bending light as with Impeller.
///
/// Do not put it into an `Opacity`: a layer of its own hides from glass what lies behind. Let it
/// appear with [presence] instead.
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
    this.reactsToTouch = false,
    this.draggable = false,
    this.hoverShift = 0.0,
    this.hoverScale = 0.0,
    this.hoverGlow = 0.0,
    this.hoverLens = 0.0,
    this.presence = 1.0,
    this.thickness,
    this.stretch = 1.0,
    this.float = 0.0,
    this.floatPhase = 1.0,
    this.clipBehavior = Clip.antiAlias,
    this.onPressed,
    this.semanticsLabel,
    this.focusNode,
    this.tint,
    this.tilt,
    this.glassId,
    this.glassUnion,
    this.glassTransition = GlassTransition.matchedGeometry,
    required this.child,
  });

  /// A colour in the glass, the counterpart of SwiftUI's `Glass.tint`. Its alpha says how strong
  /// it is. What lies behind still shows through, light and dark. With more than a light tint,
  /// text and icons in [child] that name no colour become white or black, whichever reads better.
  final Color? tint;

  /// Turns the glass in space towards the pointer or finger, like a real object, see
  /// [GlassTilt]. Off if `null`. Inside a `GlassMerge` the glass stays flat.
  ///
  /// The lifted glass keeps its place in the paint order and its box for hover and layout. It
  /// grows by a few percent: where it may reach over a neighbour, paint it after that one, for
  /// example last in a `Stack`. Use `GlassDepth` for content that floats above its face.
  final GlassTilt? tilt;

  /// Who this glass is inside a `GlassMerge`, the counterpart of `glassEffectID`. A surface with
  /// the same id elsewhere is the same glass, which flows there. Ids are unique in a
  /// `GlassMerge`. Without one the surface is known by its place in the widget tree.
  final Object? glassId;

  /// Surfaces with the same value in a `GlassMerge` are one shape, however far apart they are:
  /// the box around them all, with the corners of the first. The counterpart of
  /// `glassEffectUnion`.
  final Object? glassUnion;

  /// How it comes and goes inside a `GlassMerge`, the counterpart of `glassEffectTransition`.
  final GlassTransition glassTransition;

  /// Optical material specification. Defaults to the enclosing [AppleTheme]
  /// glass spec or [GlassOpticalSpec.resWebDefault].
  final GlassOpticalSpec? spec;

  /// Tier resolution policy override. Inherits from [GlassLayerGroup] or
  /// [AppleTheme] when omitted.
  final GlassTierPolicy? tierPolicy;

  /// Corner radius in logical pixels. The corners look as round as circles of this radius.
  final double borderRadius;

  /// Superellipse corner exponent (`2.0` circle, `5.0` continuous squircle).
  final double cornerExponent;

  /// Inner padding applied around [child].
  final EdgeInsetsGeometry padding;

  /// Enables hover, focus ring, and activation feedback even when [onPressed]
  /// is null.
  final bool interactive;

  /// Gives way and glows under a finger, without taking the tap or the focus from what lies on
  /// it. [onPressed] does so by itself.
  final bool reactsToTouch;

  /// Lets it be pulled like jelly. It swings back when let go.
  final bool draggable;

  /// Maximum magnetic pointer shift in logical pixels while hovered.
  final double hoverShift;

  /// Fractional scale swell while hovered (e.g. `0.02` = +2%).
  final double hoverScale;

  /// Pointer-tracking interior sheen glow intensity (`0.0`..`1.0`).
  final double hoverGlow;

  /// How strongly the glass magnifies under the pointer (`0.0`..`1.0`).
  final double hoverLens;

  /// How far the glass has appeared (`0.0`..`1.0`). It comes and goes by its lens, not only by
  /// fading. [child] is not faded.
  final double presence;

  /// The size in logical pixels that its thickness goes by, its own shorter side if `null`.
  /// Give neighbours the same value and they bend light and throw shadows alike.
  final double? thickness;

  /// How far it stretches while it is pulled. `1.0` is the usual jelly, `0.0` is stiff.
  final double stretch;

  /// How far it floats up and down in logical pixels.
  final double float;

  /// Shifts the floating, so that neighbours do not move in step.
  final double floatPhase;

  /// Whether [child] is cut off at the outline of the glass.
  final Clip clipBehavior;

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

class _GlassSurfaceState extends State<GlassSurface> with SingleTickerProviderStateMixin {
  final GlassBody _body = GlassBody();
  final GlassLight _ownLight = GlassLight();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  FocusNode? _ownNode;
  bool _focused = false;
  bool _hovered = false;
  bool _calm = false;
  bool _waves = false;
  bool _asked = false;
  GlassTilt? _tilt;
  ValueListenable<Offset>? _device;
  Offset _from = Offset.zero;
  GlassRendererTier _tier = GlassRendererTier.fastFallback;

  bool get _isInteractive => widget.interactive || widget.onPressed != null;
  bool get _feelsPointer =>
      _isInteractive ||
      widget.hoverShift != 0 ||
      widget.hoverScale != 0 ||
      widget.hoverGlow != 0 ||
      widget.hoverLens != 0 ||
      widget.tilt != null;
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _follow();
  }

  @override
  void didUpdateWidget(GlassSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tilt == null && oldWidget.tilt != null) _body.lieFlat();
    _follow();
  }

  // The tilt that the app gets from its sensors.
  void _follow() {
    final ValueListenable<Offset>? device = widget.tilt?.device;
    if (device == _device) return;
    _device?.removeListener(_lean);
    _device = device?..addListener(_lean);
    if (device != null || _body.turn != Offset.zero) _lean();
  }

  void _lean() {
    _body.lean(_device?.value ?? Offset.zero);
    _wake();
  }

  @override
  void dispose() {
    _device?.removeListener(_lean);
    _ticker.dispose();
    _body.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    _body.step(
      dt,
      calm: _calm,
      give: widget.stretch,
      float: widget.float,
      phase: widget.floatPhase,
    );
    if (_body.isSettled && !_endless) _ticker.stop();
  }

  bool get _endless => !_calm && (_waves || widget.float > 0);

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _hover(Offset at) {
    _hovered = true;
    _body.hoverOver(at, by: _calm ? 0 : widget.hoverShift, grow: _calm ? 0 : widget.hoverScale);
    _wake();
  }

  // The pointer at [at] on the glass, from (-1, -1) to (1, 1).
  void _turn(Offset at, {bool pushed = false}) {
    final Size size = _body.size;
    if (_tilt == null || size.isEmpty) return;
    _body.turnTo(
      Offset(
        (at.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (at.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      ),
      pushed: pushed,
    );
    _wake();
  }

  // A finger that lifts leaves nothing pointing at it. A mouse stays.
  void _letGo(PointerEvent e) {
    if (e.kind == PointerDeviceKind.mouse && _hovered) {
      _turn(e.localPosition);
    } else {
      _body.turnBack();
      _wake();
    }
  }

  void _press(Offset at) {
    _body.press(at);
    if (!_calm && !widget.draggable) _body.nudge();
    _wake();
  }

  void _release() {
    _body.release();
    _wake();
  }

  void _loadShader(GlassTierPolicy policy) {
    final bool needed = policy.forcedTier != GlassRendererTier.accessible;
    if (_asked || !needed || GlassShaderRegistry.isLoaded || GlassShaderRegistry.hasFailed) return;
    _asked = true;
    unawaited(
      GlassShaderRegistry.load().then((ui.FragmentProgram? program) {
        if (mounted && program != null) setState(() {});
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData? theme = AppleTheme.maybeOf(context);
    final GlassLayerGroupData? group = GlassLayerGroup.maybeOf(context);
    final GlassBackdrop? scene = GlassScene.maybeOf(context);
    final GlassMergeHost? merge = GlassMergeScope.maybeOf(context);
    final GlassGlowField? field = GlassGlowScope.maybeOf(context);
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final AppleColorScheme colors = theme?.colors ?? AppleColorScheme.resWeb;
    final GlassOpticalSpec spec = widget.spec ?? theme?.glass ?? GlassOpticalSpec.resWebDefault;
    final GlassTierPolicy policy =
        widget.tierPolicy ?? group?.tierPolicy ?? theme?.tierPolicy ?? const GlassTierPolicy();
    final double pixelRatio = media?.devicePixelRatio ?? 1;
    _calm = media?.disableAnimations ?? false;
    _waves = spec.waveHeight > 0;
    _tilt = merge == null ? widget.tilt : null;
    if (_tilt case final GlassTilt tilt) {
      _body.turnWith(frequency: tilt.frequency, dampingRatio: tilt.dampingRatio);
    }
    _loadShader(policy);

    final bool live = ui.ImageFilter.isShaderFilterSupported;
    _tier = policy.resolve(
      impellerAvailable: live,
      sceneAvailable: scene != null,
      shaderLoaded: GlassShaderRegistry.isLoaded,
      highContrast: media?.highContrast ?? false,
      reduceMotion: _calm,
      reduceTransparency: false,
    );
    // A forced tier that cannot work here falls back to the next one that can.
    if (_tier == GlassRendererTier.impellerShader && !(live && GlassShaderRegistry.isLoaded)) {
      _tier = GlassRendererTier.sceneShader;
    }
    if (_tier == GlassRendererTier.sceneShader &&
        (scene == null || !GlassShaderRegistry.isLoaded)) {
      _tier = GlassRendererTier.fastFallback;
    }
    if (_ownLight.angleDegrees != spec.lightAngleDegrees) {
      _ownLight
        ..angleDegrees = spec.lightAngleDegrees
        ..step(10);
    }
    if (_endless) _wake();

    Widget content = GlassContainerShape(
      radius: widget.borderRadius,
      child: Padding(padding: widget.padding, child: widget.child),
    );
    final Color? tint = widget.tint;
    if (tint != null && tint.a >= 0.4) {
      final Color ink = glassInk(tint);
      content = DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: content,
        ),
      );
    }
    // Glass that lies on merged glass does not flow into it.
    if (merge != null) content = GlassMergeScope(host: null, child: content);
    if (widget.clipBehavior != Clip.none) {
      final CustomClipper<Path> outline = ShapeBorderClipper(
        shape: SuperellipseBorder(
          radius: widget.borderRadius,
          cornerExponent: widget.cornerExponent,
        ),
      );
      content = ClipPath(
        clipBehavior: widget.clipBehavior,
        clipper: _tilt == null ? outline : _RaisedClipper(outline, _body),
        child: content,
      );
    }
    content = _Glass(
      paint: GlassPaint(
        spec: spec,
        tier: _tier,
        radius: widget.borderRadius,
        cornerExponent: widget.cornerExponent,
        thickness: widget.thickness,
        presence: widget.presence,
        hoverGlow: widget.hoverGlow,
        hoverLens: widget.hoverLens,
        pixelRatio: pixelRatio,
        light: group?.light ?? _ownLight,
        solid: colors.elevatedBackground,
        border: colors.separator.withValues(alpha: math.max(colors.separator.a, 0.72)),
        borderWidth: AppleSpacing.hairline(pixelRatio),
        focus: _focused ? colors.sky.line : null,
        tint: tint,
        tilt: _tilt,
        glow: field,
        calm: _calm,
        glassId: widget.glassId,
        glassUnion: widget.glassUnion,
        glassTransition: widget.glassTransition,
      ),
      body: _body,
      scene: scene,
      group: glassGroupOf(context),
      merge: merge,
      child: RepaintBoundary(child: content),
    );

    if (widget.reactsToTouch && widget.onPressed == null) {
      content = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (PointerDownEvent e) => _press(e.localPosition),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: content,
      );
    }
    if (widget.draggable) {
      content = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanDown: (DragDownDetails d) => _press(d.localPosition),
        onPanStart: (DragStartDetails d) => _from = d.localPosition,
        onPanUpdate: (DragUpdateDetails d) {
          if (!_calm) _body.pull(d.localPosition - _from);
          _wake();
        },
        onPanEnd: (_) => _release(),
        onPanCancel: _release,
        child: content,
      );
    }
    if (_tilt != null) {
      // Not a gesture: a list under it still scrolls.
      content = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (PointerDownEvent e) => _turn(e.localPosition, pushed: true),
        onPointerMove: (PointerMoveEvent e) => _turn(e.localPosition, pushed: true),
        onPointerUp: _letGo,
        onPointerCancel: _letGo,
        child: content,
      );
    }
    if (_feelsPointer) {
      content = MouseRegion(
        cursor: widget.onPressed != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (PointerEnterEvent e) {
          _hover(e.localPosition);
          _turn(e.localPosition, pushed: e.down);
        },
        onHover: (PointerHoverEvent e) {
          _hover(e.localPosition);
          _turn(e.localPosition);
        },
        onExit: (_) {
          _hovered = false;
          _body.leave();
          if (_tilt != null) _body.turnBack();
          _wake();
        },
        child: content,
      );
    }
    if (_isInteractive) {
      final VoidCallback? onPressed = widget.onPressed;
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: onPressed == null ? null : (TapDownDetails d) => _press(d.localPosition),
        onTapUp: onPressed == null ? null : (_) => _release(),
        onTapCancel: onPressed == null ? null : _release,
        onTap: onPressed,
        child: FocusableActionDetector(
          focusNode: _node,
          onFocusChange: (bool focused) => setState(() => _focused = focused),
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onPressed?.call();
                return null;
              },
            ),
          },
          child: content,
        ),
      );
    }
    if (widget.semanticsLabel != null || widget.onPressed != null) {
      content = Semantics(
        label: widget.semanticsLabel,
        button: widget.onPressed != null,
        focusable: _isInteractive,
        focused: _isInteractive ? _focused : null,
        onTap: widget.onPressed,
        child: content,
      );
    }
    return content;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<GlassRendererTier>('resolvedTier', _tier))
      ..add(DoubleProperty('borderRadius', widget.borderRadius))
      ..add(DoubleProperty('cornerExponent', widget.cornerExponent))
      ..add(FlagProperty('interactive', value: _isInteractive, ifTrue: 'interactive'))
      ..add(FlagProperty('hovered', value: _hovered, ifTrue: 'hovered'))
      ..add(FlagProperty('focused', value: _focused, ifTrue: 'focused'));
  }
}

// The outline of turned glass, which leaves out what floats above its face.
class _RaisedClipper extends CustomClipper<Path> {
  _RaisedClipper(this.outline, this.body) : super(reclip: body.recut);

  final CustomClipper<Path> outline;
  final GlassBody body;

  @override
  Path getClip(Size size) {
    Path path = outline.getClip(size);
    for (final RenderGlassDepth layer in body.floating.whereType<RenderGlassDepth>()) {
      RenderObject? up = layer.parent;
      while (up != null && !(up is RenderGlass && up.body == body)) {
        up = up.parent;
      }
      final RenderBox? face = (up as RenderGlass?)?.child;
      final Rect? raised = face == null ? null : layer.raisedOn(face);
      if (raised != null) {
        path = Path.combine(PathOperation.union, path, Path()..addRect(raised));
      }
    }
    return path;
  }

  @override
  bool shouldReclip(_RaisedClipper old) => old.outline != outline || old.body != body;
}

class _Glass extends SingleChildRenderObjectWidget {
  const _Glass({
    required this.paint,
    required this.body,
    required this.scene,
    required this.group,
    required this.merge,
    required super.child,
  });

  final GlassPaint paint;
  final GlassBody body;
  final GlassBackdrop? scene;
  final GlassGroup? group;
  final GlassMergeHost? merge;

  @override
  RenderGlass createRenderObject(BuildContext context) =>
      RenderGlass(paint, body, scene, group, merge);

  @override
  void updateRenderObject(BuildContext context, RenderGlass renderObject) =>
      renderObject.update(paint, body, scene, group, merge);
}
