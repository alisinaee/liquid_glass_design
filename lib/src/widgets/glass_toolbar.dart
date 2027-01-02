import 'package:flutter/widgets.dart';

import '../engine/glass_layer_group.dart';
import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_badge.dart';
import 'glass_menu_button.dart';
import 'glass_overlays.dart';
import 'glass_pressable.dart';

/// One action in a [GlassButtonGroup] or [GlassToolbar].
@immutable
class GlassToolbarItem {
  /// Creates a [GlassToolbarItem] with an [icon], a text [label] or both.
  /// An item without a [label] needs a [semanticsLabel].
  const GlassToolbarItem({
    required this.onPressed,
    this.icon,
    this.label,
    this.semanticsLabel,
    this.menuItems,
    this.badge,
    this.badgeLabel,
    this.prominent = false,
    this.tint,
    this.sharedBackground = true,
  }) : assert(icon != null || label != null),
       assert(label != null || semanticsLabel != null);

  /// Called when chosen; `null` disables the item.
  final VoidCallback? onPressed;

  /// Icon of the action.
  final Widget? icon;

  /// Text of the action.
  final String? label;

  /// Screen-reader label, [label] when omitted.
  final String? semanticsLabel;

  /// When set, the item opens these in a pull-down menu and [onPressed] is not
  /// called; pass any non-null callback to enable it.
  final List<GlassMenuItem>? menuItems;

  /// A count on the item, SwiftUI's `badge`. Zero shows none.
  final int? badge;

  /// Text on the item instead of a count.
  final String? badgeLabel;

  /// Filled with [tint], for the main action, SwiftUI's `.borderedProminent`. A menu item is not
  /// filled.
  final bool prominent;

  /// Colour of a [prominent] item, a deep blue if `null`.
  final Color? tint;

  /// `false` puts the item beside the glass of its group, with none of its own: SwiftUI's
  /// `sharedBackgroundVisibility(.hidden)`.
  final bool sharedBackground;
}

/// Several actions that share one glass capsule.
class GlassButtonGroup extends StatelessWidget {
  /// Creates a [GlassButtonGroup].
  const GlassButtonGroup({
    super.key,
    required this.items,
    this.axis = Axis.horizontal,
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Ordered actions.
  final List<GlassToolbarItem> items;

  /// Direction in which the actions are laid out.
  final Axis axis;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to trigger selection haptics.
  final bool enableHaptics;

  Widget _item(AppleThemeData theme, GlassToolbarItem item) {
    final bool filled = item.prominent && item.menuItems == null;
    final Color fill = item.tint ?? const Color(0xFF0066D6);
    final Color ink = filled
        ? (fill.computeLuminance() > 0.4 ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
        : theme.colors.label;
    final bool marked = item.badgeLabel != null || (item.badge ?? 0) > 0;
    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (item.icon != null)
          IconTheme.merge(
            data: IconThemeData(color: ink, size: 19.0),
            child: item.icon!,
          ),
        if (item.icon != null && item.label != null) const SizedBox(width: 6.0),
        if (item.label != null)
          Flexible(
            child: Text(
              item.label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.subheadline.copyWith(color: ink, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
    String? name = item.semanticsLabel ?? item.label;
    if (marked) {
      content = GlassBadge(count: item.badge, label: item.badgeLabel, child: content);
      name = '$name, ${item.badgeLabel ?? item.badge}';
    }
    if (item.menuItems != null) {
      return GlassMenuButton(
        items: item.menuItems!,
        semanticsLabel: name!,
        enabled: item.onPressed != null,
        tierPolicy: tierPolicy,
        spec: spec,
        enableHaptics: enableHaptics,
        showsBackground: item.sharedBackground,
        child: content,
      );
    }
    return GlassPressable(
      onPressed: item.onPressed,
      semanticsLabel: name,
      enableHaptics: enableHaptics,
      fill: filled ? fill : null,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: content,
    );
  }

  Widget _plate(AppleThemeData theme, List<GlassToolbarItem> run) => GlassPlate(
    radius: theme.radii.pill,
    tierPolicy: tierPolicy,
    spec: spec,
    padding: const EdgeInsets.all(3.0),
    child: _flex(theme, run),
  );

  Widget _flex(AppleThemeData theme, List<GlassToolbarItem> run) => Flex(
    direction: axis,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (final GlassToolbarItem item in run)
        if (axis == Axis.horizontal) Flexible(child: _item(theme, item)) else _item(theme, item),
    ],
  );

  // Neighbours that share glass get one plate; the others stand alone.
  Widget _runs(AppleThemeData theme) {
    if (items.every((GlassToolbarItem i) => i.sharedBackground)) return _plate(theme, items);
    final List<List<GlassToolbarItem>> runs = <List<GlassToolbarItem>>[];
    for (final GlassToolbarItem item in items) {
      if (item.sharedBackground && runs.isNotEmpty && runs.last.last.sharedBackground) {
        runs.last.add(item);
      } else {
        runs.add(<GlassToolbarItem>[item]);
      }
    }
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final List<GlassToolbarItem> run in runs)
          if (axis == Axis.horizontal)
            Flexible(flex: run.length, child: _run(theme, run))
          else
            _run(theme, run),
      ],
    );
  }

  Widget _run(AppleThemeData theme, List<GlassToolbarItem> run) => run.first.sharedBackground
      ? _plate(theme, run)
      : Padding(padding: const EdgeInsets.all(3.0), child: _item(theme, run.first));

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    // Bars keep their height, as Apple's do, so their text grows only so far.
    return MediaQuery.withClampedTextScaling(maxScaleFactor: 1.35, child: _runs(theme));
  }
}

/// One entry of a [GlassToolbar]: a group of actions or the space between.
@immutable
sealed class GlassToolbarEntry {
  const GlassToolbarEntry();
}

/// A group of toolbar actions on one shared glass.
class GlassToolbarGroup extends GlassToolbarEntry {
  /// Creates a [GlassToolbarGroup].
  const GlassToolbarGroup(this.items);

  /// Ordered actions.
  final List<GlassToolbarItem> items;
}

/// Space between two toolbar groups.
class GlassToolbarSpacer extends GlassToolbarEntry {
  /// Takes up all free room.
  const GlassToolbarSpacer.flexible() : width = null;

  /// Keeps a set distance.
  const GlassToolbarSpacer.fixed([double this.width = 10.0]);

  /// Fixed width, or `null` when flexible.
  final double? width;
}

/// Floating toolbar of glass capsules. It scrolls sideways when the groups do
/// not fit.
class GlassToolbar extends StatelessWidget {
  /// Creates a [GlassToolbar].
  const GlassToolbar({
    super.key,
    required this.children,
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Groups and spacers from start to end.
  final List<GlassToolbarEntry> children;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to trigger selection haptics.
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    return GlassLayerGroup(
      tierPolicy: tierPolicy,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.hasBoundedWidth ? constraints.maxWidth : 0.0,
            ),
            child: IntrinsicWidth(
              child: Row(
                children: <Widget>[
                  for (final GlassToolbarEntry entry in children)
                    switch (entry) {
                      GlassToolbarGroup() => GlassButtonGroup(
                        items: entry.items,
                        tierPolicy: tierPolicy,
                        spec: spec,
                        enableHaptics: enableHaptics,
                      ),
                      GlassToolbarSpacer(width: null) => const Spacer(),
                      GlassToolbarSpacer(:final double? width) => SizedBox(width: width),
                    },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
