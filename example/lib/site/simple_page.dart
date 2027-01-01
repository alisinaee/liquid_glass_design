// The simple mode: one page to read, with nothing that moves.
import 'dart:async';

import 'package:flutter/widgets.dart';

import 'contact.dart';
import 'content.dart';
import 'dock.dart';
import 'icons.dart';
import 'look.dart';
import 'packages.dart';
import 'paper_parts.dart';
import 'parts.dart';
import 'pub.dart';
import 'widgets.dart';

class SimplePage extends StatefulWidget {
  const SimplePage({super.key});
  @override
  State<SimplePage> createState() => _SimplePageState();
}

class _SimplePageState extends State<SimplePage> {
  bool? _dark;
  final _parts = <String, GlobalKey>{};
  String? _shown;
  final _scroll = ScrollController();

  bool _asked = false;

  /// 360 ms when the page comes over another one, none when it opens first.
  late final int _wait;

  @override
  void initState() {
    super.initState();
    pubNumbers.addListener(_numbers);
  }

  void _numbers() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _wait = SiteScope.of(context).controller.previous == null ? 0 : 360;
    final c = SiteScope.of(context).content;
    for (final p in c.packages) {
      if (p.downloads > 0) unawaited(pubNumbers.ask(p.pubName));
    }
  }

  @override
  void dispose() {
    pubNumbers.removeListener(_numbers);
    _scroll.dispose();
    super.dispose();
  }

  late Color _full, _line, _fill, _ink, _ink2, _back;
  late double _f;
  late SiteScope _scope;

  TextStyle _text(
    double size, {
    double weight = 420,
    Color? color,
    double height = 1.62,
  }) {
    final ink = color ?? _ink;
    return SiteLook.font(
      Face.of(_scope.look.raw['simpleFont'], Face.mona),
      size,
      weight,
      height: height,
      color: ink,
      // See [kDarkInk].
    ).copyWith(
      shadows: ink.computeLuminance() < .5
          ? [Shadow(color: ink, offset: kTwice)]
          : null,
    );
  }

  TextStyle _head(double size, {double height = 1.25, double spacing = -.02}) {
    final face = Face.of(_scope.look.raw['simpleHead'], Face.geist);
    return SiteLook.font(
      face,
      size * face.k,
      760,
      height: height,
      spacing: spacing,
      color: _full,
    );
  }

  Widget _linked(List<(String, String)> parts) {
    final style = _text(_f);
    return LinkText(
      parts,
      style: style,
      line: style.color!.withValues(alpha: .35),
      thickness: kPaperLine,
    );
  }

  Widget _link(String url, Widget child, {bool faint = false}) =>
      PaperLink(url, ink: _ink, faint: faint, child: child);

  @override
  Widget build(BuildContext context) {
    final scope = _scope = SiteScope.of(context);
    final look = scope.look;
    final c = scope.content;
    final setting = look.s('simplePaper', 'auto');
    final dark =
        _dark ??
        (setting == 'dark' ||
            (setting == 'auto' &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark));
    _back = dark ? const Color(0xFF0B0B0C) : const Color(0xFFFFFFFF);
    _full = dark ? const Color(0xFFFFFFFF) : const Color(0xFF0A0A0B);
    _fill = dark ? const Color(0xFF1B1B1E) : const Color(0xFFF1F1F3);
    _line = dark ? const Color(0xFF2B2B30) : const Color(0xFFE2E2E6);
    final strength = look.n('simpleInk', 92) / 100;
    _ink = Color.lerp(_back, _full, strength)!;
    _ink2 = Color.lerp(_back, _full, strength * .7)!;
    _f =
        clampD(15.04 + .002 * look.vw, 16, 19) *
        look.n('simpleSize', 100) /
        100;

    final part = scope.controller.item;
    if (part != _shown) {
      _shown = part;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final at = _parts[part]?.currentContext;
        if (at == null || !at.mounted) return;
        Scrollable.ensureVisible(
          at,
          duration: Duration(milliseconds: calmOf(at) ? 0 : 400),
          curve: Curves.easeInOutCubic,
        );
      });
    }

    final width = look.vw <= 560
        ? look.vw - 40
        : (look.vw - 48)
              .clamp(
                0,
                [
                  look.vw * look.n('simpleWidth', 64) / 100,
                  720.0,
                ].reduce((a, b) => a > b ? a : b),
              )
              .toDouble();
    final small = look.vw <= 560;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: _back,
          child: DefaultTextStyle(
            style: _text(_f),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                controller: _scroll,
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: small ? 104 : 128,
                        bottom: 96,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, x) in [
                            _top(c, width),
                            ..._body(c, width),
                          ].indexed)
                            // Only what can be seen at once is worth it.
                            i < 3 ? Rise(i, wait: _wait, child: x) : x,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Dock(
          paper: (back: _back, full: _full, line: _line),
          onPaper: () => setState(() => _dark = !dark),
        ),
      ],
    );
  }

  Widget _top(SiteContent c, double width) {
    final p = c.profile;
    final look = _scope.look;
    final small = look.vw <= 560;
    final beside = look.vw > 1100;
    final photo = p.photo.isEmpty
        ? const SizedBox()
        : Picture(
            p.photo,
            p.name,
            size: small ? 92 : 136,
            radius: small ? 24 / 92 : 32 / 136,
          );
    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(
          1,
          child: Text(
            p.name,
            style: _head(
              clampD(24 + .024 * look.vw, 36, 60) * 1.052,
              height: 1.05,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${whole(p.role)}\n${whole(p.role2)}',
          style: _text(_f * 1.125, weight: 610, color: _full, height: 1.35),
        ),
        if (p.status.isNotEmpty) ...[
          const SizedBox(height: 6),
          _link('/contact', Text(p.status, style: _text(_f, color: _ink2))),
        ],
      ],
    );
    String plain(String url) => url
        .replaceAll(
          RegExp(r'^(https?://(www\.)?|mailto:|tel:)', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'/$'), '');
    final reach = [
      for (final w in waysOf(c))
        _link(
          w.url,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SiteLogo(
                  logoOf(w.label, w.url).isEmpty
                      ? 'store'
                      : logoOf(w.label, w.url),
                  size: _f * .9375 * 1.2,
                ),
                SizedBox(width: _f * .61),
                Flexible(
                  child: Text(
                    w.url.startsWith('tel:') ? p.phone : plain(w.url),
                    style: _text(_f * .9375),
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
    final reachColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, r) in reach.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 2),
            child: r,
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: small ? 36 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: small
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              photo,
              SizedBox(width: small ? 18 : 32),
              Expanded(child: who),
              if (beside) ...[
                const SizedBox(width: 32),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width * .4),
                  child: IntrinsicWidth(child: reachColumn),
                ),
              ],
            ],
          ),
          if (!beside) ...[
            const SizedBox(height: 24),
            Wrap(spacing: 28, runSpacing: 2, children: reach),
          ],
        ],
      ),
    );
  }

  List<Widget> _body(SiteContent c, double width) {
    final look = _scope.look;
    final links = c.links;
    final columns = look.vw > 860;
    final headW = columns
        ? ((width - 40) / 4.7).clamp(9.5 * 16, width).toDouble()
        : 0.0;
    final body = columns ? width - headW - 40 : width;

    Widget part(String id, String title, Widget child, [String note = '']) {
      final head = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(2, child: Text(title, style: _head(_f * 1.375))),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(note, style: _text(_f * .9375, color: _ink2)),
          ],
        ],
      );
      final key = _parts.putIfAbsent(id, GlobalKey.new);
      return Container(
        key: key,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: _line)),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          columns ? 44 : 36,
          0,
          columns ? 52 : 40,
        ),
        child: columns
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: headW,
                    child: Sticky(
                      within: key,
                      top: 104,
                      space: const EdgeInsets.fromLTRB(0, 45, 0, 52),
                      child: head,
                    ),
                  ),
                  const SizedBox(width: 40),
                  Expanded(child: child),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [head, const SizedBox(height: 20), child],
              ),
      );
    }

    Widget prose(String text, LinkedText l) => Measure(
      _f * 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p)
              in text
                  .split(RegExp(r'\n{2,}'))
                  .where((p) => p.trim().isNotEmpty)
                  .indexed) ...[
            if (i > 0) SizedBox(height: _f * .9),
            _linked(l.split(p.trim())),
          ],
        ],
      ),
    );
    Widget lead(String text) => Padding(
      padding: EdgeInsets.only(bottom: _f * 1.2 + 2),
      child: Balanced(
        child: Text(whole(text), style: _head(_f * 1.5, height: 1.3)),
      ),
    );
    Widget grid(double em, double gapY, List<Widget> items) => Columns(
      count: Columns.fit(body, _f * em, 36),
      gapX: 36,
      gapY: gapY,
      children: items,
    );
    Widget h3(String s) =>
        Heading(3, child: Text(s, style: _head(_f * 1.125, height: 1.35)));

    var total = 0;
    final byStore = <String, StoreTotal>{};
    for (final x in c.experience) {
      for (final m in x.markets) {
        final n = parseDownloads(m.downloads);
        total += n;
        byStore.putIfAbsent(m.store.toLowerCase(), () => StoreTotal(m.store))
          ..total += n
          ..apps += 1;
      }
    }
    final stores = byStore.values.where((s) => s.total > 0).toList()
      ..sort((a, b) => b.total - a.total);

    Widget number(int value, String name, Widget pic) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(formatDownloads(value), style: _head(_f * 1.5, height: 1.2)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            pic,
            SizedBox(width: _f * .35),
            Text(name, style: _text(_f * .875, color: _ink2)),
          ],
        ),
      ],
    );

    final p = c.profile;
    final said = p.intro.isNotEmpty && c.about.summary.startsWith(p.intro);
    final summary = said
        ? c.about.summary.substring(p.intro.length).trim()
        : c.about.summary;

    Widget entry(WorkItem? job, Package? pkg, String key) {
      final icon = job?.icon ?? pkg!.icon;
      final name = job?.name ?? pkg!.name;
      final l = LinkedText(
        links.names,
        job != null ? '/experience/$key' : '/packages/$key',
      );
      final when = job == null
          ? [
              if (pkg!.version.isNotEmpty) 'v${pkg.version}',
              if (pkg.start.isNotEmpty) 'Published ${month(pkg.start)}',
            ].join(' · ')
          : job.isProject
          ? (job.stars > 0
                ? '★ ${job.stars} ${job.stars == 1 ? 'star' : 'stars'} on GitHub'
                : job.start.isEmpty
                ? ''
                : 'Since ${month(job.start)}')
          : span(job);
      final role = job?.role ?? '';
      final by = job == null
          ? pkg!.platforms.join(', ')
          : [
              job.company,
              job.type,
              job.place,
              job.platforms.join(', '),
            ].where((s) => s.isNotEmpty).map(whole).join(' · ');
      final finds = <(String, String, String)>[
        if (job != null)
          for (final m in job.markets)
            (
              logoOf(m.store, m.url),
              '${m.downloads.isEmpty ? 'Live' : m.downloads} ${m.store}',
              m.url,
            ),
        if (job != null && job.isProject && job.url.isNotEmpty)
          (logoOf('', job.url), 'View on GitHub', job.url),
        if (job != null)
          for (final x in job.links)
            (
              switch (logoOf(x.label, x.url)) {
                '' => 'globe',
                final mark => mark,
              },
              x.label,
              x.url,
            ),
        if (job != null &&
            job.isProject &&
            job.pub.isNotEmpty &&
            job.downloads > 0)
          (
            'pub',
            '${exact(pubNumbers.of(job.pub) ?? job.downloads)} '
                'downloads in the last 30 days',
            'https://pub.dev/packages/${job.pub}/score',
          ),
        if (pkg != null && pkg.pubName.isNotEmpty) ...[
          if (pkg.downloads > 0)
            (
              'pub',
              '${exact(pubNumbers.of(pkg.pubName) ?? pkg.downloads)} '
                  'downloads in the last 30 days',
              'https://pub.dev/packages/${pkg.pubName}/score',
            ),
          if (pkg.score.isNotEmpty)
            (
              'pub',
              '${pkg.score} pub points',
              'https://pub.dev/packages/${pkg.pubName}/score',
            ),
        ],
        if (pkg != null)
          for (final x in packageLinks(pkg))
            (logoOf(x.label, x.url), x.label, x.url),
      ];
      final points = job?.points ?? pkg!.points;
      final stack = job?.stack ?? pkg!.stack;
      final summary = job?.summary ?? pkg!.summary;
      final narrow = look.vw <= 560;
      final head = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            children: [
              h3(name),
              if (when.isNotEmpty) Text(when, style: _text(_f, color: _ink2)),
            ],
          ),
          if (role.isNotEmpty)
            Text(role, style: _text(_f, weight: 610, color: _full)),
          if (by.isNotEmpty) Text(by, style: _text(_f, color: _ink2)),
        ],
      );
      return Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Picture(icon, name, size: 48, radius: .25),
          ),
          Padding(
            padding: EdgeInsets.only(left: narrow ? 0 : 72),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: EdgeInsets.only(left: narrow ? 62 : 0),
                    child: head,
                  ),
                ),
                if (finds.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 22,
                    runSpacing: 2,
                    children: [
                      for (final f in finds)
                        _link(
                          f.$3,
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (f.$1 == 'globe')
                                  SiteIcon(
                                    'globe',
                                    size: _f * 1.2,
                                    shadow: false,
                                  )
                                else
                                  SiteLogo(
                                    f.$1.isEmpty ? 'store' : f.$1,
                                    size: _f * 1.2,
                                  ),
                                SizedBox(width: _f * .4),
                                Flexible(child: Text(f.$2)),
                                if (f.$3.startsWith('http') &&
                                    !f.$3.endsWith('/score') &&
                                    !(job?.markets.any((m) => m.url == f.$3) ??
                                        false)) ...[
                                  SizedBox(width: _f * .3),
                                  SiteIcon(
                                    'out',
                                    size: _f * .95,
                                    shadow: false,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          faint: true,
                        ),
                    ],
                  ),
                ],
                if (pkg != null && pkg.install.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _fill,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          pkg.install,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontFamilyFallback: kMono,
                            fontSize: _f * .9,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  prose(summary, l),
                ],
                for (final (i, t) in points.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 12 : 6),
                    child: Measure(
                      _f * 44,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              left: _f * .2,
                              top: _f * .68,
                              right: _f * .71,
                            ),
                            child: Container(
                              width: _f * .34,
                              height: _f * .34,
                              decoration: BoxDecoration(
                                color: _full,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Expanded(child: _linked(l.split(t))),
                        ],
                      ),
                    ),
                  ),
                if (job != null && job.details.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  More(
                    'More about $name',
                    style: _text(_f, weight: 610, color: _full),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final d in job.details) ...[
                          if (d.title.isNotEmpty)
                            Text(
                              d.title,
                              style: _text(_f, weight: 610, color: _full),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Measure(
                              _f * 44,
                              child: _linked(l.split(d.text)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (pkg != null && pkg.companions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  More(
                    '${pkg.companions.length} companion '
                    '${pkg.companions.length == 1 ? 'package' : 'packages'} '
                    'on pub.dev',
                    style: _text(_f, weight: 610, color: _full),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final m in pkg.companions)
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 6),
                            child: Wrap(
                              children: [
                                _link(
                                  'https://pub.dev/packages/${m.name}',
                                  Text(
                                    m.name,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontFamilyFallback: kMono,
                                      fontSize: _f * .9,
                                    ),
                                  ),
                                  faint: true,
                                ),
                                if (m.text.isNotEmpty)
                                  Text(
                                    ' — ${m.text}',
                                    style: _text(_f, color: _ink2),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (stack.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Made with ',
                          style: _text(_f, weight: 610, color: _full),
                        ),
                        TextSpan(text: stack.join(', ')),
                      ],
                    ),
                    style: _text(_f, color: _ink2),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    Widget entries(List<Widget> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in list.indexed) ...[
          if (i > 0) ...[
            SizedBox(height: columns ? 40 : 32),
            Container(height: 1, color: _line),
            SizedBox(height: columns ? 40 : 32),
          ],
          e,
        ],
      ],
    );

    final jobs = c.experience.where((x) => x.summary.isNotEmpty).length;
    return [
      part(
        'about',
        c.menu['about'] ?? 'About',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (p.intro.isNotEmpty) lead(p.intro),
            prose(summary, LinkedText(links.names)),
            if (total > 0) ...[
              const SizedBox(height: 32),
              Wrap(
                spacing: 23,
                runSpacing: 20,
                children: [
                  number(
                    total,
                    'installs',
                    SiteIcon('download', size: _f, shadow: false),
                  ),
                  for (final s in stores)
                    number(
                      s.total,
                      s.store,
                      SiteLogo(
                        logoOf(s.store).isEmpty ? 'store' : logoOf(s.store),
                        size: _f,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 36),
            grid(17, 20, [
              for (final f in c.about.facts)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.label, style: _text(_f * .9375, color: _ink2)),
                    _link(
                      factLink(f.label, f.value),
                      Text(whole(f.value), style: _text(_f, weight: 610)),
                    ),
                  ],
                ),
            ]),
          ],
        ),
      ),
      for (final (i, a) in c.about.parts.indexed)
        part(
          i == 0 ? 'help' : slug(a.title),
          a.title,
          grid(18, 28, [
            for (final s in a.items)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  h3(s.title),
                  const SizedBox(height: 4),
                  _linked(LinkedText(links.names).split(s.text)),
                ],
              ),
          ]),
        ),
      part(
        'skills',
        c.menu['skills'] ?? 'Skills',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, g) in c.skills.indexed)
              Container(
                decoration: i == 0
                    ? null
                    : BoxDecoration(
                        border: Border(top: BorderSide(color: _line)),
                      ),
                padding: EdgeInsets.fromLTRB(0, i == 0 ? 0 : 14, 0, 14),
                child: Flex(
                  direction: look.vw <= 560 ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: look.vw <= 560 ? width : _f * 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.name,
                            style: _text(_f, weight: 610, color: _full),
                          ),
                          if (g.note.isNotEmpty)
                            Text(g.note, style: _text(_f * .875, color: _ink2)),
                        ],
                      ),
                    ),
                    SizedBox(width: look.vw <= 560 ? 0 : 28, height: 4),
                    SizedBox(
                      width: look.vw <= 560 ? width : body - _f * 12 - 28,
                      child: g.items.length <= 30
                          ? Text(g.items.join(', '))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(g.items.take(18).join(', ')),
                                More(
                                  '${g.items.length - 18} more',
                                  style: _text(_f, weight: 610, color: _full),
                                  child: Text(g.items.skip(18).join(', ')),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      part(
        'experience',
        c.menu['experience'] ?? 'Work',
        entries([
          for (var i = 0; i < c.work.length; i++)
            if (!c.work[i].isProject) entry(c.work[i], null, c.workKeys[i]),
        ]),
        [
          '$jobs ${jobs == 1 ? 'product' : 'products'}',
          if (total > 0) '${formatDownloads(total)} installs',
        ].join(', '),
      ),
      part(
        'packages',
        c.menu['packages'] ?? 'Packages',
        entries([
          for (final (i, x) in c.packages.indexed)
            entry(null, x, c.packageKeys[i]),
        ]),
        [
          '${c.packages.length} packages',
          if (c.packages.any((x) => x.companions.isNotEmpty))
            '${c.packages.fold(c.packages.length, (n, x) => n + x.companions.length)} on pub.dev',
        ].join(', '),
      ),
      part(
        'projects',
        'Open source',
        entries([
          for (var i = 0; i < c.work.length; i++)
            if (c.work[i].isProject) entry(c.work[i], null, c.workKeys[i]),
        ]),
      ),
      part(
        'contact',
        c.menu['contact'] ?? 'Contact',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.contact.headline.isNotEmpty) lead(c.contact.headline),
            prose(c.contact.text, LinkedText(const [])),
            const SizedBox(height: 24),
            for (final w in waysOf(c))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    SiteLogo(
                      logoOf(w.label, w.url).isEmpty
                          ? 'store'
                          : logoOf(w.label, w.url),
                      size: _f * 1.2,
                    ),
                    SizedBox(width: _f * .8),
                    SizedBox(width: _f * 6, child: Text(w.label)),
                    Expanded(
                      child: _link(
                        w.url,
                        Text(
                          soft(w.note.isEmpty ? w.url : w.note),
                          style: _text(_f),
                        ),
                        faint: true,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }
}
