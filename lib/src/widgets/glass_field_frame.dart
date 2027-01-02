import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';

/// The plate, focus ring and error line of the text editor and the secure
/// field, drawn as `GlassTextField` draws them. Internal.
class GlassFieldFrame extends StatelessWidget {
  /// Creates a [GlassFieldFrame].
  const GlassFieldFrame({
    super.key,
    required this.focusNode,
    required this.enabled,
    required this.child,
    this.errorText,
    this.tierPolicy,
    this.spec,
  });

  /// Focus of the text, shown as a ring.
  final FocusNode focusNode;

  /// Whether it can be edited.
  final bool enabled;

  /// Content of the field.
  final Widget child;

  /// Shown below and read out when the input is wrong.
  final String? errorText;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final String? error = errorText;
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFieldTapRegion(
            child: GlassPlate(
              radius: theme.radii.tap,
              tierPolicy: tierPolicy,
              spec: spec,
              child: ListenableBuilder(
                listenable: focusNode,
                builder: (BuildContext context, Widget? content) => DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(
                    shape: SuperellipseBorder(
                      radius: theme.radii.tap,
                      side: error != null
                          ? BorderSide(color: theme.colors.coral.line, width: 2.0)
                          : focusNode.hasPrimaryFocus
                          ? BorderSide(color: theme.colors.sky.line, width: 2.0)
                          : BorderSide.none,
                    ),
                  ),
                  child: content,
                ),
                child: child,
              ),
            ),
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14.0, 6.0, 14.0, 0.0),
                child: Text(
                  error,
                  style: theme.typography.footnote.copyWith(color: theme.colors.coral.line),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
