import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';

Color _ink(BuildContext context) => AppleTheme.of(context).colors.label;

/// A round button of a bar. It is not glass itself: a bar is glass already.
Widget _barIcon(IconData icon, String label) =>
    IconButton(onPressed: () {}, tooltip: label, icon: Icon(icon, size: 20));

Widget _navigationBar(BuildContext context) => GlassNavigationBar(
  title: const Text('Library'),
  leading: _barIcon(Icons.arrow_back_ios_new_rounded, 'Back'),
  trailing: _barIcon(Icons.more_horiz_rounded, 'More'),
);

/// A small framed screen, for bars that need content under them.
Widget _screen(BuildContext context, Widget child, {double height = 220}) =>
    Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: ShapeDecoration(
        shape: SuperellipseBorder(
          radius: 22,
          side: BorderSide(color: _ink(context).withValues(alpha: 0.18)),
        ),
      ),
      // Content, not glass: a solid ground, so that it can be read.
      decoration: ShapeDecoration(
        color: AppleTheme.of(
          context,
        ).colors.elevatedBackground.withValues(alpha: 0.74),
        shape: const SuperellipseBorder(radius: 22),
      ),
      // Its own group, so that the shadows of its glass stay inside the frame.
      child: GlassLayerGroup(child: child),
    );

Widget _line(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
  child: Text(
    text,
    style: AppleTheme.of(
      context,
    ).typography.body.copyWith(color: _ink(context)),
  ),
);

Widget _sliver(BuildContext context) => _screen(
  context,
  CustomScrollView(
    primary: false,
    slivers: <Widget>[
      const SliverGlassNavigationBar(title: Text('Inbox')),
      SliverList.builder(
        itemCount: 14,
        itemBuilder: (BuildContext context, int i) =>
            _line(context, 'Message ${i + 1}'),
      ),
    ],
  ),
);

const List<GlassTabItem> _tabs = <GlassTabItem>[
  GlassTabItem(
    label: 'Home',
    icon: Icon(Icons.home_outlined),
    activeIcon: Icon(Icons.home_rounded),
  ),
  GlassTabItem(
    label: 'Browse',
    icon: Icon(Icons.grid_view_outlined),
    activeIcon: Icon(Icons.grid_view_rounded),
  ),
  GlassTabItem(
    label: 'Library',
    icon: Icon(Icons.library_music_outlined),
    activeIcon: Icon(Icons.library_music_rounded),
  ),
];

Widget _tabBar(
  BuildContext context, {
  bool minimized = false,
  bool accessory = false,
}) => Keep<(int, bool)>(
  (0, minimized),
  (BuildContext context, (int, bool) v, ValueChanged<(int, bool)> set) =>
      GlassTabBar(
        items: _tabs,
        currentIndex: v.$1,
        // A tap on the only tab of a minimized bar brings the others back.
        onTap: (int i) => set((i, false)),
        minimized: v.$2,
        searchIcon: const Icon(Icons.search_rounded),
        onSearchTap: () {},
        accessory: accessory ? _player(context) : null,
      ),
);

Widget _player(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Row(
    children: <Widget>[
      Icon(Icons.music_note_rounded, size: 20, color: _ink(context)),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          'Morning light',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppleTheme.of(
            context,
          ).typography.subheadline.copyWith(color: _ink(context)),
        ),
      ),
      IconButton(
        onPressed: () {},
        tooltip: 'Play',
        icon: Icon(Icons.play_arrow_rounded, color: _ink(context)),
      ),
    ],
  ),
);

Widget _toolbar(BuildContext context) => GlassToolbar(
  children: <GlassToolbarEntry>[
    GlassToolbarGroup(<GlassToolbarItem>[
      GlassToolbarItem(
        onPressed: () {},
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        semanticsLabel: 'Back',
      ),
    ]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup(<GlassToolbarItem>[
      GlassToolbarItem(
        onPressed: () {},
        icon: const Icon(Icons.ios_share_rounded),
        semanticsLabel: 'Share',
      ),
      GlassToolbarItem(
        onPressed: () {},
        icon: const Icon(Icons.favorite_border_rounded),
        semanticsLabel: 'Favourite',
      ),
    ]),
    const GlassToolbarSpacer.fixed(),
    GlassToolbarGroup(<GlassToolbarItem>[
      GlassToolbarItem(onPressed: () {}, label: 'Done'),
    ]),
  ],
);

Widget _buttonGroup(BuildContext context, {Axis axis = Axis.horizontal}) =>
    GlassButtonGroup(
      axis: axis,
      items: <GlassToolbarItem>[
        GlassToolbarItem(
          onPressed: () {},
          icon: const Icon(Icons.format_bold_rounded),
          semanticsLabel: 'Bold',
        ),
        GlassToolbarItem(
          onPressed: () {},
          icon: const Icon(Icons.format_italic_rounded),
          semanticsLabel: 'Italic',
        ),
        GlassToolbarItem(
          onPressed: () {},
          icon: const Icon(Icons.format_underlined_rounded),
          semanticsLabel: 'Underline',
        ),
        const GlassToolbarItem(
          onPressed: null,
          icon: Icon(Icons.link_rounded),
          semanticsLabel: 'Link',
        ),
      ],
    );

Widget _sideRow(
  BuildContext context,
  IconData icon,
  String text, {
  bool on = false,
}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
  decoration: ShapeDecoration(
    color: on ? _ink(context).withValues(alpha: 0.12) : null,
    shape: const SuperellipseBorder(radius: 12),
  ),
  child: Row(
    children: <Widget>[
      Icon(icon, size: 18, color: _ink(context)),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppleTheme.of(
            context,
          ).typography.subheadline.copyWith(color: _ink(context)),
        ),
      ),
    ],
  ),
);

Widget _sidebarContent(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    _sideRow(context, Icons.inbox_rounded, 'Inbox', on: true),
    _sideRow(context, Icons.send_rounded, 'Sent'),
    _sideRow(context, Icons.archive_outlined, 'Archive'),
  ],
);

Widget _sidebar(BuildContext context) => Keep<bool>(
  false,
  (BuildContext context, bool collapsed, ValueChanged<bool> set) => SizedBox(
    height: 180,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GlassSidebar(
          width: 180,
          collapsed: collapsed,
          padding: const EdgeInsets.all(10),
          child: _sidebarContent(context),
        ),
        Expanded(
          child: Center(
            child: Plate(
              padding: EdgeInsets.zero,
              radius: 22,
              child: IconButton(
                onPressed: () => set(!collapsed),
                tooltip: collapsed ? 'Show sidebar' : 'Hide sidebar',
                icon: Icon(Icons.view_sidebar_outlined, color: _ink(context)),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);

Widget _splitView(BuildContext context) => SizedBox(
  height: 200,
  child: GlassSplitView(
    sidebarWidth: 150,
    padding: EdgeInsets.zero,
    gap: 12,
    sidebar: _sidebarContent(context),
    detail: _screen(
      context,
      ListView(
        primary: false,
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: <Widget>[
          for (int i = 1; i <= 8; i++) _line(context, 'Note $i'),
        ],
      ),
      height: 200,
    ),
  ),
);

Widget _scrollEdge(BuildContext context) => _screen(
  context,
  height: 200,
  GlassScrollEdge(
    top: 56,
    bottom: 56,
    child: ListView(
      primary: false,
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: <Widget>[
        for (int i = 1; i <= 16; i++)
          _line(context, 'Row $i fades at the edges'),
      ],
    ),
  ),
);

final List<Entry> barEntries = <Entry>[
  Entry(
    slug: 'navigation-bar',
    shotWidth: 320,
    name: 'GlassNavigationBar',
    category: Category.bars,
    summary: 'A title between a way back and the actions of the screen.',
    demo: _navigationBar,
    width: 320,
    code: '''
GlassNavigationBar(
  title: const Text('Library'),
  leading: IconButton(onPressed: back, icon: const Icon(Icons.arrow_back)),
  trailing: IconButton(onPressed: more, icon: const Icon(Icons.more_horiz)),
)''',
  ),
  Entry(
    slug: 'sliver-navigation-bar',
    shotWidth: 290,
    name: 'SliverGlassNavigationBar',
    category: Category.bars,
    summary:
        'A large title that becomes a small one as the content scrolls under the bar.',
    demo: _sliver,
    width: 320,
    code: '''
CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message \$i'),
    ),
  ],
)''',
  ),
  Entry(
    slug: 'tab-bar',
    shotWidth: 330,
    name: 'GlassTabBar',
    category: Category.bars,
    summary:
        'A floating capsule of tabs with its own search button. It can shrink to the current '
        'tab while content scrolls, with an accessory such as a mini player beside it.',
    demo: _tabBar,
    width: 340,
    states: <(String, WidgetBuilder)>[
      (
        'With an accessory',
        (BuildContext context) => _tabBar(context, accessory: true),
      ),
      (
        'Minimized, accessory inline',
        (BuildContext context) =>
            _tabBar(context, accessory: true, minimized: true),
      ),
    ],
    code: '''
GlassTabBar(
  items: const [
    GlassTabItem(label: 'Home', icon: Icon(Icons.home)),
    GlassTabItem(label: 'Library', icon: Icon(Icons.library_music)),
  ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: scrollingDown,
  accessory: const Text('Morning light'),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)''',
  ),
  Entry(
    slug: 'toolbar',
    shotWidth: 300,
    name: 'GlassToolbar',
    category: Category.bars,
    summary: 'Actions in groups of glass, set apart by spacers.',
    demo: _toolbar,
    width: 320,
    code: '''
GlassToolbar(
  children: [
    GlassToolbarGroup([
      GlassToolbarItem(
        onPressed: back,
        icon: const Icon(Icons.arrow_back),
        semanticsLabel: 'Back',
      ),
    ]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)''',
  ),
  Entry(
    slug: 'button-group',
    shotWidth: 190,
    name: 'GlassButtonGroup',
    category: Category.bars,
    summary: 'Related actions on one capsule, lying or standing.',
    demo: _buttonGroup,
    states: <(String, WidgetBuilder)>[
      (
        'Vertical',
        (BuildContext context) => _buttonGroup(context, axis: Axis.vertical),
      ),
    ],
    code: '''
GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: bold,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: italic,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
  ],
)''',
  ),
  Entry(
    slug: 'sidebar',
    shotWidth: 260,
    name: 'GlassSidebar',
    category: Category.bars,
    summary: 'A pane of navigation at the side that can be put away.',
    demo: _sidebar,
    width: 300,
    code: '''
GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)''',
  ),
  Entry(
    slug: 'split-view',
    shotWidth: 340,
    name: 'GlassSplitView',
    category: Category.bars,
    summary: 'A glass sidebar beside the content it chooses.',
    demo: _splitView,
    width: 340,
    code: '''
GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)''',
  ),
  Entry(
    slug: 'scroll-edge',
    shotWidth: 280,
    name: 'GlassScrollEdge',
    category: Category.bars,
    summary:
        'Content fades out where it runs under a floating bar, with no hard line.',
    demo: _scrollEdge,
    width: 280,
    code: '''
GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)''',
  ),
];
