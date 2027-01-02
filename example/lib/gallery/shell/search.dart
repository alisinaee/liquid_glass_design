import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../catalog/sections.dart';
import '../design/tokens.dart';
import 'nav.dart';

const List<(String, String, String)> _places = <(String, String, String)>[
  ('/', 'Home', 'Start page'),
  ('/components', 'Components', 'Every piece'),
  ('/examples', 'Examples', 'Small apps'),
  ('/playground', 'Playground', 'Make your own glass'),
];

bool _open = false;

/// The search over the whole site, in a sheet of glass.
Future<void> showSiteSearch(BuildContext context, SiteRouting routing) async {
  if (_open) return;
  _open = true;
  final String? to = await showGlassSheet<String>(
    context: context,
    builder: (BuildContext context) => const _Search(),
  );
  _open = false;
  if (to != null) routing.go(to);
}

class _Search extends StatefulWidget {
  const _Search();

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  static const double _row = 62;
  final ScrollController _list = ScrollController();
  String _query = '';
  int _at = 0;

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  List<(String, String, String)> get _found {
    final String q = _query.trim().toLowerCase();
    // Before anything is typed: the pages, and what people look for first.
    if (q.isEmpty) {
      return <(String, String, String)>[
        ..._places,
        for (final String slug in const <String>[
          'button',
          'slider',
          'tab-bar',
          'merge',
        ])
          (
            '/$slug',
            componentOf(slug)!.info.name,
            sectionOf(componentOf(slug)!).title,
          ),
      ];
    }
    return <(String, String, String)>[
      ..._places,
      for (final Component c in components)
        ('/${c.slug}', c.info.name, sectionOf(c).title),
    ].where(((String, String, String) p) {
      return '${p.$2} ${p.$3} ${p.$1}'.toLowerCase().contains(q);
    }).toList();
  }

  void _move(int by) {
    final int count = _found.length;
    if (count == 0) return;
    setState(() => _at = (_at + by) % count);
    if (_list.hasClients) {
      final double top = _at * _row;
      final double view = _list.position.viewportDimension;
      if (top < _list.offset) _list.jumpTo(top);
      if (top + _row > _list.offset + view) _list.jumpTo(top + _row - view);
    }
  }

  void _pick() {
    final List<(String, String, String)> found = _found;
    if (found.isNotEmpty) Navigator.of(context).pop(found[_at].$1);
  }

  @override
  Widget build(BuildContext context) {
    final List<(String, String, String)> found = _found;
    final Color ink = AppleTheme.of(context).colors.label;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GlassSearchBar(
            placeholder: 'Search components and pages',
            autofocus: true,
            onChanged: (String q) => setState(() {
              _query = q;
              _at = 0;
            }),
            onSubmitted: (_) => _pick(),
          ),
          const SizedBox(height: Gap.s),
          SizedBox(
            height: math.min(
              math.max(1, found.length) * _row,
              (MediaQuery.sizeOf(context).height * 0.6).clamp(160.0, 496.0),
            ),
            child: found.isEmpty
                ? Center(
                    child: Text(
                      'Nothing is called “$_query”.',
                      style: Type.body(ink),
                    ),
                  )
                : ListView.builder(
                    controller: _list,
                    itemExtent: _row,
                    itemCount: found.length,
                    itemBuilder: (BuildContext context, int i) => GlassListTile(
                      title: found[i].$2,
                      subtitle: found[i].$3,
                      selected: i == _at,
                      onTap: () => Navigator.of(context).pop(found[i].$1),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
