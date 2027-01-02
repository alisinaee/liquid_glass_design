/// The rows that the properties of a component and the values of the playground are made
/// of: one look for both. They draw no ground of their own.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';

Color _ink(BuildContext context) => AppleTheme.of(context).colors.label;

TextStyle _figures(Color ink) => Type.ui(
  ink,
).copyWith(fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]);

/// A short text over [child] while the pointer rests on it, or after a long press.
class Hint extends StatefulWidget {
  const Hint(this.text, {super.key, required this.child, this.above = false});

  final String text;
  final Widget child;
  final bool above;

  @override
  State<Hint> createState() => _HintState();
}

class _HintState extends State<Hint> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  Timer? _timer;

  void _show(Duration after, [Duration? gone]) {
    _timer?.cancel();
    _timer = Timer(after, () {
      if (!mounted) return;
      _portal.show();
      if (gone != null) _timer = Timer(gone, _hide);
    });
  }

  void _hide() {
    _timer?.cancel();
    if (mounted && _portal.isShowing) _portal.hide();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayChildBuilder: (BuildContext context) => Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _link,
        targetAnchor: widget.above
            ? Alignment.topCenter
            : Alignment.bottomCenter,
        followerAnchor: widget.above
            ? Alignment.bottomCenter
            : Alignment.topCenter,
        offset: Offset(0, widget.above ? -8 : 8),
        showWhenUnlinked: false,
        child: IgnorePointer(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xF21C1C22),
                borderRadius: BorderRadius.circular(Round.control),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: type(12, color: Colors.white, height: 1.35),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    child: CompositedTransformTarget(
      link: _link,
      child: Semantics(
        tooltip: widget.text,
        child: MouseRegion(
          onEnter: (_) => _show(const Duration(milliseconds: 500)),
          onExit: (_) => _hide(),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onLongPress: () => _show(Duration.zero, const Duration(seconds: 3)),
            child: Listener(onPointerDown: (_) => _hide(), child: widget.child),
          ),
        ),
      ),
    ),
  );
}

/// A named part of a panel: its rows with a hairline between them.
class RowGroup extends StatelessWidget {
  const RowGroup({
    super.key,
    this.title,
    this.trailing,
    required this.children,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Color ink = _ink(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title!, style: Type.h3(ink)),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        for (final (int i, Widget child) in children.indexed) ...<Widget>[
          if (i > 0) Container(height: 1, color: ink.withValues(alpha: 0.08)),
          child,
        ],
      ],
    );
  }
}

/// A part that opens and closes, closed at first.
class Fold extends StatelessWidget {
  const Fold({
    super.key,
    required this.title,
    required this.open,
    required this.onToggle,
    required this.children,
    this.changed = false,
  });

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;

  /// Whether something in it is not as its look has it.
  final bool changed;

  @override
  Widget build(BuildContext context) {
    final Color ink = _ink(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          expanded: open,
          child: GlassPressable(
            onPressed: onToggle,
            semanticsLabel: title,
            radius: Round.control,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.xxs),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(title, style: Type.ui(ink, weight: 600)),
                  ),
                  if (changed)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(right: Gap.xs),
                      decoration: BoxDecoration(
                        color: Shade.of(context).accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Icon(
                    open
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: ink.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.only(left: Gap.xs, bottom: Gap.xs),
            child: RowGroup(children: children),
          ),
      ],
    );
  }
}

/// One property: its name, its value and a way back on one line, and its control beside or
/// below it.
class PropertyRow extends StatelessWidget {
  const PropertyRow({
    super.key,
    required this.label,
    this.value,
    this.help,
    this.onReset,
    this.resetLabel,
    this.control,
    this.below,
  });

  final String label;

  /// The value as text.
  final String? value;

  /// Said on hover or a long press of the name.
  final String? help;

  /// Only where the value differs from where it started.
  final VoidCallback? onReset;
  final String? resetLabel;

  /// Beside the name: a switch or a stepper.
  final Widget? control;

  /// Under the name: a slider, segments or swatches.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final Color ink = _ink(context);
    Widget name = Text(label, style: Type.ui(ink));
    if (help != null) name = Hint(help!, above: true, child: name);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.xxs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: below == null ? 48 : 36),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(alignment: Alignment.centerLeft, child: name),
                ),
                if (onReset != null)
                  GlassPressable(
                    onPressed: onReset,
                    semanticsLabel: resetLabel ?? 'Reset $label',
                    minSize: 36,
                    child: Icon(
                      Icons.restart_alt_rounded,
                      size: 16,
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ),
                if (value != null) ...<Widget>[
                  const SizedBox(width: Gap.xs),
                  Text(
                    value!,
                    style: _figures(
                      ink.withValues(alpha: onReset == null ? 0.68 : 1),
                    ),
                  ),
                ],
                if (control != null) ...<Widget>[
                  const SizedBox(width: Gap.s),
                  control!,
                ],
              ],
            ),
          ),
          if (below != null)
            // 44 px to take hold of.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: below,
              ),
            ),
        ],
      ),
    );
  }
}

/// Colours to choose one of; 0 stands for none.
class Swatches extends StatelessWidget {
  const Swatches({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.prefix,
  });

  /// ARGB values and their names.
  final Map<int, String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Before each name in its label for assistive technology.
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final Color ink = _ink(context);
    return Wrap(
      children: <Widget>[
        for (final MapEntry<int, String> o in options.entries)
          GlassPressable(
            onPressed: () => onChanged(o.key),
            semanticsLabel: '$prefix: ${o.value}',
            selected: selected == o.key,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: o.key == 0 ? null : Color(o.key),
                border: Border.all(
                  color: selected == o.key ? ink : ink.withValues(alpha: 0.25),
                  width: selected == o.key ? 3 : 1,
                ),
              ),
              child: o.key == 0
                  ? Icon(Icons.block_rounded, size: 14, color: ink)
                  : null,
            ),
          ),
      ],
    );
  }
}
