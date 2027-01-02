import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';
import 'glass_route.dart';

/// Meaning of a [GlassAlertAction].
enum GlassActionRole {
  /// An ordinary choice.
  normal,

  /// Backs out without doing anything.
  cancel,

  /// Removes or loses something; drawn in coral.
  destructive,
}

/// One choice of [showGlassAlert] or [showGlassActionSheet].
@immutable
class GlassAlertAction<T> {
  /// Creates a [GlassAlertAction].
  const GlassAlertAction({
    required this.label,
    this.value,
    this.onPressed,
    this.role = GlassActionRole.normal,
    this.isDefault = false,
  });

  /// Button title.
  final String label;

  /// Result of the dialog's future when chosen.
  final T? value;

  /// Called after the dialog closed.
  final VoidCallback? onPressed;

  /// Meaning of the choice.
  final GlassActionRole role;

  /// Whether it is emphasised and takes focus, so that Enter chooses it.
  final bool isDefault;
}

/// Shows a Liquid Glass alert in the middle of the screen. Tapping outside
/// does not close it; Escape chooses the cancel action, if any.
///
/// With [useRootNavigator] false it goes into the nearest [Navigator] instead of the app's,
/// so that a navigator inside a [GlassScene] or a framed part of the screen keeps it there.
Future<T?> showGlassAlert<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<GlassAlertAction<T>> actions,
  GlassTierPolicy? tierPolicy,
  GlassOpticalSpec? spec,
  bool useRootNavigator = true,
}) => showGlassRoute<T>(
  context: context,
  useRootNavigator: useRootNavigator,
  barrierLabel: 'Dismiss',
  barrierDismissible: false,
  builder: (BuildContext context) => _AlertRoute<T>(
    alignment: Alignment.center,
    alert: GlassAlert<T>(
      title: title,
      message: message,
      actions: actions,
      autofocus: true,
      onSelected: (GlassAlertAction<T>? action) => Navigator.of(context).pop(action?.value),
      tierPolicy: tierPolicy,
      spec: spec,
    ),
  ),
);

/// Shows a Liquid Glass action sheet at the bottom of the screen. A cancel
/// action titled [cancelLabel] is added when [actions] has none.
/// [useRootNavigator] is as for [showGlassAlert].
Future<T?> showGlassActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  required List<GlassAlertAction<T>> actions,
  String cancelLabel = 'Cancel',
  GlassTierPolicy? tierPolicy,
  GlassOpticalSpec? spec,
  bool useRootNavigator = true,
}) {
  final bool hasCancel = actions.any((GlassAlertAction<T> a) => a.role == GlassActionRole.cancel);
  return showGlassRoute<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierLabel: 'Dismiss',
    scaleAlignment: Alignment.bottomCenter,
    builder: (BuildContext context) => _AlertRoute<T>(
      alignment: Alignment.bottomCenter,
      alert: GlassAlert<T>(
        title: title,
        message: message,
        actions: <GlassAlertAction<T>>[
          ...actions,
          if (!hasCancel) GlassAlertAction<T>(label: cancelLabel, role: GlassActionRole.cancel),
        ],
        maxWidth: 440.0,
        stacked: true,
        autofocus: true,
        onSelected: (GlassAlertAction<T>? action) => Navigator.of(context).pop(action?.value),
        tierPolicy: tierPolicy,
        spec: spec,
      ),
    ),
  );
}

// What an alert needs as a route: its place on the screen, focus and the Escape key.
class _AlertRoute<T> extends StatelessWidget {
  const _AlertRoute({required this.alignment, required this.alert});

  final Alignment alignment;
  final GlassAlert<T> alert;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.escape): () => alert._choose(alert._cancel),
    },
    child: SafeArea(
      minimum: const EdgeInsets.all(12.0),
      child: Align(
        alignment: alignment,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: alert.title ?? alert.message,
          child: FocusScope(autofocus: true, child: alert),
        ),
      ),
    ),
  );
}

/// The glass panel of an alert or an action sheet. [showGlassAlert] and
/// [showGlassActionSheet] put it over the screen; use it by itself to place it
/// in a layout of your own.
class GlassAlert<T> extends StatelessWidget {
  /// Creates a [GlassAlert].
  const GlassAlert({
    super.key,
    this.title,
    this.message,
    required this.actions,
    this.onSelected,
    this.stacked = false,
    this.maxWidth = 320.0,
    this.autofocus = false,
    this.tierPolicy,
    this.spec,
  });

  /// Headline.
  final String? title;

  /// Explanation below the headline.
  final String? message;

  /// The choices, in order.
  final List<GlassAlertAction<T>> actions;

  /// Called with the chosen action, before its own [GlassAlertAction.onPressed].
  final ValueChanged<GlassAlertAction<T>?>? onSelected;

  /// Whether the buttons always lie on each other. Without it two short ones
  /// stand side by side.
  final bool stacked;

  /// Largest width of the panel.
  final double maxWidth;

  /// Whether the preferred button takes focus when the panel appears.
  final bool autofocus;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  void _choose(GlassAlertAction<T>? action) {
    onSelected?.call(action);
    action?.onPressed?.call();
  }

  GlassAlertAction<T>? get _cancel {
    for (final GlassAlertAction<T> action in actions) {
      if (action.role == GlassActionRole.cancel) return action;
    }
    return null;
  }

  /// The default, else cancel, else the first that destroys nothing.
  GlassAlertAction<T>? get _focused {
    for (final GlassAlertAction<T> action in actions) {
      if (action.isDefault) return action;
    }
    if (_cancel != null) return _cancel;
    for (final GlassAlertAction<T> action in actions) {
      if (action.role != GlassActionRole.destructive) return action;
    }
    return null;
  }

  Widget _button(BuildContext context, GlassAlertAction<T> action) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool destructive = action.role == GlassActionRole.destructive;
    final bool filled = action.isDefault && !destructive;
    final Color wash = theme.brightness == Brightness.dark
        ? const Color(0x1FFFFFFF)
        : const Color(0x12000000);
    return GlassPressable(
      onPressed: () => _choose(action),
      autofocus: autofocus && identical(action, _focused),
      semanticsLabel: action.label,
      fill: filled ? const Color(0xF00066D6) : wash,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      child: Text(
        action.label,
        textAlign: TextAlign.center,
        style: theme.typography.body.copyWith(
          color: filled
              ? const Color(0xFFFFFFFF)
              : destructive
              ? theme.colors.coral.line
              : theme.colors.label,
          fontWeight: action.isDefault || action.role == GlassActionRole.cancel
              ? FontWeight.w600
              : FontWeight.w400,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final List<Widget> buttons = <Widget>[
      for (final GlassAlertAction<T> action in actions) _button(context, action),
    ];

    final bool sideBySide =
        !stacked && actions.length == 2 && MediaQuery.textScalerOf(context).scale(10) <= 13.0;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: GlassEntering(
        builder: (double presence, Widget child) => GlassSurface(
          spec: spec ?? theme.glass,
          tierPolicy: tierPolicy,
          borderRadius: theme.radii.card,
          padding: const EdgeInsets.all(16.0),
          presence: presence,
          child: child,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (title != null)
                Text(title!, textAlign: TextAlign.center, style: theme.typography.headline),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.typography.footnote.copyWith(color: theme.colors.secondaryLabel),
                  ),
                ),
              if (title != null || message != null) const SizedBox(height: 16.0),
              if (sideBySide)
                Row(
                  children: <Widget>[
                    Expanded(child: buttons[0]),
                    const SizedBox(width: 8.0),
                    Expanded(child: buttons[1]),
                  ],
                )
              else
                for (int i = 0; i < buttons.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 8.0),
                  buttons[i],
                ],
            ],
          ),
        ),
      ),
    );
  }
}
