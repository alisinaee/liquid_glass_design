import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/glass_surface.dart';
import '../motion/glass_spring.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';

/// A titled row that shows and hides its [children] on a spring, the
/// counterpart of SwiftUI's `DisclosureGroup`.
///
/// On its own it lies on glass; on glass it is plain, so it can be a row of a
/// `GlassListSection`.
class GlassDisclosureGroup extends StatefulWidget {
  /// Creates a [GlassDisclosureGroup].
  const GlassDisclosureGroup({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  /// Title of the row.
  final String title;

  /// What is hidden.
  final List<Widget> children;

  /// Icon before the title.
  final Widget? leading;

  /// Whether it is open. When `null` it keeps this itself.
  final bool? expanded;

  /// Whether it starts open when [expanded] is `null`.
  final bool initiallyExpanded;

  /// Called with the new state when the row is activated.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<GlassDisclosureGroup> createState() => _GlassDisclosureGroupState();
}

class _GlassDisclosureGroupState extends State<GlassDisclosureGroup>
    with SingleTickerProviderStateMixin {
  late bool _open = widget.expanded ?? widget.initiallyExpanded;
  late final AnimationController _grow = AnimationController.unbounded(
    vsync: this,
    value: _open ? 1 : 0,
  );

  void _move(bool open) {
    _open = open;
    final double end = open ? 1 : 0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _grow.value = end;
      return;
    }
    unawaited(
      _grow
          .animateWith(
            GlassSpring(
              start: _grow.value,
              end: end,
              velocity: _grow.velocity,
              frequency: 2.6,
              dampingRatio: 0.86,
              positionTolerance: 1e-3,
              velocityTolerance: 1e-2,
            ),
          )
          .then((_) => _grow.value = end),
    );
  }

  void _toggle() {
    final bool next = !_open;
    if (widget.expanded == null) setState(() => _move(next));
    widget.onExpansionChanged?.call(next);
  }

  @override
  void didUpdateWidget(GlassDisclosureGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded != null && widget.expanded != _open) _move(widget.expanded!);
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget header = MergeSemantics(
      child: Semantics(
        expanded: _open,
        child: GlassPressable(
          onPressed: _toggle,
          radius: theme.radii.tap,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Row(
            children: <Widget>[
              if (widget.leading != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(color: theme.colors.sky.line, size: 22.0),
                  child: widget.leading!,
                ),
                const SizedBox(width: 12.0),
              ],
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.typography.body.copyWith(color: theme.colors.label),
                ),
              ),
              const SizedBox(width: 12.0),
              AnimatedBuilder(
                animation: _grow,
                builder: (BuildContext context, Widget? glyph) => Transform.rotate(
                  angle: (rtl ? -1 : 1) * _grow.value * math.pi / 2,
                  child: glyph,
                ),
                child: GlassGlyph(
                  GlassGlyphShape.chevron,
                  size: 16.0,
                  color: theme.colors.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: DefaultTextStyle.merge(
        style: theme.typography.body.copyWith(color: theme.colors.label),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children,
        ),
      ),
    );

    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        header,
        AnimatedBuilder(
          animation: _grow,
          builder: (BuildContext context, _) {
            if (!_open && _grow.value <= 0.001) return const SizedBox.shrink();
            return ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: math.max(0, _grow.value),
                // What is closing can no longer be reached.
                child: ExcludeFocus(
                  excluding: !_open,
                  child: ExcludeSemantics(excluding: !_open, child: content),
                ),
              ),
            );
          },
        ),
      ],
    );

    if (context.findAncestorWidgetOfExactType<GlassSurface>() != null) return column;
    return GlassPlate(radius: theme.radii.row, child: column);
  }
}
