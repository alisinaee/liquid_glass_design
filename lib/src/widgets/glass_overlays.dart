import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';

/// Descriptor for an action row inside [GlassContextMenu].
@immutable
class GlassMenuItem {
  /// Creates a [GlassMenuItem].
  const GlassMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.destructive = false,
  });

  /// Visible action title.
  final String label;

  /// Callback invoked when the item is chosen.
  final VoidCallback onSelected;

  /// Optional trailing or leading icon widget.
  final Widget? icon;

  /// Whether to style the item with destructive coral ink.
  final bool destructive;
}

/// Liquid Glass context menu surface listing interactive [GlassMenuItem] rows.
class GlassContextMenu extends StatelessWidget {
  /// Creates a [GlassContextMenu].
  const GlassContextMenu({
    super.key,
    required this.items,
    this.width = 232.0,
    this.borderRadius,
    this.tierPolicy,
    this.spec,
  });

  /// Ordered menu items.
  final List<GlassMenuItem> items;

  /// Menu width.
  final double width;

  /// Optional superellipse corner radius override.
  final double? borderRadius;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassSurface(
      spec: spec ?? theme.glass,
      tierPolicy: tierPolicy,
      borderRadius: borderRadius ?? theme.radii.row,
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < items.length; i++) ...<Widget>[
              _ContextMenuRow(item: items[i]),
              if (i < items.length - 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: ColoredBox(
                    color: theme.colors.separator.withValues(alpha: 0.45),
                    child: const SizedBox(height: 0.75),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContextMenuRow extends StatefulWidget {
  const _ContextMenuRow({required this.item});

  final GlassMenuItem item;

  @override
  State<_ContextMenuRow> createState() => _ContextMenuRowState();
}

class _ContextMenuRowState extends State<_ContextMenuRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink =
        widget.item.destructive ? theme.colors.coral.line : theme.colors.label;
    final Color hoverFill = _hovered
        ? (theme.brightness == Brightness.dark
            ? const Color(0x1FFFFFFF)
            : const Color(0x12000000))
        : const Color(0x00000000);

    return Semantics(
      button: true,
      label: widget.item.label,
      onTap: widget.item.onSelected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.item.onSelected,
          child: ColoredBox(
            color: hoverFill,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.item.label,
                      style: theme.typography.subheadline.copyWith(color: ink),
                    ),
                  ),
                  if (widget.item.icon != null)
                    IconTheme.merge(
                      data: IconThemeData(color: ink, size: 17.0),
                      child: widget.item.icon!,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating Liquid Glass popover panel suitable for desktop menus, inspectors,
/// and anchored callouts.
class GlassPopover extends StatelessWidget {
  /// Creates a [GlassPopover].
  const GlassPopover({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.borderRadius,
    this.maxWidth = 360.0,
    this.tierPolicy,
    this.spec,
  });

  /// Popover contents.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Optional superellipse corner radius override.
  final double? borderRadius;

  /// Maximum popover width.
  final double maxWidth;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: GlassSurface(
        spec: spec ?? theme.glass,
        tierPolicy: tierPolicy,
        borderRadius: borderRadius ?? theme.radii.row,
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Presents an adaptive Liquid Glass sheet: bottom sheet on compact viewports
/// (`width < 720`) and centered floating glass dialog on desktop/web.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double desktopMaxWidth = 520.0,
  bool barrierDismissible = true,
  GlassTierPolicy? tierPolicy,
}) {
  final AppleThemeData theme = AppleTheme.of(context);
  final bool isCompact = MediaQuery.sizeOf(context).width < 720.0;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: const Color(0x73000000),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (BuildContext dialogContext, _, __) {
      final Widget body = AppleTheme(
        data: theme,
        child: Builder(builder: builder),
      );

      if (isCompact) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 48.0, 12.0, 12.0),
            child: GlassSurface(
              spec: theme.glass,
              tierPolicy: tierPolicy,
              borderRadius: theme.radii.card,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.separator.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                    child: const SizedBox(width: 40.0, height: 4.0),
                  ),
                  const SizedBox(height: 14.0),
                  Flexible(child: body),
                ],
              ),
            ),
          ),
        );
      }

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktopMaxWidth),
            child: GlassSurface(
              spec: theme.glass,
              tierPolicy: tierPolicy,
              borderRadius: theme.radii.card,
              padding: const EdgeInsets.all(24.0),
              child: body,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      _,
      Widget child,
    ) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: isCompact ? const Offset(0, 0.14) : const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Collapsible Liquid Glass sidebar surface for desktop and web layouts.
class GlassSidebar extends StatelessWidget {
  /// Creates a [GlassSidebar].
  const GlassSidebar({
    super.key,
    required this.child,
    this.width = 250.0,
    this.collapsed = false,
    this.padding = const EdgeInsets.all(14.0),
    this.borderRadius,
    this.tierPolicy,
    this.spec,
  });

  /// Sidebar content.
  final Widget child;

  /// Expanded sidebar width.
  final double width;

  /// Whether the sidebar is collapsed out of view.
  final bool collapsed;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Optional superellipse radius override.
  final double? borderRadius;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedContainer(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: collapsed ? 0.0 : width,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      child: collapsed
          ? const SizedBox.shrink()
          : GlassSurface(
              spec: spec ?? theme.glass,
              tierPolicy: tierPolicy,
              borderRadius: borderRadius ?? theme.radii.row,
              padding: padding,
              child: child,
            ),
    );
  }
}

/// Responsive desktop/web split view combining a collapsible [GlassSidebar]
/// with a main detail canvas.
class GlassSplitView extends StatelessWidget {
  /// Creates a [GlassSplitView].
  const GlassSplitView({
    super.key,
    required this.sidebar,
    required this.detail,
    this.sidebarWidth = 256.0,
    this.sidebarCollapsed = false,
    this.gap = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.tierPolicy,
  });

  /// Navigation sidebar widget.
  final Widget sidebar;

  /// Primary content detail widget.
  final Widget detail;

  /// Width of the expanded sidebar.
  final double sidebarWidth;

  /// Whether the sidebar is hidden.
  final bool sidebarCollapsed;

  /// Spacing between sidebar and detail pane.
  final double gap;

  /// Outer padding around the split view.
  final EdgeInsetsGeometry padding;

  /// Optional rendering tier policy for the sidebar.
  final GlassTierPolicy? tierPolicy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GlassSidebar(
            width: sidebarWidth,
            collapsed: sidebarCollapsed,
            tierPolicy: tierPolicy,
            child: sidebar,
          ),
          if (!sidebarCollapsed) SizedBox(width: gap),
          Expanded(child: detail),
        ],
      ),
    );
  }
}
