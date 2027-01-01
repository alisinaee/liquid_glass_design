import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../design/reveal.dart';
import '../design/tokens.dart';
import '../shell/shell_state.dart';
import 'page.dart';
import 'tile.dart';

/// Every component, by category.
class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  ComponentCategory? _only;
  final Map<ComponentCategory, GlobalKey> _headings =
      <ComponentCategory, GlobalKey>{
        for (final ComponentCategory c in ComponentCategory.values)
          c: GlobalKey(),
      };

  // The category whose heading has passed the upper third.
  void _scrolled(ScrollController scroll) {
    String? at;
    final double line = MediaQuery.sizeOf(context).height / 3;
    for (final MapEntry<ComponentCategory, GlobalKey> e in _headings.entries) {
      final RenderObject? box = e.value.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached) {
        if (box.localToGlobal(Offset.zero).dy < line) at = e.key.name;
      }
    }
    if (at != null) ShellScope.maybeOf(context)?.section.value = at;
  }

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    return SitePage(
      title: 'Components',
      onScroll: _scrolled,
      slivers: <Widget>[
        pageBox(
          context,
          Reveal(
            page: 'components',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text('Components', style: Type.h1(screen, shade.ink)),
                ),
                const SizedBox(height: Gap.s),
                Text(
                  '${components.length} pieces of Liquid Glass, every one live. '
                  'Point at a stage and its background moves.',
                  style: Type.body(shade.dim),
                ),
                const SizedBox(height: Gap.l),
                Wrap(
                  spacing: Gap.xs,
                  runSpacing: Gap.xs,
                  children: <Widget>[
                    GlassChip(
                      label: 'All',
                      selected: _only == null,
                      onPressed: () => setState(() => _only = null),
                    ),
                    for (final ComponentCategory c in ComponentCategory.values)
                      GlassChip(
                        label: c.title,
                        selected: _only == c,
                        onPressed: () => setState(() => _only = c),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        for (final ComponentCategory category in ComponentCategory.values)
          if (_only == null || _only == category) ...<Widget>[
            pageBox(
              context,
              Semantics(
                key: _headings[category],
                header: true,
                child: Text(category.title, style: Type.h2(shade.ink)),
              ),
              top: Gap.xxl,
              bottom: Gap.m,
            ),
            _grid(
              context,
              components
                  .where((Component c) => c.info.category == category)
                  .toList(),
            ),
          ],
      ],
    );
  }

  Widget _grid(BuildContext context, List<Component> list) {
    final double edge = Screen.of(context).edge;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: edge),
      sliver: SliverLayoutBuilder(
        builder: (BuildContext context, constraints) {
          final double room = constraints.crossAxisExtent;
          final double width = room.clamp(0, Measure.content);
          final int columns = width >= 900 ? 3 : (width >= 560 ? 2 : 1);
          return SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: (room - width) / 2),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: 306,
                mainAxisSpacing: Gap.l,
                crossAxisSpacing: Gap.m,
              ),
              itemCount: list.length,
              itemBuilder: (BuildContext context, int i) =>
                  ComponentTile(list[i], key: ValueKey<String>(list[i].slug)),
            ),
          );
        },
      ),
    );
  }
}
