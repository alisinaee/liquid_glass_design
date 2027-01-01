import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog.dart';
import '../entry.dart';
import 'common.dart';

const Map<Category, (String, IconData, IconData)> _tabs =
    <Category, (String, IconData, IconData)>{
      Category.material: (
        'Material',
        Icons.water_drop_outlined,
        Icons.water_drop_rounded,
      ),
      Category.bars: ('Bars', Icons.web_asset_rounded, Icons.web_asset_rounded),
      Category.controls: (
        'Controls',
        Icons.toggle_on_outlined,
        Icons.toggle_on_rounded,
      ),
      Category.overlays: (
        'Overlays',
        Icons.layers_outlined,
        Icons.layers_rounded,
      ),
      Category.input: ('Input', Icons.edit_outlined, Icons.edit_rounded),
    };

/// The name of the kit, one line and every component, live.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();
  final Map<Category, GlobalKey> _headers = <Category, GlobalKey>{
    for (final Category c in Category.values) c: GlobalKey(),
  };
  Category _at = Category.material;
  bool _minimized = false;
  bool _jumping = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double _offsetOf(Category c) {
    final RenderObject box = _headers[c]!.currentContext!.findRenderObject()!;
    final double top = RenderAbstractViewport.of(
      box,
    ).getOffsetToReveal(box, 0).offset;
    return top - topBarHeight - MediaQuery.paddingOf(context).top;
  }

  Future<void> _jump(Category c) async {
    if (_minimized) {
      setState(() => _minimized = false);
      if (c == _at) return;
    }
    setState(() => _at = c);
    final double to = _offsetOf(c).clamp(0, _scroll.position.maxScrollExtent);
    _jumping = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(to);
    } else {
      await _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    }
    _jumping = false;
  }

  bool _scrolled(ScrollNotification n) {
    // Only the page itself, not the lists inside the tiles.
    if (n.depth != 0 || _jumping) return false;
    if (n is UserScrollNotification && n.direction != ScrollDirection.idle) {
      final bool down = n.direction == ScrollDirection.reverse;
      if (down != _minimized) setState(() => _minimized = down);
    }
    if (n is ScrollUpdateNotification) {
      Category at = Category.material;
      for (final Category c in Category.values) {
        // The category whose heading has passed the upper third.
        if (_offsetOf(c) <=
            n.metrics.pixels + n.metrics.viewportDimension / 3) {
          at = c;
        }
      }
      if (at != _at) setState(() => _at = at);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final double side = width > 1180 + 32 ? (width - 1180) / 2 : 16;
    EdgeInsets inset([double top = 0, double bottom = 0]) =>
        EdgeInsets.fromLTRB(side, top, side, bottom);
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Semantics(
            sortKey: const OrdinalSortKey(1),
            child: edgeFade(
              bottom: 96,
              child: NotificationListener<ScrollNotification>(
                onNotification: _scrolled,
                child: CustomScrollView(
                  controller: _scroll,
                  slivers: <Widget>[
                    SliverPadding(
                      padding: inset(safe.top + topBarHeight + 24, 16),
                      sliver: const SliverToBoxAdapter(
                        child: Center(
                          child: Plate(
                            radius: 30,
                            padding: EdgeInsets.fromLTRB(20, 20, 20, 18),
                            child: _Intro(),
                          ),
                        ),
                      ),
                    ),
                    for (final Category category
                        in Category.values) ...<Widget>[
                      SliverPadding(
                        padding: inset(28, 14),
                        sliver: SliverToBoxAdapter(
                          child: Align(
                            key: _headers[category],
                            alignment: AlignmentDirectional.centerStart,
                            child: Plate(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  category.title,
                                  style: theme.typography.title2.copyWith(
                                    color: theme.colors.label,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: inset(),
                        sliver: _grid(
                          catalog
                              .where((Entry e) => e.category == category)
                              .toList(),
                        ),
                      ),
                    ],
                    SliverPadding(
                      padding: inset(44, safe.bottom + 120),
                      sliver: const SliverToBoxAdapter(child: _Examples()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          // Read first, though it is painted above the content.
          child: Semantics(
            sortKey: const OrdinalSortKey(0),
            child: const TopBar(),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: safe.bottom + 12,
          child: Center(
            heightFactor: 1,
            child: GlassTabBar(
              maxWidth: 460,
              items: <GlassTabItem>[
                for (final (String label, IconData icon, IconData active)
                    in _tabs.values)
                  GlassTabItem(
                    label: label,
                    icon: Icon(icon),
                    activeIcon: Icon(active),
                  ),
              ],
              currentIndex: _at.index,
              minimized: _minimized,
              onTap: (int i) => _jump(Category.values[i]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _grid(List<Entry> entries) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 400,
      mainAxisExtent: 300,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
    ),
    itemCount: entries.length,
    itemBuilder: (BuildContext context, int i) => _Tile(entries[i]),
  );
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool narrow = MediaQuery.sizeOf(context).width < 600;
    return Column(
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Liquid Glass Design',
            textAlign: TextAlign.center,
            style: theme.typography.largeTitle.copyWith(
              color: theme.colors.label,
              fontSize: narrow ? 34 : 56,
              fontWeight: FontWeight.w700,
              letterSpacing: narrow ? -0.6 : -1.4,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'A complete Liquid Glass kit for Flutter. Every piece below is live.',
          textAlign: TextAlign.center,
          style: theme.typography.body.copyWith(
            color: theme.colors.label.withValues(alpha: 0.8),
            fontSize: narrow ? 16 : 19,
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.entry);

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    // A focused tile goes to the middle, or the tab bar could cover what has the focus.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (bool focused) {
        // Only when it was reached with the keyboard.
        if (focused &&
            HardwareKeyboard.instance.isLogicalKeyPressed(
              LogicalKeyboardKey.tab,
            )) {
          Scrollable.ensureVisible(context, alignment: 0.5);
        }
      },
      child: _frame(context, theme),
    );
  }

  Widget _frame(BuildContext context, AppleThemeData theme) {
    return Container(
      decoration: frame(context),
      child: Column(
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              child: Center(child: Stage.of(entry)),
            ),
          ),
          Semantics(
            link: true,
            label: 'Open ${entry.name}',
            excludeSemantics: true,
            onTap: () => Navigator.of(context).pushNamed('/${entry.slug}'),
            child: InkWell(
              focusColor: theme.colors.sky.line.withValues(alpha: 0.35),
              onTap: () => Navigator.of(context).pushNamed('/${entry.slug}'),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
              // A solid foot: the name must be readable over any background.
              child: Ink(
                decoration: BoxDecoration(
                  color: theme.colors.systemBackground.withValues(alpha: 0.84),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(27),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.subheadline.copyWith(
                          color: theme.colors.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: theme.colors.label.withValues(alpha: 0.7),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples();

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Plate(
          child: Semantics(
            header: true,
            child: Text(
              'Live examples',
              style: theme.typography.title2.copyWith(
                color: theme.colors.label,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const GlassCard(
            onPressed: openPortfolio,
            semanticsLabel: 'Open the portfolio example',
            child: _ExampleText(
              title: 'Portfolio',
              text:
                  'A whole site built with the kit: glass panes and a dock over moving words.',
            ),
          ),
        ),
      ],
    );
  }
}

class _ExampleText extends StatelessWidget {
  const _ExampleText({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: theme.typography.footnote.copyWith(
                  color: theme.colors.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(Icons.arrow_outward_rounded, color: theme.colors.label),
      ],
    );
  }
}
