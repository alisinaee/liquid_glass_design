import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';
import 'glass_text_core.dart';

/// A text field on glass, plain when it already lies on glass.
class GlassTextField extends StatefulWidget {
  /// Creates a [GlassTextField].
  const GlassTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticsLabel,
    this.errorText,
    this.prefix,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.tierPolicy,
    this.spec,
  }) : assert(maxLines > 0),
       assert(!obscureText || maxLines == 1);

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

  /// Widget before the text.
  final Widget? prefix;

  /// Widget after the text.
  final Widget? suffix;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Software keyboard layout.
  final TextInputType? keyboardType;

  /// Software keyboard action key.
  final TextInputAction? textInputAction;

  /// Filters applied to input.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether to hide the characters.
  final bool obscureText;

  /// Whether it can be edited.
  final bool enabled;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Largest number of lines.
  final int maxLines;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;
  FocusNode? _listened;
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  void _listen() {
    if (_listened == _node) return;
    _listened?.removeListener(_changed);
    _listened = _node..addListener(_changed);
    _focused = _node.hasFocus;
  }

  void _changed() {
    if (_focused != _node.hasFocus) setState(() => _focused = _node.hasFocus);
  }

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(GlassTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  @override
  void dispose() {
    _listened?.removeListener(_changed);
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final String? error = widget.errorText;
    final BorderSide ring = error != null
        ? BorderSide(color: theme.colors.coral.line, width: 2.0)
        : _focused
        ? BorderSide(color: theme.colors.sky.line, width: 2.0)
        : BorderSide.none;

    final Widget field = TextFieldTapRegion(
      child: GlassPlate(
        radius: theme.radii.tap,
        tierPolicy: widget.tierPolicy,
        spec: widget.spec,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: SuperellipseBorder(radius: theme.radii.tap, side: ring),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              child: Row(
                children: <Widget>[
                  if (widget.prefix != null) ...<Widget>[
                    widget.prefix!,
                    const SizedBox(width: 8.0),
                  ],
                  Expanded(
                    child: GlassTextCore(
                      controller: _controller,
                      focusNode: _node,
                      placeholder: widget.placeholder,
                      semanticsLabel: widget.semanticsLabel,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      inputFormatters: widget.inputFormatters,
                      obscureText: widget.obscureText,
                      enabled: widget.enabled,
                      autofocus: widget.autofocus,
                      maxLines: widget.maxLines,
                    ),
                  ),
                  if (widget.suffix != null) ...<Widget>[
                    const SizedBox(width: 8.0),
                    widget.suffix!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: widget.enabled ? 1.0 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          field,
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
