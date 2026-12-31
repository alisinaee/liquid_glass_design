import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_layer_group.dart';
import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';

/// Descriptor for a single tab inside [GlassTabBar].
@immutable
class GlassTabItem {
  /// Creates a [GlassTabItem].
  const GlassTabItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.semanticsLabel,
  });

  /// Display text beneath or alongside the icon.
  final String label;

  /// Default icon widget.
  final Widget icon;

  /// Optional icon shown when selected.
  final Widget? activeIcon;

  /// Optional screen-reader override label.
  final String? semanticsLabel;
}

/// Floating Apple HIG Liquid Glass tab bar with a morphing active pill and an
/// optional detached circular trailing search/action button.
class GlassTabBar extends StatelessWidget {
  /// Creates a [GlassTabBar].
  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.searchIcon,
    this.onSearchTap,
    this.searchSemanticsLabel = 'Search',
    this.tierPolicy,
    this.spec,
    this.maxWidth = 520.0,
    this.enableHaptics = true,
  });

  /// Ordered list of tabs.
  final List<GlassTabItem> items;

  /// Active tab index.
  final int currentIndex;

  /// Called when a tab is tapped.
  final ValueChanged<int> onTap;

  /// Optional detached search button icon widget.
  final Widget? searchIcon;

  /// Optional callback for the trailing search button.
  final VoidCallback? onSearchTap;

  /// Accessibility label for the trailing search button.
  final String searchSemanticsLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Maximum width of the floating pill capsule.
  final double maxWidth;

  /// Whether to trigger subtle selection haptics on tap.
  final bool enableHaptics;

  void _handleTap(int index) {
    if (enableHaptics && index != currentIndex) {
      HapticFeedback.selectionClick();
    }
    onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final int safeIndex =
        items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1);

    final Color activePillColor = theme.brightness == Brightness.dark
        ? const Color(0x2EFFFFFF)
        : const Color(0xCCFFFFFF);

    final Color activePillBorder = theme.brightness == Brightness.dark
        ? const Color(0x38FFFFFF)
        : const Color(0x22000000);

    final Widget pillBar = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: GlassSurface(
        spec: spec ?? theme.glass,
        tierPolicy: tierPolicy,
        borderRadius: theme.radii.pill,
        padding: const EdgeInsets.all(5.0),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int count = items.isEmpty ? 1 : items.length;
            final double width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : count * 76.0;
            final double itemWidth = width / count;

            return SizedBox(
              width: width,
              height: 50.0,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  if (items.isNotEmpty)
                    AnimatedPositioned(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      left: itemWidth * safeIndex,
                      top: 0,
                      bottom: 0,
                      width: itemWidth,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: activePillColor,
                          shape: SuperellipseBorder(
                            radius: theme.radii.pill,
                            side: BorderSide(
                              color: activePillBorder,
                              width: 0.75,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < items.length; i++)
                        Expanded(
                          child: _TabSlot(
                            item: items[i],
                            selected: i == safeIndex,
                            onTap: () => _handleTap(i),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    final bool hasSearch = searchIcon != null && onSearchTap != null;
    final Widget row = hasSearch
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(child: pillBar),
              const SizedBox(width: 10.0),
              GlassSurface(
                spec: spec ?? theme.glass,
                tierPolicy: tierPolicy,
                borderRadius: theme.radii.pill,
                interactive: true,
                hoverScale: 0.04,
                hoverGlow: 0.16,
                onPressed: onSearchTap,
                semanticsLabel: searchSemanticsLabel,
                child: SizedBox(
                  width: 60.0,
                  height: 60.0,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(color: theme.colors.label, size: 20),
                      child: searchIcon!,
                    ),
                  ),
                ),
              ),
            ],
          )
        : pillBar;

    return GlassLayerGroup(
      tierPolicy: tierPolicy,
      mergeRadius: 12.0,
      child: row,
    );
  }
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GlassTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink =
        selected ? theme.colors.label : theme.colors.secondaryLabel;

    return Semantics(
      button: true,
      selected: selected,
      label: item.semanticsLabel ?? item.label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onTap();
                return null;
              },
            ),
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                IconTheme.merge(
                  data: IconThemeData(color: ink, size: 18.0),
                  child: selected ? (item.activeIcon ?? item.icon) : item.icon,
                ),
                const SizedBox(height: 2.0),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.caption2.copyWith(
                    color: ink,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
