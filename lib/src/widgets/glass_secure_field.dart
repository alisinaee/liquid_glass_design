import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_field_frame.dart';
import 'glass_marks.dart';
import 'glass_pressable.dart';
import 'glass_text_core.dart';

/// A field for secrets with a button that shows them, the counterpart of
/// SwiftUI's `SecureField`.
class GlassSecureField extends StatefulWidget {
  /// Creates a [GlassSecureField].
  const GlassSecureField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticsLabel,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    this.revealable = true,
    this.showLabel = 'Show password',
    this.hideLabel = 'Hide password',
    this.tierPolicy,
    this.spec,
  });

  /// Optional external text controller.
  final TextEditingController? controller;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Hint shown while empty.
  final String? placeholder;

  /// Accessibility label, [placeholder] when omitted.
  final String? semanticsLabel;

  /// Shown below and read out when the input is wrong.
  final String? errorText;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Software keyboard action key.
  final TextInputAction? textInputAction;

  /// Filters applied to input.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be edited.
  final bool enabled;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Whether it has the button that shows the characters.
  final bool revealable;

  /// Label of the button while hidden.
  final String showLabel;

  /// Label of the button while shown.
  final String hideLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  State<GlassSecureField> createState() => _GlassSecureFieldState();
}

class _GlassSecureFieldState extends State<GlassSecureField> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;
  bool _shown = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassFieldFrame(
      focusNode: _node,
      enabled: widget.enabled,
      errorText: widget.errorText,
      tierPolicy: widget.tierPolicy,
      spec: widget.spec,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44.0),
        child: Row(
          children: <Widget>[
            const SizedBox(width: 14.0),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11.0),
                child: GlassTextCore(
                  controller: _controller,
                  focusNode: _node,
                  placeholder: widget.placeholder,
                  semanticsLabel: widget.semanticsLabel,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: _shown ? TextInputType.visiblePassword : null,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  obscureText: !_shown,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                ),
              ),
            ),
            if (widget.revealable)
              GlassPressable(
                onPressed: widget.enabled ? () => setState(() => _shown = !_shown) : null,
                semanticsLabel: _shown ? widget.hideLabel : widget.showLabel,
                child: GlassMark(
                  _shown ? GlassMarkShape.eyeOff : GlassMarkShape.eye,
                  size: 20.0,
                  color: theme.colors.secondaryLabel,
                ),
              )
            else
              const SizedBox(width: 14.0),
          ],
        ),
      ),
    );
  }
}
