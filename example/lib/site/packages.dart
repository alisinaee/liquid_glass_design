// The published packages. The numbers are those of the content; nothing is
// asked from pub.dev.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'about.dart';
import 'content.dart';
import 'icons.dart';
import 'list.dart';
import 'look.dart';
import 'parts.dart';
import 'pub.dart';
import 'section.dart';
import 'skills.dart';
import 'widgets.dart';

const _pub = 'https://pub.dev';
const kMono = ['ui-monospace', 'SF Mono', 'Menlo', 'Consolas', 'Courier New'];

String pubUrl(Package x) =>
    x.pubName.isEmpty ? '' : '$_pub/packages/${x.pubName}';

/// pub.dev, the repository, and any extra links.
List<Link> packageLinks(Package x) {
  final seen = <String>{};
  final out = <Link>[];
  void push(String label, String url) {
    if (url.isNotEmpty && seen.add(url.toLowerCase())) {
      out.add(Link(label, url));
    }
  }

  push('View on pub.dev', pubUrl(x));
  if (RegExp(r'^[\w.-]+/[\w.-]+$').hasMatch(x.repo)) {
    push('GitHub', 'https://github.com/${x.repo}');
  }
  for (final l in x.links) {
    push(l.label, l.url);
  }
  return out;
}

class PackagesSection extends StatelessWidget {
  const PackagesSection({super.key});

  @override
  Widget build(BuildContext context) {
    for (final p in SiteScope.of(context).content.packages) {
      if (p.downloads > 0) unawaited(pubNumbers.ask(p.pubName));
    }
    // A new answer builds the rows and the open entry again.
    return ListenableBuilder(
      listenable: pubNumbers,
      builder: (context, _) => _section(context),
    );
  }

  Widget _section(BuildContext context) {
    final scope = SiteScope.of(context);
    final c = scope.content;
    final controller = scope.controller;
    final title = c.menu['packages'] ?? 'Packages';
    if (c.packages.isEmpty) return const SizedBox();
    final found = c.packageKeys.indexOf(controller.item ?? '');
    final at = math.max(0, found);
    final key = c.packageKeys[at];
    final companions = c.packages.fold(
      0,
      (sum, x) => sum + x.companions.length,
    );
    final n = c.packages.length;
    final note = [
      '$n ${n == 1 ? 'package' : 'packages'}',
      if (companions > 0) '${n + companions} on pub.dev',
    ].map((s) => s.replaceAll(' ', '\u00a0')).join('\u00a0· ');

    return Section(
      list: true,
      showDetail: found >= 0,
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
                icon: 'packages',
                tone: Tone.sky,
                title: title,
                note: note,
              ),
            ),
            SiteList(
              box,
              line: line,
              current: key,
              onSelect: (k) => controller.select(k, wide: box.look.wide),
              rows: [
                for (final (i, x) in c.packages.indexed)
                  RowData(
                    key: c.packageKeys[i],
                    title: x.name,
                    sub: x.what.isNotEmpty
                        ? x.what
                        : x.stack.take(2).join(', '),
                    url: '/packages/${c.packageKeys[i]}',
                    picture: (size) => Picture(x.icon, x.name, size: size),
                    meta: (current) => _meta(x, box, current),
                  ),
              ],
            ),
          ],
        );
      },
      detail: (context, box) => Entrance(
        key: ValueKey(key),
        delay: Entrance.of(context)?.controller.isCompleted ?? false ? 0 : 0.54,
        child: _detail(scope, c.packages[at], key, box),
      ),
    );
  }

  /// The number of this moment, or the stored one.
  static int _downloads(Package x) => pubNumbers.of(x.pubName) ?? x.downloads;

  Widget _meta(Package x, BoxCtx box, bool current) {
    final f = box.u * .875 * box.look.n('noteSize', 100) / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (x.version.isNotEmpty)
          Text('v${x.version}', maxLines: 1, overflow: TextOverflow.ellipsis),
        if (x.pubName.isNotEmpty && x.downloads > 0)
          Semantics(
            label: 'Downloads in the last 30 days',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SiteIcon(
                  'download',
                  size: f * 1.08,
                  color: current ? Tone.green.dark : Tone.green.line,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    exact(_downloads(x)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
        else if (x.score.isNotEmpty)
          Text(x.score, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _detail(SiteScope scope, Package x, String key, BoxCtx box) {
    final c = scope.content;
    final look = box.look;
    final links = LinkedText(c.links.names, '/packages/$key');
    final pub = x.pubName;
    final repo = RegExp(r'^[\w.-]+/[\w.-]+$').hasMatch(x.repo)
        ? 'https://github.com/${x.repo}/stargazers'
        : '';
    final tiles = <Widget>[
      if (pub.isNotEmpty && x.downloads > 0)
        Tile(
          box,
          url: '$_pub/packages/$pub/score',
          logo: 'pub',
          value: exact(_downloads(x)),
          label: 'last 30 days',
        ),
      if (x.score.isNotEmpty)
        Tile(
          box,
          url: pub.isEmpty ? '' : '$_pub/packages/$pub/score',
          logo: 'pub',
          value: x.score,
          label: 'pub points',
        ),
      if (x.version.isNotEmpty && pub.isNotEmpty)
        Tile(
          box,
          url: '$_pub/packages/$pub/versions',
          logo: 'pub',
          value: 'v${x.version}',
          label: 'latest version',
        ),
      if (x.stars > 0 && repo.isNotEmpty)
        Tile(
          box,
          url: repo,
          logo: 'github',
          value: '${x.stars}',
          label: x.stars == 1 ? 'GitHub star' : 'GitHub stars',
        ),
    ];
    final facts = [
      Fact('Package', pub, pubUrl(x)),
      Fact('Platforms', x.platforms.join(', ')),
      Fact('Published', x.start.isEmpty ? '' : month(x.start)),
    ].where((f) => f.value.isNotEmpty).toList();
    final prose = look.body(
      box.u * (box.width >= 660 ? 1.25 : 1.0625),
      weight: look.wMid,
      height: box.width >= 660 ? look.leading - .06 : look.leading,
      spacing: box.width >= 660 ? -.008 : 0,
    );
    final subBits = [
      'pub.dev',
      if (x.version.isNotEmpty) 'v${x.version}',
      if (x.start.isNotEmpty) 'Published ${month(x.start)}',
    ].join(' · ');

    return DetailColumn(box, [
      DetailHead(
        box,
        picture: (s) =>
            Picture(x.icon, x.name, size: s, radius: .24, letter: box.u * 1.6),
        title: x.name,
        note: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(subBits),
            if (x.stars > 0) ...[
              const Text(' · '),
              Tap(
                url: repo,
                radius: 6,
                label: '${x.stars} stars on GitHub',
                builder: (context, s) => ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: box.u * .5),
                      SiteIcon('star', size: box.u * .95, color: kStar),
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
      if (tiles.isNotEmpty)
        Ruled(
          box,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: SubHead(box, 'pkg', Tone.orange, 'pub.dev')),
                  // Only a number of this moment is called so.
                  if (pubNumbers.of(pub) != null && x.downloads > 0) _live(box),
                ],
              ),
              SizedBox(height: box.u * .6),
              Columns(
                count: box.width >= 460
                    ? Columns.fit(box.inner, box.u * 9.5, 14)
                    : 2,
                gapX: 14,
                gapY: 6,
                children: tiles,
              ),
            ],
          ),
        ),
      if (x.install.isNotEmpty) _install(box, x.install),
      if (facts.isNotEmpty)
        Ruled(
          box,
          child: Facts(
            box,
            facts,
            columns: math.max(
              1,
              math.min(
                facts.length,
                Columns.fit(box.inner, box.u * 8.5, box.u * 1.5),
              ),
            ),
          ),
        ),
      if (x.summary.isNotEmpty)
        Ruled(
          box,
          padding: 1.375,
          child: Measure(
            ch(prose, 80),
            child: Paragraphs(x.summary, style: prose, links: links),
          ),
        ),
      if (x.points.isNotEmpty) Points(box, x.points, links: links),
      if (x.companions.isNotEmpty) _companions(box, x),
      DetailFoot(
        box,
        stack: x.stack,
        ways: packageLinks(x),
        group: c.links.group,
      ),
    ]);
  }

  Widget _live(BoxCtx box) {
    final f = box.u * .8125;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: f * .5,
          height: f * .5,
          decoration: const BoxDecoration(
            color: Color(0xFF34D399),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: f * .4),
        Text('Live', style: box.look.body(f, weight: box.look.wBold)),
        const SizedBox(width: 3),
      ],
    );
  }

  Widget _install(BoxCtx box, String command) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 9, 10, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0x14FFFFFF),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 8,
        children: [
          Mono(
            command,
            style: box.look.body(box.u * .9375, weight: 500, height: 1.4),
          ),
          CopyButton(
            value: command,
            label: 'Copy',
            fontSize: box.u * .875,
            minHeight: math.max(36, box.u * .875 * 2.2),
            padding: box.u * .875 * .9,
          ),
        ],
      ),
    );
  }

  Widget _companions(BoxCtx box, Package x) {
    final look = box.look;
    return Ruled(
      box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SubHead(
            box,
            'pkg',
            Tone.orange,
            'Companion packages on pub.dev',
            figure: '${x.companions.length}',
          ),
          SizedBox(height: box.u * .6),
          Columns(
            count: Columns.fit(box.inner, box.u * 14.5, 14),
            gapX: 14,
            gapY: 6,
            children: [
              for (final p in x.companions)
                Lit(
                  url: RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(p.name)
                      ? '$_pub/packages/${p.name}'
                      : '',
                  bleed: EdgeInsets.symmetric(horizontal: box.u * .5),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.u * 3.1),
                    child: Row(
                      children: [
                        SiteLogo('pub', size: box.u * 1.9),
                        SizedBox(width: box.u * .7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${p.name} ↗',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontFamilyFallback: kMono,
                                  fontSize: box.u * .9375,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                              if (p.text.isNotEmpty)
                                Text(
                                  p.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: look.body(
                                    box.u *
                                        .8125 *
                                        look.n('noteSize', 100) /
                                        100,
                                    height: 1.35,
                                    color: kInk2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// No fixed-width font comes with the app, so each letter gets a cell of the
/// same width, that of Menlo.
class Mono extends StatelessWidget {
  const Mono(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final cell = MediaQuery.textScalerOf(context).scale(style.fontSize!) * .602;
    final words = RegExp(r'\S+\s*').allMatches(text).map((m) => m[0]!);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Wrap(
        children: [
          for (final w in words)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in w.characters)
                  SizedBox(
                    width: cell,
                    child: Text(
                      c,
                      style: style,
                      softWrap: false,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
