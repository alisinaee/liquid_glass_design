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
      GlassPressable(
        onPressed: done ?? () {},
        fill: const Color(0xFF0066D6),
        child: Text(
          'Done',
          style: theme.typography.headline.copyWith(color: Colors.white),
        ),
      ),
    ],
  );
}

void _openSheet(BuildContext context) => showGlassSheet<void>(
  context: context,
  builder: (BuildContext sheet) =>
      _sheetBody(sheet, done: () => Navigator.of(sheet).pop()),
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

final List<Demo> overlayEntries = <Demo>[
  Demo(
    slug: 'menu-button',
    height: 80,
    shotWidth: 240,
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
  ),
  Demo(
    slug: 'context-menu',
    height: 160,
    shotWidth: 240,
    demo: _contextMenu,
    width: 240,
  ),
  Demo(
    slug: 'popover',
    height: 130,
    shotWidth: 260,
    demo: _popover,
    width: 260,
    open: (BuildContext context) => showGlassPopover<void>(
      context: context,
      maxWidth: 260,
      builder: (BuildContext context) => const Text('48 of 64 GB are used.'),
    ),
  ),
  Demo(
    slug: 'sheet',
    height: 200,
    shotWidth: 300,
    demo: (BuildContext context) => GlassSheet(child: _sheetBody(context)),
    open: _openSheet,
  ),
  Demo(
    slug: 'alert',
    height: 190,
    shotWidth: 300,
    demo: (BuildContext context) => const GlassAlert<void>(
      title: _alertTitle,
      message: _alertMessage,
      actions: _alertActions,
    ),
    open: _openAlert,
  ),
  Demo(
    slug: 'action-sheet',
    height: 240,
    shotWidth: 290,
    demo: (BuildContext context) => const GlassAlert<void>(
      title: 'This photo',
      stacked: true,
      actions: <GlassAlertAction<void>>[
        ..._sheetActions,
        GlassAlertAction<void>(label: 'Cancel', role: GlassActionRole.cancel),
      ],
    ),
    open: _openActions,
  ),
  Demo(
    slug: 'toast',
    height: 80,
    shotWidth: 236,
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
  ),
];

void _nothing() {}
