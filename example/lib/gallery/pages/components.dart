import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../catalog/sections.dart';
import '../catalog/specimen.dart';
import '../controls/controls.dart';
import '../design/later.dart';
import '../design/reveal.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../shell/shell_state.dart';
import 'page.dart';

/// Every component, in the parts that Apple's guidelines have: a calm heading, one line
/// about it, and each component large on a quiet ground.
class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  CatalogSection? _only;
  final Map<CatalogSection, GlobalKey> _headings = <CatalogSection, GlobalKey>{
    for (final CatalogSection s in CatalogSection.values) s: GlobalKey(),
  };

  // The part whose heading has passed the upper third.
  void _scrolled(ScrollController scroll) {
    String? at;
    final double line = MediaQuery.sizeOf(context).height / 3;
    for (final MapEntry<CatalogSection, GlobalKey> e in _headings.entries) {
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
                  '${components.length} pieces of Liquid Glass, every one live.',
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
                    for (final CatalogSection s in CatalogSection.values)
                      GlassChip(
                        label: s.title,
                        selected: _only == s,
                        onPressed: () => setState(() => _only = s),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        for (final CatalogSection section in CatalogSection.values)
          if (_only == null || _only == section) ...<Widget>[
            pageBox(
              context,
              Column(
                key: _headings[section],
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(height: 1, color: shade.line),
                  const SizedBox(height: Gap.xl),
                  SectionHeading(section.title, note: section.note),
                ],
              ),
              top: Gap.xxl,
              bottom: Gap.xs,
            ),
            SliverList.builder(
              itemCount: section.components.length,
              itemBuilder: (BuildContext context, int i) =>
                  _entry(context, section.components[i]),
            ),
          ],
      ],
    );
  }

  Widget _entry(BuildContext context, Component c) {
    final double edge = Screen.of(context).edge;
    final Shade shade = Shade.of(context);
    final ComponentSpec? spec = c.spec;
    final List<Variant> variants = spec == null
        ? const <Variant>[]
        : spec.variants.take(spec.size.width > 380 ? 2 : 3).toList();
    return Padding(
      key: ValueKey<String>(c.slug),
      padding: EdgeInsets.fromLTRB(edge, Gap.xl, edge, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Measure.content),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GlassPressable(
                onPressed: () => SiteNav.of(context).go('/${c.slug}'),
                semanticsLabel: 'Open ${c.info.name}',
                radius: Round.control,
                padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(c.info.name, style: Type.h3(shade.ink)),
                          Text(c.info.summary, style: Type.body(shade.dim)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Gap.xs),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: shade.dim,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.xs),
              if (spec != null)
                Later(
                  placeholder: Container(
                    height: 240,
                    decoration: BoxDecoration(
                      color: shade.surface,
                      borderRadius: BorderRadius.circular(Round.stage),
                    ),
                  ),
                  builder: (BuildContext context) =>
                      Specimens(spec: spec, variants: variants),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
