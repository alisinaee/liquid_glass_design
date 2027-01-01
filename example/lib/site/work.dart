// Work: jobs and open-source projects in one list, with filters.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'about.dart';
import 'content.dart';
import 'icons.dart';
import 'list.dart';
import 'look.dart';
import 'parts.dart';
import 'section.dart';
import 'skills.dart';
import 'widgets.dart';

class WorkSection extends StatelessWidget {
  const WorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final c = scope.content;
    final controller = scope.controller;
    final title = c.menu['experience'] ?? 'Work';
    if (c.work.isEmpty) return const SizedBox();

    final filter = controller.filter;
    final asked = filter.contains('=') ? c.links.only(filter) : null;
    bool shows(int i) {
      if (asked != null) return asked.entries.contains(c.workKeys[i]);
      return switch (filter) {
        'project' => c.work[i].isProject,
        'experience' => !c.work[i].isProject,
        _ => true,
      };
    }

    final wanted = c.workKeys.indexOf(controller.item ?? '');
    // A link to an entry that is filtered out shows all of them again.
    final hidden = wanted >= 0 && !shows(wanted);
    final visible = [
      for (var i = 0; i < c.work.length; i++)
        if (hidden || shows(i)) i,
    ];
    final at = wanted >= 0 ? wanted : (visible.isEmpty ? 0 : visible.first);
    final key = c.workKeys[at];
    final on = hidden ? 'all' : (asked != null ? 'only' : filter);

    void choose(String next) {
      final keep = visible.isEmpty ? null : key;
      bool stays(String k) {
        final i = c.workKeys.indexOf(k);
        return next == 'all' || (next == 'project') == c.work[i].isProject;
      }

      final first = c.workKeys.where(stays).firstOrNull;
      controller.setFilter(
        next,
        keep: controller.item == null
            ? null
            : (keep != null && stays(keep) ? keep : first),
      );
    }

    final products = c.experience.where((x) => x.summary.isNotEmpty).length;
    final installs = c.experience.fold(0, (sum, x) => sum + itemDownloads(x));
    final note = [
      if (products > 0) '$products ${products == 1 ? 'product' : 'products'}',
      if (c.projects.isNotEmpty) '${c.projects.length} open source',
      if (installs > 0) '${formatDownloads(installs)} installs',
    ].map((s) => s.replaceAll(' ', '\u00a0')).join('\u00a0· ');

    return Section(
      list: true,
      showDetail: wanted >= 0,
      mainKey: filter,
      detailKey: key,
      back: BackButtonPill(nameOf(scope, title)),
      main: (context, box) {
        final line = Liner();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            line(
              PaneHead(
                box,
                icon: 'experience',
                tone: Tone.amber,
                title: title,
                note: note,
              ),
            ),
            if (c.experience.isNotEmpty && c.projects.isNotEmpty)
              line(
                Semantics(
                  label: 'Filter work',
                  explicitChildNodes: true,
                  child: Filters(box, [
                    FilterPill(
                      box,
                      icon: 'grid',
                      tone: Tone.sky,
                      label: 'All',
                      pressed: on == 'all',
                      onTap: () => choose('all'),
                    ),
                    FilterPill(
                      box,
                      icon: 'experience',
                      tone: Tone.amber,
                      label: 'Experience',
                      pressed: on == 'experience',
                      onTap: () => choose('experience'),
                    ),
                    FilterPill(
                      box,
                      icon: 'code',
                      tone: Tone.green,
                      label: 'Projects',
                      pressed: on == 'project',
                      onTap: () => choose('project'),
                    ),
                    if (on == 'only')
                      FilterPill(
                        box,
                        logo: asked!.kind == 'store'
                            ? (logoOf(asked.name).isEmpty
                                  ? 'store'
                                  : logoOf(asked.name))
                            : null,
                        icon: asked.kind == 'store' ? null : 'code',
                        tone: Tone.green,
                        label: asked.name,
                        semantics: '${asked.name}. Show all work again',
                        close: true,
                        pressed: true,
                        onTap: () => choose('all'),
                      ),
                  ]),
                ),
              ),
            SiteList(
              box,
              line: line,
              current: key,
              onSelect: (k) => controller.select(k, wide: box.look.wide),
              rows: [
                for (final i in visible)
                  RowData(
                    key: c.workKeys[i],
                    title: c.work[i].name,
                    sub: c.work[i].isProject
                        ? c.work[i].stack.take(2).join(', ')
                        : brief(c.work[i].company),
                    url: '/experience/${c.workKeys[i]}',
                    picture: (size) =>
                        Picture(c.work[i].icon, c.work[i].name, size: size),
                    meta: (current) => _meta(
                      c.work[i],
                      box,
                      current,
                      asked?.kind == 'store' && !hidden ? asked!.key : '',
                    ),
                  ),
              ],
            ),
          ],
        );
      },
      detail: (context, box) => Entrance(
        key: ValueKey(key),
        delay: Entrance.of(context)?.controller.isCompleted ?? false ? 0 : 0.54,
        child: c.work[at].isProject
            ? _project(scope, c.work[at], key, box)
            : _job(scope, c.work[at], key, box),
      ),
    );
  }

  /// The years, and below them the installs.
  Widget? _meta(WorkItem x, BoxCtx box, bool current, String there) {
    final f = box.u * .875 * box.look.n('noteSize', 100) / 100;
    Widget row(List<Widget> children, [String? label]) => Semantics(
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, w) in children.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            w,
          ],
        ],
      ),
    );
    Widget text(String s) =>
        Flexible(child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis));
    Color tone(Tone t) => current ? t.dark : t.line;
    if (x.isProject) {
      return row([
        if (x.stars > 0) ...[
          SiteIcon(
            'star',
            size: f * 1.08,
            color: current ? const Color(0xFF9C5505) : kStar,
          ),
          text('${x.stars}'),
        ] else ...[
          SiteIcon('code', size: f * 1.08, color: tone(Tone.green)),
          text('OSS'),
        ],
      ], x.stars > 0 ? 'Stars' : null);
    }
    final total = itemDownloads(x);
    final m = x.markets
        .where((m) => there.isEmpty || slug(m.store) == there)
        .firstOrNull;
    final years0 = years(x);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (years0.isNotEmpty)
          Text(years0, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (m != null)
          there.isEmpty && total > 0
              ? row([
                  SiteIcon('download', size: f * 1.08, color: tone(Tone.green)),
                  text(formatDownloads(total)),
                ], 'Installs')
              : row([
                  SiteLogo(
                    logoOf(m.store, m.url).isEmpty
                        ? 'store'
                        : logoOf(m.store, m.url),
                    size: f * 1.08,
                  ),
                  text(
                    there.isNotEmpty && m.downloads.isNotEmpty
                        ? m.downloads
                        : m.store,
                  ),
                ], there.isEmpty ? null : 'On ${m.store}'),
      ],
    );
  }

  Widget _head(BoxCtx box, WorkItem x, Widget? note) => DetailHead(
    box,
    picture: (s) =>
        Picture(x.icon, x.name, size: s, radius: .24, letter: box.u * 1.6),
    title: x.name,
    note: note,
  );

  Widget _prose(BoxCtx box, WorkItem x, LinkedText links) {
    final look = box.look;
    final wide = box.width >= 660;
    final style = look.body(
      box.u * (wide ? 1.25 : 1.0625),
      weight: look.wMid,
      height: wide ? look.leading - .06 : look.leading,
      spacing: wide ? -.008 : 0,
    );
    return Ruled(
      box,
      padding: 1.45,
      child: Measure(
        ch(style, wide ? 80 : 66),
        child: Paragraphs(x.summary, style: style, links: links),
      ),
    );
  }

  Widget _job(SiteScope scope, WorkItem x, String key, BoxCtx box) {
    final c = scope.content;
    final look = box.look;
    final links = LinkedText(c.links.names, '/experience/$key');
    final facts = [
      Fact('Company', x.company),
      Fact('Dates', span(x)),
      Fact('Location', x.place, mapLink('Location', x.place)),
      Fact('Platforms', x.platforms.join(', ')),
    ].where((f) => f.value.isNotEmpty).toList();
    final columns = facts.length >= 4
        ? (box.width >= 540 ? 4 : 2)
        : math.min(
            facts.length,
            Columns.fit(box.inner, box.u * 8.5, box.u * 1.5),
          );
    final used = <String>{
      for (final m in x.markets)
        if (m.url.isNotEmpty) _norm(m.url),
    };
    final notes = x.details;
    return DetailColumn(box, [
      _head(
        box,
        x,
        Text(
          [x.role, x.type].where((s) => s.isNotEmpty).map(whole).join(' · '),
        ),
      ),
      if (facts.isNotEmpty)
        Ruled(box, child: Facts(box, facts, columns: math.max(1, columns))),
      if (x.markets.isNotEmpty)
        Ruled(
          box,
          child: Stores(box, [
            for (final m in x.markets)
              Market(m.store, c.links.market(m), m.downloads),
          ], itemDownloads(x)),
        ),
      if (x.summary.isNotEmpty) _prose(box, x, links),
      if (x.points.isNotEmpty) Points(box, x.points, links: links),
      if (notes.isNotEmpty)
        Ruled(
          box,
          padding: 1.375,
          child: Columns(
            count: box.width >= 660
                ? 2
                : Columns.fit(box.inner, box.u * 17, box.u * 2),
            gapX: box.u * 2,
            gapY: box.u,
            children: [
              for (final d in notes)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (d.title.isNotEmpty)
                      Heading(
                        4,
                        child: Text(
                          d.title,
                          style: look.body(
                            box.u,
                            weight: look.wBold,
                            height: 1.35,
                            spacing: -.01,
                          ),
                        ),
                      ),
                    const SizedBox(height: 2),
                    Builder(
                      builder: (context) {
                        final note = look.body(
                          box.u * .9375 * look.n('noteSize', 100) / 100,
                          color: kInk2,
                        );
                        return Pretty(
                          links.split(d.text),
                          style: note,
                          builder: (line) => LinkText(line, style: note),
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),
        ),
      if (x.stack.isNotEmpty || x.links.isNotEmpty)
        DetailFoot(
          box,
          stack: x.stack,
          ways: [
            for (final l in x.links)
              if (l.url.isNotEmpty && !used.contains(_norm(l.url))) l,
          ],
          group: c.links.group,
        ),
    ]);
  }

  static String _norm(String url) =>
      url.trim().replaceAll(RegExp(r'/+$'), '').toLowerCase();

  Widget _project(SiteScope scope, WorkItem x, String key, BoxCtx box) {
    final c = scope.content;
    final links = LinkedText(c.links.names, '/experience/$key');
    final stargazers =
        RegExp(
          r'^https://github\.com/[^/]+/[^/]+/?$',
          caseSensitive: false,
        ).hasMatch(x.url)
        ? '${x.url.replaceAll(RegExp(r'/$'), '')}/stargazers'
        : '';
    final label = x.url.contains('github.com')
        ? 'View on GitHub'
        : x.url.contains('pub.dev')
        ? 'View on pub.dev'
        : 'Open project';
    return DetailColumn(box, [
      _head(
        box,
        x,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Open source${x.start.isEmpty ? '' : ' since ${month(x.start)}'}',
            ),
            if (x.stars > 0) ...[
              SizedBox(width: box.u * .5),
              Tap(
                url: stargazers,
                radius: 6,
                label: '${x.stars} stars on GitHub',
                builder: (context, s) => ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SiteIcon(
                        'star',
                        size: box.u * .95,
                        color: kStar,
                        stroke: 2,
                      ),
                      const SizedBox(width: 3),
                      Text('${x.stars}'),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      if (x.summary.isNotEmpty) _prose(box, x, links),
      if (x.points.isNotEmpty) Points(box, x.points, links: links),
      DetailFoot(
        box,
        stack: x.stack,
        ways: [if (x.url.isNotEmpty) Link(label, x.url), ...x.links],
        group: c.links.group,
      ),
    ]);
  }
}
