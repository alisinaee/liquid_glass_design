import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';

Color _ink(BuildContext context) => AppleTheme.of(context).colors.label;

List<GlassMenuItem> _items() => <GlassMenuItem>[
  GlassMenuItem(
    label: 'Copy',
    icon: const Icon(Icons.copy_rounded),
    onSelected: () {},
  ),
  GlassMenuItem(
    label: 'Share',
    icon: const Icon(Icons.ios_share_rounded),
    onSelected: () {},
  ),
  GlassMenuItem(
    label: 'Delete',
    icon: const Icon(Icons.delete_outline_rounded),
    destructive: true,
    onSelected: () {},
  ),
];

Widget _menuButton(BuildContext context) => GlassMenuButton(
  semanticsLabel: 'More actions',
  items: _items(),
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(Icons.more_horiz_rounded),
      SizedBox(width: 8),
      Text('Actions'),
    ],
  ),
);

Widget _contextMenu(BuildContext context) => GlassContextMenu(items: _items());

Widget _popover(BuildContext context) {
  final AppleThemeData theme = AppleTheme.of(context);
  return GlassPopover(
    maxWidth: 260,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Storage',
          style: theme.typography.headline.copyWith(color: _ink(context)),
        ),
        const SizedBox(height: 4),
        Text(
          '48 of 64 GB are used.',
          style: theme.typography.footnote.copyWith(
            color: theme.colors.secondaryLabel,
          ),
        ),
        const SizedBox(height: 14),
        const GlassProgress.linear(value: 0.75, semanticsLabel: 'Storage used'),
      ],
    ),
  );
}

Widget _sheetBody(BuildContext context, {VoidCallback? done}) {
  final AppleThemeData theme = AppleTheme.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        'Add to a playlist',
        textAlign: TextAlign.center,
        style: theme.typography.headline.copyWith(color: _ink(context)),
      ),
      const SizedBox(height: 6),
      Text(
        'A sheet holds a short task over the screen.',
        textAlign: TextAlign.center,
        style: theme.typography.footnote.copyWith(
          color: theme.colors.secondaryLabel,
        ),
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: done ?? () {},
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFF0066D6),
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(44),
        ),
        child: const Text('Done'),
      ),
    ],
  );
}

void _openSheet(BuildContext context) => showGlassSheet<void>(
  context: context,
  builder: (BuildContext sheet) => Material(
    type: MaterialType.transparency,
    child: _sheetBody(sheet, done: () => Navigator.of(sheet).pop()),
  ),
);

const List<GlassAlertAction<void>> _alertActions = <GlassAlertAction<void>>[
  GlassAlertAction<void>(label: 'Cancel', role: GlassActionRole.cancel),
  GlassAlertAction<void>(label: 'Allow', isDefault: true),
];
const String _alertTitle = 'Allow notifications?';
const String _alertMessage = 'You can change this later in Settings.';

void _openAlert(BuildContext context) => showGlassAlert<void>(
  context: context,
  title: _alertTitle,
  message: _alertMessage,
  actions: _alertActions,
);

const List<GlassAlertAction<void>> _sheetActions = <GlassAlertAction<void>>[
  GlassAlertAction<void>(label: 'Duplicate'),
  GlassAlertAction<void>(
    label: 'Delete photo',
    role: GlassActionRole.destructive,
  ),
];

void _openActions(BuildContext context) => showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: _sheetActions,
);

void _openToast(BuildContext context) => showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: () {},
);

final List<Entry> overlayEntries = <Entry>[
  Entry(
    slug: 'menu-button',
    shotWidth: 240,
    name: 'GlassMenuButton',
    category: Category.overlays,
    summary: 'A button that opens its menu right beside itself.',
    demo: _menuButton,
    // A picture shows it open, with the same two widgets.
    shot: (BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _menuButton(context),
        const SizedBox(height: 8),
        _contextMenu(context),
      ],
    ),
    code: '''
GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)''',
  ),
  Entry(
    slug: 'context-menu',
    shotWidth: 240,
    name: 'GlassContextMenu',
    category: Category.overlays,
    summary: 'The panel of a menu, to place where you need it.',
    demo: _contextMenu,
    width: 240,
    code: '''
GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)''',
  ),
  Entry(
    slug: 'popover',
    shotWidth: 260,
    name: 'GlassPopover',
    category: Category.overlays,
    summary: 'A small pane of detail next to what it explains.',
    demo: _popover,
    width: 260,
    open: (BuildContext context) => showGlassPopover<void>(
      context: context,
      maxWidth: 260,
      builder: (BuildContext context) => const Text('48 of 64 GB are used.'),
    ),
    code: '''
Builder(
  // The popover opens beside the widget of this context.
  builder: (context) => GlassButton(
    onPressed: () => showGlassPopover<void>(
      context: context,
      builder: (context) => const Text('48 of 64 GB are used.'),
    ),
    child: const Text('Storage'),
  ),
)

// The panel by itself, placed by your app:
const GlassPopover(child: Text('48 of 64 GB are used.'))''',
  ),
  Entry(
    slug: 'sheet',
    shotWidth: 300,
    name: 'showGlassSheet',
    category: Category.overlays,
    summary: 'From the bottom on a phone, in the middle on a wide screen.',
    demo: (BuildContext context) => GlassSheet(child: _sheetBody(context)),
    open: _openSheet,
    code: '''
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);''',
  ),
  Entry(
    slug: 'alert',
    shotWidth: 300,
    name: 'showGlassAlert',
    category: Category.overlays,
    summary: 'A question that must be answered before going on.',
    demo: (BuildContext context) => const GlassAlert<void>(
      title: _alertTitle,
      message: _alertMessage,
      actions: _alertActions,
    ),
    open: _openAlert,
    code: '''
final bool? allow = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  actions: const [
    GlassAlertAction(
      label: 'Cancel',
      value: false,
      role: GlassActionRole.cancel,
    ),
    GlassAlertAction(label: 'Allow', value: true, isDefault: true),
  ],
);''',
  ),
  Entry(
    slug: 'action-sheet',
    shotWidth: 290,
    name: 'showGlassActionSheet',
    category: Category.overlays,
    summary: 'Choices about one thing, with a way out.',
    demo: (BuildContext context) => const GlassAlert<void>(
      title: 'This photo',
      stacked: true,
      actions: <GlassAlertAction<void>>[
        ..._sheetActions,
        GlassAlertAction<void>(label: 'Cancel', role: GlassActionRole.cancel),
      ],
    ),
    open: _openActions,
    code: '''
showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
    GlassAlertAction(label: 'Duplicate', onPressed: duplicate),
    GlassAlertAction(
      label: 'Delete photo',
      role: GlassActionRole.destructive,
      onPressed: delete,
    ),
  ],
);''',
  ),
  Entry(
    slug: 'toast',
    shotWidth: 236,
    name: 'showGlassToast',
    category: Category.overlays,
    summary: 'A short note at the top that goes away by itself.',
    demo: (BuildContext context) => const Center(
      heightFactor: 1,
      child: GlassToast(
        message: 'Moved to Archive',
        icon: Icon(Icons.archive_outlined),
        actionLabel: 'Undo',
        onAction: _nothing,
      ),
    ),
    open: _openToast,
    code: '''
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);''',
  ),
];

void _nothing() {}
