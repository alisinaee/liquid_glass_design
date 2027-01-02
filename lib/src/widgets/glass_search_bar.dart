import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';
import 'glass_text_core.dart';

/// Apple HIG Liquid Glass search field: a capsule with a magnifying glass and
/// a clear button. Escape clears the text, then gives up focus; with nothing to clear it
/// also goes on to what is around, such as a dialog that it closes.
class GlassSearchBar extends StatefulWidget {
  /// Creates a [GlassSearchBar].
  const GlassSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search',
    this.clearSemanticsLabel = 'Clear text',
    this.semanticsLabel,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Optional external text controller.
  final TextEditingController? controller;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Hint shown while empty.
  final String placeholder;

  /// Accessibility label of the clear button.
  final String clearSemanticsLabel;

  /// Accessibility label of the field, [placeholder] when omitted.
  final String? semanticsLabel;

  /// Called on every edit, also when cleared.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to trigger a haptic when cleared.
  final bool enableHaptics;

  @override
  State<GlassSearchBar> createState() => _GlassSearchBarState();
}

class _GlassSearchBarState extends State<GlassSearchBar> {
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

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  KeyEventResult _escape(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (_controller.text.isEmpty) {
      _node.unfocus();
      return KeyEventResult.ignored;
    }
    _clear();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _escape,
      child: TextFieldTapRegion(
        child: GlassPlate(
          radius: theme.radii.pill,
          tierPolicy: widget.tierPolicy,
          spec: widget.spec,
          padding: const EdgeInsetsDirectional.only(start: 14.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44.0),
            child: Row(
              children: <Widget>[
                GlassGlyph(GlassGlyphShape.search, size: 18.0, color: theme.colors.secondaryLabel),
                const SizedBox(width: 8.0),
                Expanded(
                  child: GlassTextCore(
                    controller: _controller,
                    focusNode: _node,
                    placeholder: widget.placeholder,
                    semanticsLabel: widget.semanticsLabel,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    textInputAction: TextInputAction.search,
                    autofocus: widget.autofocus,
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (BuildContext context, TextEditingValue value, _) => value.text.isEmpty
                      ? const SizedBox(width: 14.0)
                      : GlassPressable(
                          onPressed: _clear,
                          semanticsLabel: widget.clearSemanticsLabel,
                          enableHaptics: widget.enableHaptics,
                          child: GlassGlyph(
                            GlassGlyphShape.close,
                            size: 16.0,
                            color: theme.colors.secondaryLabel,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
