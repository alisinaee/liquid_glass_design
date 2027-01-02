import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_layer_group.dart';
import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_badge.dart';
import 'glass_glyph.dart';
import 'glass_search_bar.dart';

/// Descriptor for a single tab inside [GlassTabBar].
@immutable
class GlassTabItem {
  /// Creates a [GlassTabItem].
  const GlassTabItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.semanticsLabel,
    this.badge,
    this.badgeLabel,
  });

  /// A count on the icon, SwiftUI's `badge`. Zero shows none.
  final int? badge;

  /// Text on the icon instead of a count.
  final String? badgeLabel;

  /// Display text beneath or alongside the icon.
  final String label;

  /// Default icon widget.
  final Widget icon;

  /// Optional icon shown when selected.
  final Widget? activeIcon;

  /// Optional screen-reader override label.
  final String? semanticsLabel;
}

/// The search tab of a [GlassTabBar], SwiftUI's `Tab(role: .search)`: a round button beside
/// the tabs that becomes a search field in place, while the tabs shrink to the current one.
/// That one, tapped, ends the search. The app owns [active], as it owns the current tab.
@immutable
class GlassTabSearch {
  /// Creates a [GlassTabSearch].
  const GlassTabSearch({
    required this.active,
    required this.onActiveChanged,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search',
    this.semanticsLabel = 'Search',
    this.clearSemanticsLabel = 'Clear text',
    this.onChanged,
    this.onSubmitted,
  });

  /// Whether the field is shown.
  final bool active;

  /// Called to start and to end the search.
  final ValueChanged<bool> onActiveChanged;

  /// Text of the field. Give one to keep what was typed.
  final TextEditingController? controller;

  /// Focus of the field.
  final FocusNode? focusNode;

  /// Hint in the empty field.
  final String placeholder;

  /// Accessibility label of the button and of the field.
  final String semanticsLabel;

  /// Accessibility label of the clear button.
  final String clearSemanticsLabel;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's search key.
  final ValueChanged<String>? onSubmitted;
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
    this.minimized = false,
    this.minimizeProgress,
    this.accessory,
    this.search,
  }) : assert(search == null || onSearchTap == null, 'search takes the place of onSearchTap');

  /// A search tab that turns into a field. [searchIcon] is its icon, a magnifying glass if
  /// `null`.
  final GlassTabSearch? search;

  /// How far it is minimized, from `0.0` to `1.0`, for a bar that follows a scroll position.
  /// It is drawn at once as it is, and [minimized] is then ignored.
  final double? minimizeProgress;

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

  /// Whether only the current tab stays, as when content scrolls. Tapping it
  /// calls [onTap] with [currentIndex], where the app can expand the bar again.
  final bool minimized;

  /// Optional content on its own glass above the bar, such as a mini player.
  /// While [minimized] it sits inline, between the tab and the search button.
  /// It is 48 px high and must not bring glass of its own.
  final Widget? accessory;

  static const double _barHeight = 60.0;
  static const double _accessoryHeight = 48.0;
  static const double _slot = 50.0;

  // With an accessory the bar shrinks in steps, so that no glass ever lies on glass: first the
  // tabs close, then the accessory moves beside what is left of them, then it comes down.
  static const double _closed = 0.45;
  static const double _aside = 0.2;

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  void _handleTap(int index) {
    if (enableHaptics && index != currentIndex) {
      HapticFeedback.selectionClick();
    }
    if (search case final GlassTabSearch search when search.active) {
      search.onActiveChanged(false);
      return;
    }
    onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final GlassTabSearch? search = this.search;
    if (search == null) return _buildMinimizing(context, 0);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: search.active ? 1.0 : 0.0),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double s, _) => _buildMinimizing(context, s),
    );
  }

  Widget _buildMinimizing(BuildContext context, double s) {
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (minimizeProgress case final double progress) {
      return _buildBar(context, progress.clamp(0.0, 1.0), s);
    }
    // Runs a ticker only while it moves between the two states.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: minimized ? 1.0 : 0.0),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, _) => _buildBar(context, t, s),
    );
  }

  Widget _buildBar(BuildContext context, double minimizedBy, double s) {
    // A search shrinks the tabs as scrolling does.
    final double t = math.max(minimizedBy, s);
    final AppleThemeData theme = AppleTheme.of(context);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final int safeIndex = items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1);
    // How far the tabs themselves have closed.
    final double u = accessory == null || s > 0 ? t : _part(t, 0, _closed);

    final Color activePillColor = theme.brightness == Brightness.dark
        ? const Color(0x2EFFFFFF)
        : const Color(0xCCFFFFFF);

    final Color activePillBorder = theme.brightness == Brightness.dark
        ? const Color(0x38FFFFFF)
        : const Color(0x22000000);

    final Widget pill = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1.0,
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
              final double currentWidth = lerpDouble(itemWidth, _slot, u)!;
              final double otherWidth = itemWidth * (1.0 - u);

              return SizedBox(
                width: lerpDouble(width, _slot, u),
                height: 50.0,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: <Widget>[
                    if (items.isNotEmpty)
                      AnimatedPositionedDirectional(
                        duration: reduceMotion || u > 0
                            ? Duration.zero
                            : const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        start: otherWidth * safeIndex,
                        top: 0,
                        bottom: 0,
                        width: currentWidth,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: activePillColor,
                            shape: SuperellipseBorder(
                              radius: theme.radii.pill,
                              side: BorderSide(color: activePillBorder, width: 0.75),
                            ),
                          ),
                        ),
                      ),
                    // Labels grow only as far as the 50 px slot has room for.
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: Row(
                        children: <Widget>[
                          for (int i = 0; i < items.length; i++)
                            _collapsible(
                              width: i == safeIndex ? currentWidth : otherWidth,
                              fullWidth: i == safeIndex ? currentWidth : itemWidth,
                              hidden: u > 0.5 && i != safeIndex,
                              opacity: i == safeIndex ? 1.0 : 1.0 - u,
                              child: _TabSlot(
                                item: items[i],
                                selected: i == safeIndex,
                                labelFactor: 1.0 - u,
                                onTap: () => _handleTap(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    final bool hasSearch = search != null || (searchIcon != null && onSearchTap != null);
    Widget row = hasSearch && search == null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(child: pill),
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
        : pill;
    if (search case final GlassTabSearch search) row = _searchRow(theme, pill, search, s);

    return GlassLayerGroup(
      tierPolicy: tierPolicy,
      child: accessory == null || s > 0 ? row : _withAccessory(theme, row, t, hasSearch),
    );
  }

  Widget _searchRow(AppleThemeData theme, Widget pill, GlassTabSearch search, double s) {
    final Widget icon =
        searchIcon ?? GlassGlyph(GlassGlyphShape.search, size: 20.0, color: theme.colors.label);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double room = math.min(constraints.maxWidth, maxWidth + _barHeight + 10.0);
        final double width = lerpDouble(_barHeight, room - _barHeight - 10.0, s)!;
        // The field comes when there is room for it.
        final bool field = search.active && s > 0.5;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(child: pill),
            const SizedBox(width: 10.0),
            SizedBox(
              width: width,
              height: _barHeight,
              child: field
                  ? MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.35,
                      child: GlassSearchBar(
                        controller: search.controller,
                        focusNode: search.focusNode,
                        placeholder: search.placeholder,
                        semanticsLabel: search.semanticsLabel,
                        clearSemanticsLabel: search.clearSemanticsLabel,
                        onChanged: search.onChanged,
                        onSubmitted: search.onSubmitted,
                        autofocus: true,
                        tierPolicy: tierPolicy,
                        spec: spec,
                        enableHaptics: enableHaptics,
                      ),
                    )
                  : GlassSurface(
                      spec: spec ?? theme.glass,
                      tierPolicy: tierPolicy,
                      borderRadius: theme.radii.pill,
                      interactive: true,
                      hoverScale: 0.04,
                      hoverGlow: 0.16,
                      onPressed: () => search.onActiveChanged(true),
                      semanticsLabel: search.semanticsLabel,
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(color: theme.colors.label, size: 20),
                          child: icon,
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _withAccessory(AppleThemeData theme, Widget row, double t, bool hasSearch) {
    final double trailing = hasSearch ? _barHeight + 10.0 : 0.0;
    final double beside = _part(t, _aside, _closed);
    final double down = _part(t, _closed, 1);
    final Widget glass = GlassSurface(
      spec: spec ?? theme.glass,
      tierPolicy: tierPolicy,
      borderRadius: theme.radii.pill,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.35,
        child: Center(child: accessory),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth + trailing),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // The width of the tabs' pill right now.
          final double open = math.min(constraints.maxWidth - trailing, maxWidth);
          final double pill = lerpDouble(open, _barHeight, _part(t, 0, _closed))!;
          return SizedBox(
            height: lerpDouble(_barHeight + 8.0 + _accessoryHeight, _barHeight, down),
            child: Stack(
              children: <Widget>[
                Positioned(left: 0, right: 0, bottom: 0, child: row),
                PositionedDirectional(
                  start: (pill + 10.0) * beside,
                  end: trailing * beside,
                  bottom: lerpDouble(_barHeight + 8.0, (_barHeight - _accessoryHeight) / 2, down),
                  height: _accessoryHeight,
                  child: glass,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _collapsible({
    required double width,
    required double fullWidth,
    required bool hidden,
    required double opacity,
    required Widget child,
  }) => SizedBox(
    width: width,
    height: 50.0,
    child: ClipRect(
      child: OverflowBox(
        minWidth: fullWidth,
        maxWidth: fullWidth,
        child: ExcludeFocus(
          excluding: hidden,
          child: ExcludeSemantics(
            excluding: hidden,
            child: IgnorePointer(
              ignoring: hidden,
              child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    required this.item,
    required this.selected,
    required this.labelFactor,
    required this.onTap,
  });

  final GlassTabItem item;
  final bool selected;
  final double labelFactor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink = selected ? theme.colors.label : theme.colors.secondaryLabel;

    final bool marked = item.badgeLabel != null || (item.badge ?? 0) > 0;
    Widget icon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    if (marked) {
      icon = GlassBadge(count: item.badge, label: item.badgeLabel, child: icon);
    }

    return Semantics(
      button: true,
      value: marked ? item.badgeLabel ?? '${item.badge}' : null,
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
                  // Its count is the value of the tab, not a thing of its own.
                  child: marked ? ExcludeSemantics(child: icon) : icon,
                ),
                SizedBox(height: 2.0 * labelFactor),
                ClipRect(
                  child: Align(
                    heightFactor: labelFactor,
                    // Gone before it is cut in half.
                    child: Opacity(
                      opacity: ((labelFactor - 0.5) * 2).clamp(0.0, 1.0),
                      alwaysIncludeSemantics: true,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.caption2.copyWith(
                          color: ink,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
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
