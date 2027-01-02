import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../catalog/sections.dart';
import '../design/scroll.dart';
import '../design/tokens.dart';
import 'nav.dart';

class _Row {
  const _Row(this.label, {this.path, this.icon, this.section});

  final String label;

  /// `null` for a heading.
  final String? path;
  final IconData? icon;
  final String? section;
}

final List<_Row> _rows = <_Row>[
  const _Row('Home', path: '/', icon: Icons.home_outlined),
  const _Row('Components', path: '/components', icon: Icons.widgets_outlined),
  const _Row('Examples', path: '/examples', icon: Icons.phone_iphone_rounded),
  const _Row('Playground', path: '/playground', icon: Icons.tune_rounded),
  for (final CatalogSection s in CatalogSection.values) ...<_Row>[
    _Row(s.title, section: s.name),
    for (final Component one in s.components)
      _Row(one.info.name, path: '/${one.slug}'),
  ],
];

const double _height = 34;

/// The sidebar of wide screens: a pane of glass with the search and every page. A pill
/// glides to the one in front.
class SiteSidebar extends StatefulWidget {
  const SiteSidebar({
    super.key,
    required this.path,
    required this.section,
    required this.onSearch,
  });

  final String path;
  final String? section;
  final VoidCallback onSearch;

  @override
  State<SiteSidebar> createState() => _SiteSidebarState();
}

class _SiteSidebarState extends State<SiteSidebar> {
  final SmoothScrollController _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int get _at {
    if (widget.path == '/components' && widget.section != null) {
      return _rows.indexWhere((_Row r) => r.section == widget.section);
    }
    final String path = widget.path.startsWith('/examples')
        ? '/examples'
        : widget.path;
    return _rows.indexWhere((_Row r) => r.path == path);
  }

  // Brings the row in front into view.
  @override
  void didUpdateWidget(SiteSidebar old) {
    super.didUpdateWidget(old);
    if (old.path == widget.path && old.section == widget.section) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final int at = _at;
      if (!mounted || at < 0 || !_scroll.hasClients) return;
      final ScrollPosition p = _scroll.position;
      final double top = at * _height;
      if (top < p.pixels || top + _height > p.pixels + p.viewportDimension) {
        (p as SmoothScrollPosition).glideTo(top - p.viewportDimension / 2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink = theme.colors.label;
    final Color dim = theme.colors.secondaryLabel;
    final SiteRouting routing = SiteNav.of(context);
    final int at = _at;
    return GlassSidebar(
      width: Measure.sidebar,
      padding: const EdgeInsets.fromLTRB(Gap.xs, Gap.m, Gap.xs, Gap.xs),
      borderRadius: Round.stage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
            child: Text(
              'Liquid Glass Design',
              style: type(15, weight: 700, color: ink),
            ),
          ),
          const SizedBox(height: Gap.s),
          GlassPressable(
            onPressed: widget.onSearch,
            semanticsLabel: 'Search',
            radius: Round.control,
            minSize: 36,
            fill: ink.withValues(alpha: 0.07),
            padding: const EdgeInsets.symmetric(horizontal: Gap.s),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: 18, color: dim),
                const SizedBox(width: Gap.xs),
                Expanded(child: Text('Search', style: Type.ui(dim))),
                // The command sign is an icon: no font here has it.
                if (defaultTargetPlatform == TargetPlatform.macOS ||
                    defaultTargetPlatform == TargetPlatform.iOS) ...<Widget>[
                  Icon(Icons.keyboard_command_key, size: 13, color: dim),
                  Text('K', style: Type.ui(dim)),
                ] else
                  Text('Ctrl K', style: Type.ui(dim)),
              ],
            ),
          ),
          const SizedBox(height: Gap.s),
          Expanded(
            child: ListenableBuilder(
              listenable: _scroll,
              // No fade at the top before anything is under it.
              builder: (BuildContext context, Widget? list) => GlassScrollEdge(
                top: _scroll.hasClients
                    ? _scroll.position.pixels.clamp(0.0, 28.0)
                    : 0,
                bottom: 28,
                child: list!,
              ),
              child: SingleChildScrollView(
                controller: _scroll,
                child: Stack(
                  children: <Widget>[
                    if (at >= 0)
                      AnimatedPositioned(
                        duration: Motion.of(context, Motion.base),
                        curve: Motion.move,
                        left: 0,
                        right: 0,
                        top: at * _height,
                        height: _height,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: ink.withValues(alpha: 0.12),
                            shape: const SuperellipseBorder(
                              radius: Round.control,
                            ),
                          ),
                        ),
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final _Row r in _rows)
                          SizedBox(
                            height: _height,
                            child: r.path == null
                                ? Align(
                                    alignment: Alignment.bottomLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        left: Gap.s,
                                        bottom: 6,
                                      ),
                                      child: Text(
                                        r.label.toUpperCase(),
                                        style: Type.over(dim),
                                      ),
                                    ),
                                  )
                                : GlassPressable(
                                    onPressed: () => routing.go(r.path!),
                                    selected: _rows.indexOf(r) == at,
                                    radius: Round.control,
                                    minSize: _height,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Gap.s,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        children: <Widget>[
                                          if (r.icon != null) ...<Widget>[
                                            Icon(r.icon, size: 18, color: ink),
                                            const SizedBox(width: Gap.xs),
                                          ],
                                          Expanded(
                                            child: Text(
                                              r.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Type.ui(ink),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                      ],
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
