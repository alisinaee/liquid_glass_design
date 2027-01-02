import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';
import 'glass_route.dart';

/// Handle of a toast shown by [showGlassToast].
class GlassToastHandle {
  GlassToastHandle._();

  OverlayEntry? _entry;

  /// Whether the toast is still on screen.
  bool get isShowing => _entry != null;

  /// Removes the toast at once. Safe to call again.
  void dismiss() {
    final OverlayEntry? entry = _entry;
    if (entry == null) return;
    _entry = null;
    entry
      ..remove()
      ..dispose();
  }
}

final Expando<GlassToastHandle> _current = Expando<GlassToastHandle>();

/// Shows a short message on glass near the top of the screen. A new toast
/// replaces the one before. Escape closes it, and it leaves by itself after
/// [duration], except while a screen reader is on and it has an action.
///
/// With [useRootNavigator] false it goes into the nearest [Overlay], such as that of a nested
/// [Navigator], instead of the app's.
GlassToastHandle showGlassToast({
  required BuildContext context,
  required String message,
  Widget? icon,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
  GlassTierPolicy? tierPolicy,
  GlassOpticalSpec? spec,
  bool useRootNavigator = true,
}) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: useRootNavigator);
  final AppleThemeData theme = AppleTheme.of(context);
  final TextDirection direction = Directionality.of(context);
  _current[overlay]?.dismiss();

  final GlassToastHandle handle = GlassToastHandle._();
  handle._entry = OverlayEntry(
    builder: (BuildContext context) => AppleTheme(
      data: theme,
      child: Directionality(
        textDirection: direction,
        child: GlassTextDefaults(
          child: _Toast(
            handle: handle,
            message: message,
            icon: icon,
            actionLabel: actionLabel,
            onAction: onAction,
            duration: duration,
            tierPolicy: tierPolicy,
            spec: spec,
          ),
        ),
      ),
    ),
  );
  overlay.insert(handle._entry!);
  return _current[overlay] = handle;
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.handle,
    required this.message,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.tierPolicy,
    required this.spec,
  });

  final GlassToastHandle handle;
  final String message;
  final Widget? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final GlassTierPolicy? tierPolicy;
  final GlassOpticalSpec? spec;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(vsync: this);
  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _show.duration = glassEntranceDuration(context, const Duration(milliseconds: 240));
    _show.forward();
    final bool wait =
        widget.actionLabel != null && (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    if (!wait) _timer = Timer(widget.duration, _leave);
  }

  bool _key(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      // Not claimed, so that it also reaches whatever else is open.
      scheduleMicrotask(widget.handle.dismiss);
    }
    return false;
  }

  Future<void> _leave() async {
    if (!mounted) return;
    _show.duration = glassEntranceDuration(context, const Duration(milliseconds: 240));
    await _show.reverse().orCancel.catchError((Object _) {});
    widget.handle.dismiss();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    _timer?.cancel();
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12.0,
      left: 12.0,
      right: 12.0,
      child: Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: _show.drive(Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero)),
          child: GlassEntrance(
            animation: _show,
            child: Semantics(
              container: true,
              liveRegion: true,
              explicitChildNodes: true,
              child: GlassToast(
                message: widget.message,
                icon: widget.icon,
                actionLabel: widget.actionLabel,
                onAction: () {
                  widget.handle.dismiss();
                  widget.onAction?.call();
                },
                tierPolicy: widget.tierPolicy,
                spec: widget.spec,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The glass capsule of a toast. [showGlassToast] puts it over the screen and
/// takes it away again; use it by itself to place it in a layout of your own.
class GlassToast extends StatelessWidget {
  /// Creates a [GlassToast].
  const GlassToast({
    super.key,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.tierPolicy,
    this.spec,
  });

  /// What happened.
  final String message;

  /// Icon before the message.
  final Widget? icon;

  /// Text of the one action.
  final String? actionLabel;

  /// Called when the action is chosen.
  final VoidCallback? onAction;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassEntering(
      builder: (double presence, Widget child) => GlassSurface(
        spec: spec ?? theme.glass,
        tierPolicy: tierPolicy,
        borderRadius: theme.radii.pill,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        presence: presence,
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              IconTheme.merge(
                data: IconThemeData(color: theme.colors.label, size: 18.0),
                child: icon!,
              ),
              const SizedBox(width: 10.0),
            ],
            Flexible(child: Text(message, style: theme.typography.subheadline)),
            if (actionLabel != null) ...<Widget>[
              const SizedBox(width: 10.0),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120.0),
                child: GlassPressable(
                  onPressed: onAction,
                  semanticsLabel: actionLabel,
                  child: Text(
                    actionLabel!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.subheadline.copyWith(
                      color: theme.colors.sky.line,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
