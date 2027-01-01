import 'package:flutter/widgets.dart';

import '../engine/glass_layer_group.dart';
import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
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
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (item.icon != null)
          IconTheme.merge(
            data: IconThemeData(color: theme.colors.label, size: 19.0),
            child: item.icon!,
          ),
        if (item.icon != null && item.label != null) const SizedBox(width: 6.0),
        if (item.label != null)
          Flexible(
            child: Text(
              item.label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.subheadline.copyWith(
                color: theme.colors.label,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
    final String? name = item.semanticsLabel ?? item.label;
    if (item.menuItems != null) {
      return GlassMenuButton(
        items: item.menuItems!,
        semanticsLabel: name!,
        enabled: item.onPressed != null,
        tierPolicy: tierPolicy,
        spec: spec,
        enableHaptics: enableHaptics,
        child: content,
      );
    }
    return GlassPressable(
      onPressed: item.onPressed,
      semanticsLabel: name,
      enableHaptics: enableHaptics,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    // Bars keep their height, as Apple's do, so their text grows only so far.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.35,
      child: GlassPlate(
        radius: theme.radii.pill,
        tierPolicy: tierPolicy,
        spec: spec,
        padding: const EdgeInsets.all(3.0),
        child: Flex(
          direction: axis,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final GlassToolbarItem item in items)
              if (axis == Axis.horizontal)
                Flexible(child: _item(theme, item))
              else
                _item(theme, item),
          ],
        ),
      ),
    );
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
