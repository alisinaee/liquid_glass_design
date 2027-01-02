import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';
import 'glass_route.dart';
import 'glass_sheet_detents.dart';

/// Descriptor for an action row inside [GlassContextMenu].
@immutable
class GlassMenuItem {
  /// Creates a [GlassMenuItem].
  const GlassMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.destructive = false,
    this.subtitle,
    this.enabled = true,
    this.selected,
  }) : submenu = null,
       section = null;

  /// A row that opens [items] in place of the menu, SwiftUI's `Menu` inside a menu.
  const GlassMenuItem.submenu({
    required this.label,
    required List<GlassMenuItem> items,
    this.icon,
    this.subtitle,
    this.enabled = true,
  }) : submenu = items,
       section = null,
       selected = null,
       destructive = false,
       onSelected = _nothing;

  /// [items] set apart by a line, under an optional [title]: SwiftUI's `Section`.
  const GlassMenuItem.section({String? title, required List<GlassMenuItem> items})
    : label = title ?? '',
      section = items,
      submenu = null,
      icon = null,
      subtitle = null,
      enabled = true,
      selected = null,
      destructive = false,
      onSelected = _nothing;

  static void _nothing() {}

  /// Visible action title.
  final String label;

  /// Callback invoked when the item is chosen.
  final VoidCallback onSelected;

  /// Optional trailing or leading icon widget.
  final Widget? icon;

  /// Whether to style the item with destructive coral ink.
  final bool destructive;

  /// A second, smaller line.
  final String? subtitle;

  /// Whether it can be chosen.
  final bool enabled;

  /// `true` puts a check mark before it. With any item of a list given `true` or `false`, all
  /// of them keep room for the mark.
  final bool? selected;

  /// The rows of a [GlassMenuItem.submenu].
  final List<GlassMenuItem>? submenu;

  /// The rows of a [GlassMenuItem.section].
  final List<GlassMenuItem>? section;
}

/// [item] with [close] called before whatever it, or a row inside it, does. Internal.
GlassMenuItem glassMenuItemClosing(GlassMenuItem item, VoidCallback close) {
  List<GlassMenuItem> wrap(List<GlassMenuItem> items) => <GlassMenuItem>[
    for (final GlassMenuItem i in items) glassMenuItemClosing(i, close),
  ];
  if (item.section case final List<GlassMenuItem> rows) {
    return GlassMenuItem.section(title: item.label, items: wrap(rows));
  }
  if (item.submenu case final List<GlassMenuItem> rows) {
    return GlassMenuItem.submenu(
      label: item.label,
      items: wrap(rows),
      icon: item.icon,
      subtitle: item.subtitle,
      enabled: item.enabled,
    );
  }
  return GlassMenuItem(
    label: item.label,
    icon: item.icon,
    destructive: item.destructive,
    subtitle: item.subtitle,
    enabled: item.enabled,
    selected: item.selected,
    onSelected: () {
      close();
      item.onSelected();
    },
  );
}

/// Liquid Glass context menu surface listing interactive [GlassMenuItem] rows, with sections,
/// check marks and submenus. A submenu takes the place of its menu, under a row that leads
/// back. The right and left arrow keys open and leave it, mirrored right to left.
class GlassContextMenu extends StatefulWidget {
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
  State<GlassContextMenu> createState() => _GlassContextMenuState();
}

class _GlassContextMenuState extends State<GlassContextMenu> {
  // The way down into the submenus, by the labels of their rows, so that it holds when the
  // items are built anew.
  final List<String> _path = <String>[];
  // The row that takes the focus after a move: the way back, or the submenu that was left.
  final FocusNode _landing = FocusNode();
  String? _left;

  @override
  void dispose() {
    _landing.dispose();
    super.dispose();
  }

  static Iterable<GlassMenuItem> _flat(List<GlassMenuItem> items) =>
      items.expand((GlassMenuItem i) => i.section ?? <GlassMenuItem>[i]);

  void _moved() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _landing.context != null) _landing.requestFocus();
  });

  void _enter(GlassMenuItem item) {
    setState(() {
      _path.add(item.label);
      _left = null;
    });
    _moved();
  }

  void _back() {
    if (_path.isEmpty) return;
    setState(() => _left = _path.removeLast());
    _moved();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    List<GlassMenuItem> items = widget.items;
    String? title;
    for (final String label in _path) {
      final GlassMenuItem? into = _flat(
        items,
      ).where((GlassMenuItem i) => i.submenu != null && i.label == label).firstOrNull;
      if (into == null) break;
      items = into.submenu!;
      title = into.label;
    }
    final bool marks = _flat(items).any((GlassMenuItem i) => i.selected != null);

    Widget line(double height) => Padding(
      padding: EdgeInsets.symmetric(horizontal: height > 1 ? 0.0 : 12.0),
      child: ColoredBox(
        color: theme.colors.separator.withValues(alpha: 0.45),
        child: SizedBox(height: height),
      ),
    );

    Widget row(GlassMenuItem item) => _ContextMenuRow(
      key: ValueKey<String>(item.label),
      item: item,
      marks: marks,
      focusNode: item.submenu != null && item.label == _left ? _landing : null,
      onPressed: !item.enabled
          ? null
          : item.submenu != null
          ? () => _enter(item)
          : item.onSelected,
    );

    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final GlassMenuItem item = items[i];
      final List<GlassMenuItem>? section = item.section;
      if (i > 0) {
        rows.add(line(section != null || items[i - 1].section != null ? 6.0 : 0.75));
      }
      if (section == null) {
        rows.add(row(item));
        continue;
      }
      if (item.label.isNotEmpty) {
        rows.add(
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14.0, 6.0, 14.0, 2.0),
              child: Text(
                item.label,
                style: theme.typography.caption1.copyWith(color: theme.colors.secondaryLabel),
              ),
            ),
          ),
        );
      }
      for (int j = 0; j < section.length; j++) {
        if (j > 0) rows.add(line(0.75));
        rows.add(row(section[j]));
      }
    }

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        SingleActivator(rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft): _back,
      },
      child: GlassEntering(
        builder: (double presence, Widget child) => GlassSurface(
          spec: widget.spec ?? theme.glass,
          tierPolicy: widget.tierPolicy,
          borderRadius: widget.borderRadius ?? theme.radii.row,
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          presence: presence,
          child: child,
        ),
        child: SizedBox(
          width: widget.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (title != null) ...<Widget>[
                _BackRow(title: title, focusNode: _landing, onPressed: _back),
                line(0.75),
              ],
              ...rows,
            ],
          ),
        ),
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow({required this.title, required this.focusNode, required this.onPressed});

  final String title;
  final FocusNode focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticsLabel: 'Back from $title',
      radius: theme.radii.tap,
      enableHaptics: false,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      child: Row(
        children: <Widget>[
          Transform.flip(
            flipX: true,
            child: GlassGlyph(GlassGlyphShape.chevron, size: 14.0, color: theme.colors.label),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              title,
              style: theme.typography.subheadline.copyWith(
                color: theme.colors.label,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContextMenuRow extends StatelessWidget {
  const _ContextMenuRow({
    super.key,
    required this.item,
    required this.marks,
    required this.onPressed,
    this.focusNode,
  });

  final GlassMenuItem item;
  final bool marks;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink = item.destructive ? theme.colors.coral.line : theme.colors.label;
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final bool more = item.submenu != null;

    final Widget pressable = GlassPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticsLabel: <String>[item.label, ?item.subtitle, if (more) 'submenu'].join(', '),
      selected: item.selected,
      radius: theme.radii.tap,
      enableHaptics: false,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      child: Row(
        children: <Widget>[
          if (marks)
            SizedBox(
              width: 22.0,
              child: item.selected == true
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlassGlyph(GlassGlyphShape.check, size: 15.0, color: ink),
                    )
                  : null,
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(item.label, style: theme.typography.subheadline.copyWith(color: ink)),
                if (item.subtitle case final String subtitle)
                  Text(
                    subtitle,
                    style: theme.typography.caption1.copyWith(color: theme.colors.secondaryLabel),
                  ),
              ],
            ),
          ),
          if (item.icon != null)
            IconTheme.merge(
              data: IconThemeData(color: ink, size: 17.0),
              child: item.icon!,
            ),
          if (more) ...<Widget>[
            const SizedBox(width: 8.0),
            GlassGlyph(GlassGlyphShape.chevron, size: 14.0, color: theme.colors.secondaryLabel),
          ],
        ],
      ),
    );
    if (!more || onPressed == null) return pressable;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        SingleActivator(rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight):
            onPressed!,
      },
      child: pressable,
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
      child: GlassEntering(
        builder: (double presence, Widget child) => GlassSurface(
          spec: spec ?? theme.glass,
          tierPolicy: tierPolicy,
          borderRadius: borderRadius ?? theme.radii.row,
          padding: padding,
          presence: presence,
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// Shows a [GlassPopover] beside the widget of [context], below it where there is more room and
/// above it otherwise. A tap outside, escape or the back button closes it. Returns what it is
/// popped with.
///
/// [context] is that of the anchor, such as a button: take it from a `Builder` around it.
///
/// With [useRootNavigator] false it goes into the nearest [Navigator] instead of the app's,
/// so that a navigator inside a [GlassScene] or a framed part of the screen keeps it there.
Future<T?> showGlassPopover<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 320.0,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16.0),
  bool barrierDismissible = true,
  GlassTierPolicy? tierPolicy,
  GlassOpticalSpec? spec,
  bool useRootNavigator = true,
}) {
  final NavigatorState navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final RenderBox box = context.findRenderObject()! as RenderBox;
  final RenderBox overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final Rect anchor = MatrixUtils.transformRect(
    box.getTransformTo(overlay),
    Offset.zero & box.size,
  );
  final bool below = anchor.center.dy < overlay.size.height / 2;
  return showGlassRoute<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierLabel: 'Dismiss',
    barrierDismissible: barrierDismissible,
    barrierColor: const Color(0x00000000),
    scaleAlignment: Alignment(
      (anchor.center.dx / overlay.size.width) * 2 - 1,
      (anchor.center.dy / overlay.size.height) * 2 - 1,
    ),
    builder: (BuildContext popover) => CustomSingleChildLayout(
      delegate: GlassAnchorLayout(
        anchor,
        MediaQuery.paddingOf(popover) + const EdgeInsets.all(8.0),
        below,
        Directionality.of(popover),
        centered: true,
      ),
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        child: FocusScope(
          autofocus: true,
          child: GlassPopover(
            maxWidth: maxWidth,
            padding: padding,
            tierPolicy: tierPolicy,
            spec: spec,
            child: SingleChildScrollView(child: Builder(builder: builder)),
          ),
        ),
      ),
    ),
  );
}

/// Presents an adaptive Liquid Glass sheet: bottom sheet on compact viewports
/// (`width < 720`) and centered floating glass dialog on desktop/web. It slides
/// in while its glass appears; with animations turned off it is just there.
///
/// With [detents] the bottom sheet rests at those heights, starting at [initialDetent] or the
/// lowest: it floats inset from the edges and grows to them at [GlassSheetDetent.large]. Drag it,
/// or focus its grabber and use the up and down arrows. Its content then gets a set height, so
/// let long content scroll; a scroll view keeps its own drags. The centered dialog of wide
/// windows has no detents.
///
/// With [useRootNavigator] false it goes into the nearest [Navigator] instead of the app's,
/// so that a navigator inside a [GlassScene] or a framed part of the screen keeps it there.
/// The width of that navigator then decides between the sheet and the dialog.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double desktopMaxWidth = 520.0,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0x73000000),
  GlassTierPolicy? tierPolicy,
  List<GlassSheetDetent>? detents,
  GlassSheetDetent? initialDetent,
  bool useRootNavigator = true,
}) {
  assert(detents == null || detents.isNotEmpty);
  assert(initialDetent == null || (detents?.contains(initialDetent) ?? false));
  final AppleThemeData theme = AppleTheme.of(context);
  final RenderObject? frame = useRootNavigator
      ? null
      : Navigator.of(context).overlay?.context.findRenderObject();
  final double width = frame is RenderBox && frame.hasSize
      ? frame.size.width
      : MediaQuery.sizeOf(context).width;
  final bool isCompact = width < 720.0;

  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: barrierColor,
    transitionDuration: glassEntranceDuration(context, const Duration(milliseconds: 240)),
    pageBuilder: (BuildContext dialogContext, _, _) {
      final Widget body = AppleTheme(
        data: theme,
        child: GlassTextDefaults(child: Builder(builder: builder)),
      );

      if (isCompact && detents != null) {
        return AppleTheme(
          data: theme,
          child: GlassDetentSheet(
            detents: detents,
            initialDetent: initialDetent,
            dismissible: barrierDismissible,
            tierPolicy: tierPolicy,
            child: body,
          ),
        );
      }

      final Widget sheet = GlassSheet(showGrabber: isCompact, tierPolicy: tierPolicy, child: body);
      if (isCompact) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(padding: const EdgeInsets.fromLTRB(12.0, 48.0, 12.0, 12.0), child: sheet),
        );
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktopMaxWidth),
            child: sheet,
          ),
        ),
      );
    },
    transitionBuilder: (BuildContext context, Animation<double> animation, _, Widget child) {
      final CurvedAnimation curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return SlideTransition(
        position: Tween<Offset>(
          begin: isCompact ? const Offset(0, 0.14) : const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: GlassEntrance(animation: curved, child: child),
      );
    },
  );
}

/// The glass panel of a sheet. [showGlassSheet] brings it up over the screen;
/// use it by itself to place it in a layout of your own.
class GlassSheet extends StatelessWidget {
  /// Creates a [GlassSheet].
  const GlassSheet({
    super.key,
    required this.child,
    this.showGrabber = true,
    this.tierPolicy,
    this.spec,
  });

  /// Sheet contents.
  final Widget child;

  /// Whether the short bar of a bottom sheet is drawn at the top.
  final bool showGrabber;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassEntering(
      builder: (double presence, Widget child) => GlassSurface(
        spec: spec ?? theme.glass,
        tierPolicy: tierPolicy,
        borderRadius: theme.radii.card,
        padding: EdgeInsets.all(showGrabber ? 20.0 : 24.0),
        presence: presence,
        child: child,
      ),
      child: showGrabber
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.label.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999.0),
                  ),
                  child: const SizedBox(width: 40.0, height: 4.0),
                ),
                const SizedBox(height: 14.0),
                Flexible(child: child),
              ],
            )
          : child,
    );
  }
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
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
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
