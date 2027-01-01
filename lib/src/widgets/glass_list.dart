import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';

/// An inset group of rows on one shared glass, with optional header and footer.
class GlassListSection extends StatelessWidget {
  /// Creates a [GlassListSection].
  const GlassListSection({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.tierPolicy,
    this.spec,
  });

  /// Rows, usually [GlassListTile]s.
  final List<Widget> children;

  /// Title above the group.
  final String? header;

  /// Explanation below the group.
  final String? footer;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final TextStyle small = theme.typography.footnote.copyWith(color: theme.colors.secondaryLabel);
    Widget caption(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Text(text, style: small),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (header != null) Semantics(header: true, child: caption(header!)),
        GlassPlate(
          radius: theme.radii.row,
          tierPolicy: tierPolicy,
          spec: spec,
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16.0),
                    child: SizedBox(height: 0.75, child: ColoredBox(color: theme.colors.separator)),
                  ),
                children[i],
              ],
            ],
          ),
        ),
        if (footer != null) caption(footer!),
      ],
    );
  }
}

/// One row of a [GlassListSection]. It brings no glass of its own.
class GlassListTile extends StatelessWidget {
  /// Creates a [GlassListTile].
  const GlassListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected,
    this.showChevron = false,
    this.semanticsLabel,
    this.enableHaptics = true,
  });

  /// Main text.
  final String title;

  /// Second line.
  final String? subtitle;

  /// Icon at the start.
  final Widget? leading;

  /// Value or control at the end. A row with its own control should have no
  /// [onTap] and no [semanticsLabel].
  final Widget? trailing;

  /// Makes the row a button.
  final VoidCallback? onTap;

  /// Selected state exposed to screen readers and shown by a tint.
  final bool? selected;

  /// Whether to show that tapping leads further.
  final bool showChevron;

  /// Replaces the row's semantics when set.
  final String? semanticsLabel;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color dim = theme.colors.secondaryLabel;
    final Widget row = Row(
      children: <Widget>[
        if (leading != null) ...<Widget>[
          IconTheme.merge(
            data: IconThemeData(color: theme.colors.sky.line, size: 22.0),
            child: leading!,
          ),
          const SizedBox(width: 12.0),
        ],
        Expanded(
          flex: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.typography.body),
              if (subtitle != null)
                Text(subtitle!, style: theme.typography.footnote.copyWith(color: dim)),
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 12.0),
          Flexible(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1.0,
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.end,
                style: theme.typography.body.copyWith(color: dim),
                child: trailing!,
              ),
            ),
          ),
        ],
        if (showChevron) ...<Widget>[
          const SizedBox(width: 8.0),
          GlassGlyph(GlassGlyphShape.chevron, size: 14.0, color: dim),
        ],
      ],
    );
    const EdgeInsets inset = EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0);
    final Color? fill = selected == true ? theme.colors.sky.plate.withValues(alpha: 0.22) : null;
    // Fill the width, which the pressable's centring would otherwise give up.
    final Widget body = SizedBox(width: double.infinity, child: row);

    if (onTap != null) {
      return GlassPressable(
        onPressed: onTap,
        semanticsLabel: semanticsLabel,
        selected: selected,
        fill: fill,
        radius: theme.radii.tap,
        padding: inset,
        enableHaptics: enableHaptics,
        child: body,
      );
    }
    return Semantics(
      container: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: ColoredBox(
        color: fill ?? const Color(0x00000000),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44.0),
          child: Padding(
            padding: inset,
            child: Center(heightFactor: 1.0, child: body),
          ),
        ),
      ),
    );
  }
}
