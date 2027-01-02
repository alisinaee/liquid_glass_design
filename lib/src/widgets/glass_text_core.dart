import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';
import 'glass_overlays.dart';

/// The editable line shared by the search bar and the text field. Internal.
class GlassTextCore extends StatefulWidget {
  /// Creates a [GlassTextCore].
  const GlassTextCore({
    super.key,
    required this.controller,
    required this.focusNode,
    this.placeholder,
    this.semanticsLabel,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
  });

  /// Text being edited; owned by the caller.
  final TextEditingController controller;

  /// Focus of the line; owned by the caller.
  final FocusNode focusNode;

  /// Hint shown while empty.
  final String? placeholder;

  /// Accessibility label, the placeholder when omitted.
  final String? semanticsLabel;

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

  @override
  State<GlassTextCore> createState() => _GlassTextCoreState();
}

class _GlassTextCoreState extends State<GlassTextCore>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey<EditableTextState>();

  late final TextSelectionGestureDetectorBuilder _gestures = TextSelectionGestureDetectorBuilder(
    delegate: this,
  );

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  static String _label(ContextMenuButtonItem item) =>
      item.label ??
      switch (item.type) {
        ContextMenuButtonType.cut => 'Cut',
        ContextMenuButtonType.copy => 'Copy',
        ContextMenuButtonType.paste => 'Paste',
        ContextMenuButtonType.selectAll => 'Select All',
        ContextMenuButtonType.delete => 'Delete',
        ContextMenuButtonType.lookUp => 'Look Up',
        ContextMenuButtonType.searchWeb => 'Search Web',
        ContextMenuButtonType.share => 'Share',
        ContextMenuButtonType.liveTextInput => 'Scan Text',
        ContextMenuButtonType.custom => '',
      };

  Widget _menu(BuildContext menuContext, EditableTextState state) {
    final AppleThemeData theme = AppleTheme.of(context);
    return AppleTheme(
      data: theme,
      child: CustomSingleChildLayout(
        delegate: DesktopTextSelectionToolbarLayoutDelegate(
          anchor: state.contextMenuAnchors.primaryAnchor,
        ),
        child: TextFieldTapRegion(
          child: GlassContextMenu(
            width: 180.0,
            items: <GlassMenuItem>[
              for (final ContextMenuButtonItem item in state.contextMenuButtonItems)
                GlassMenuItem(label: _label(item), onSelected: () => item.onPressed?.call()),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    // `EditableText` takes its style as it is, while a `Text` also takes what is around it:
    // without this, typed text left the family of the app that the placeholder has.
    final TextStyle around = DefaultTextStyle.of(context).style;
    final TextStyle style = theme.typography.body.copyWith(
      color: theme.colors.label,
      fontFamily: theme.typography.body.fontFamily ?? around.fontFamily,
      fontFamilyFallback: theme.typography.body.fontFamilyFallback ?? around.fontFamilyFallback,
    );
    final bool single = widget.maxLines == 1;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: widget.controller,
      focusNode: widget.focusNode,
      style: style,
      cursorColor: theme.colors.sky.line,
      backgroundCursorColor: theme.colors.secondaryLabel,
      selectionColor: theme.colors.sky.plate.withValues(alpha: 0.35),
      selectionControls: emptyTextSelectionControls,
      contextMenuBuilder: _menu,
      rendererIgnoresPointer: true,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      obscureText: widget.obscureText,
      readOnly: !widget.enabled,
      autofocus: widget.autofocus,
      minLines: single ? null : 1,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      dragStartBehavior: DragStartBehavior.down,
    );

    return Semantics(
      label: widget.semanticsLabel ?? widget.placeholder,
      enabled: widget.enabled,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: <Widget>[
                if (widget.placeholder != null)
                  ExcludeSemantics(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: widget.controller,
                      builder: (BuildContext context, TextEditingValue value, _) => Text(
                        value.text.isEmpty ? widget.placeholder! : '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.copyWith(color: theme.colors.secondaryLabel),
                      ),
                    ),
                  ),
                editable,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
