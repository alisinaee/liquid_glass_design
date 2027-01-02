import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../motion/glass_spring.dart';
import '../tokens/apple_theme.dart';
import 'glass_overlays.dart';
import 'glass_route.dart';

/// Content with a panel of details, the counterpart of SwiftUI's `inspector`:
/// a column at the end on wide layouts and a bottom sheet on narrow ones.
///
/// The sheet lies within this widget, so give it the whole screen. A tap beside
/// it, a pull down, Escape and the back button ask to close it. Both layouts
/// fill the space they get, which must be bounded.
class GlassInspector extends StatefulWidget {
  /// Creates a [GlassInspector].
  const GlassInspector({
    super.key,
    required this.isPresented,
    required this.onDismiss,
    required this.child,
    required this.inspector,
    this.width = 320.0,
    this.breakpoint = 720.0,
    this.dismissLabel = 'Close inspector',
    this.tierPolicy,
    this.spec,
  });

  /// Whether the panel is shown.
  final bool isPresented;

  /// Called when the user closes the panel; set [isPresented] to `false` then.
  final VoidCallback onDismiss;

  /// The main content.
  final Widget child;

  /// Content of the panel.
  final Widget inspector;

  /// Width of the column.
  final double width;

  /// Below this width of its own it is a sheet.
  final double breakpoint;

  /// Accessibility label of the area beside the sheet.
  final String dismissLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  State<GlassInspector> createState() => _GlassInspectorState();
}

class _GlassInspectorState extends State<GlassInspector> with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController.unbounded(
    vsync: this,
    value: widget.isPresented ? 1 : 0,
  );
  final FocusScopeNode _scope = FocusScopeNode();
  FocusNode? _before;
  bool _sheet = false;

  @override
  void didUpdateWidget(GlassInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPresented == widget.isPresented) return;
    if (widget.isPresented) {
      _before = FocusManager.instance.primaryFocus;
      // A sheet takes the keys.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _sheet && widget.isPresented) _scope.requestFocus();
      });
    } else if (_scope.hasFocus) {
      final FocusNode? before = _before;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (before?.context != null) before!.requestFocus();
      });
    }
    final double end = widget.isPresented ? 1 : 0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _open.value = end;
      return;
    }
    unawaited(
      _open
          .animateWith(
            GlassSpring(
              start: _open.value,
              end: end,
              velocity: _open.velocity,
              positionTolerance: 1e-3,
              velocityTolerance: 1e-2,
            ),
          )
          .then((_) => _open.value = end),
    );
  }

  @override
  void dispose() {
    _open.dispose();
    _scope.dispose();
    super.dispose();
  }

  // Keys, and the panel's own focus, around either layout.
  Widget _panel(Widget child, {required bool modal}) => Shortcuts(
    shortcuts: const <ShortcutActivator, Intent>{
      SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
    },
    child: Actions(
      actions: <Type, Action<Intent>>{
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            widget.onDismiss();
            return null;
          },
        ),
      },
      child: FocusScope(
        node: _scope,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          scopesRoute: modal,
          child: GlassTextDefaults(child: child),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= widget.breakpoint;
        final bool modal = !wide && widget.isPresented;
        _sheet = !wide;
        return PopScope<Object?>(
          canPop: !modal,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) widget.onDismiss();
          },
          child: AnimatedBuilder(
            animation: _open,
            builder: (BuildContext context, _) {
              final double t = _open.value;
              final bool there = widget.isPresented || t > 0.001;
              const double gap = 12.0;
              return Stack(
                children: <Widget>[
                  // Stays in place in the tree, so it keeps its state.
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    end: wide && there ? (widget.width + gap) * t.clamp(0.0, 1.0) : 0,
                    child: ExcludeFocus(
                      excluding: modal,
                      child: ExcludeSemantics(excluding: modal, child: widget.child),
                    ),
                  ),
                  if (wide && there)
                    PositionedDirectional(
                      end: (widget.width + gap) * (t - 1),
                      top: 0,
                      bottom: 0,
                      width: widget.width,
                      child: ExcludeFocus(
                        excluding: !widget.isPresented,
                        child: _panel(
                          modal: false,
                          GlassSurface(
                            spec: widget.spec ?? theme.glass,
                            tierPolicy: widget.tierPolicy,
                            borderRadius: theme.radii.row,
                            padding: const EdgeInsets.all(16.0),
                            child: SingleChildScrollView(child: widget.inspector),
                          ),
                        ),
                      ),
                    ),
                  if (!wide && there) ...<Widget>[
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring: !widget.isPresented,
                        child: Semantics(
                          button: true,
                          label: widget.dismissLabel,
                          onTap: widget.onDismiss,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTap: widget.onDismiss,
                            child: ColoredBox(
                              color: Color.fromRGBO(0, 0, 0, 0.4 * t.clamp(0.0, 1.0)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12.0,
                      right: 12.0,
                      bottom: 12.0,
                      child: FractionalTranslation(
                        translation: Offset(0, (1 - t) * 1.1),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.75),
                          child: _panel(
                            modal: modal,
                            GestureDetector(
                              onVerticalDragEnd: (DragEndDetails d) {
                                if ((d.primaryVelocity ?? 0) > 250) widget.onDismiss();
                              },
                              child: GlassSheet(
                                tierPolicy: widget.tierPolicy,
                                spec: widget.spec,
                                child: SingleChildScrollView(child: widget.inspector),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}
