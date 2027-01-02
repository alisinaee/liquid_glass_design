import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_field_frame.dart';
import 'glass_text_core.dart';

/// A box for several lines of text on glass, the counterpart of SwiftUI's
/// `TextEditor`. It grows from [minLines] to [maxLines] and then scrolls.
class GlassTextEditor extends StatefulWidget {
  /// Creates a [GlassTextEditor].
  const GlassTextEditor({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticsLabel,
    this.errorText,
    this.onChanged,
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    this.minLines = 4,
    this.maxLines = 10,
    this.tierPolicy,
    this.spec,
  }) : assert(minLines > 0 && maxLines >= minLines);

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

  /// Filters applied to input.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be edited.
  final bool enabled;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Height of the empty box in lines.
  final int minLines;

  /// Height at which it starts to scroll.
  final int maxLines;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  State<GlassTextEditor> createState() => _GlassTextEditorState();
}

class _GlassTextEditorState extends State<GlassTextEditor> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;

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
    final TextStyle style = AppleTheme.of(context).typography.body;
    final double line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * (style.height ?? 1.3);
    return GlassFieldFrame(
      focusNode: _node,
      enabled: widget.enabled,
      errorText: widget.errorText,
      tierPolicy: widget.tierPolicy,
      spec: widget.spec,
      // A tap below the last line also starts to type.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _node.requestFocus : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 11.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: line * widget.minLines),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1.0,
              child: GlassTextCore(
                controller: _controller,
                focusNode: _node,
                placeholder: widget.placeholder,
                semanticsLabel: widget.semanticsLabel,
                onChanged: widget.onChanged,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                inputFormatters: widget.inputFormatters,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                maxLines: widget.maxLines,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
