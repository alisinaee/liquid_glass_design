// The first box: who, what, and where to reach.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'content.dart';
import 'glass_box.dart';
import 'icons.dart';
import 'look.dart';
import 'parts.dart';
import 'section.dart';
import 'widgets.dart';

/// As high as its text. Where the screen is too low, the text gets a little
/// smaller at first, and then the least important parts are left out.
class HeroBox extends StatefulWidget {
  const HeroBox({super.key});
  @override
  State<HeroBox> createState() => _HeroBoxState();
}

class _HeroBoxState extends State<HeroBox> {
  double _fit = 1;
  int _less = 0;
  double? _height;
  Object? _fitted;
  int _run = 0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _run++;
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _fitIn(double room) async {
    final run = ++_run;
    Future<bool> apply(VoidCallback change) async {
      if (!mounted || run != _run) return false;
      setState(change);
      await WidgetsBinding.instance.endOfFrame;
      return mounted && run == _run;
    }

    Future<bool> over() async => (_height ?? 0) > room + 1;
    Future<bool> shrink() =>
        closest((k) => apply(() => _fit = k), over, 1, 0.84);

    if (!await apply(() => _less = 0)) return;
    if (await shrink()) return;
    while (_less < 6 && await over()) {
      if (!await apply(() => _less++)) return;
    }
    // What is left may have room again.
    await shrink();
  }

  @override
  Widget build(BuildContext context) {
    final look = SiteScope.of(context).look;
    final room = math.max(0.0, look.vh - look.top - 20);
    final width = look.heroWidth;
    final key = (look.window, textFactor(context));
    if (_fitted != key) {
      _fitted = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_fitIn(room));
      });
    }
    return Padding(
      padding: EdgeInsets.only(top: look.top),
      child: Center(
        child: SizedBox(
          width: width,
          height: math.min(_height ?? room, room),
          child: BoxArrival(
            builder: (presence) => Entrance(
              delay: waitOf(context) + .24,
              child: GlassBox(
                presence: presence,
                radius: look.radius,
                shift: look.n('hoverShift', 8),
                scale: look.n('hoverScale', 2) / 100,
                glow: look.n('hoverGlow', 30) / 100,
                lens: look.n('hoverLens', 30) / 100,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(
                    context,
                  ).copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: MeasureSize(
                      onSize: (s) {
                        if (_height == s.height) return;
                        _height = s.height;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() {});
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.all(look.heroPad),
                        child: _HeroIn(
                          BoxCtx(look, width, look.heroPad, _fit),
                          _less,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroIn extends StatelessWidget {
  const _HeroIn(this.box, this.less);
  final BoxCtx box;
  final int less;

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final content = scope.content;
    final look = box.look;
    final p = content.profile;
    final links = content.links;
    final rem = look.rem;
    final cq = box.cq;
    final wide = box.width >= 720;
    final side = wide && look.low;
    final line = Liner();

    final photo = p.photo.isEmpty
        ? null
        : Tap(
            url: '/about',
            excludeFocus: true,
            radius: look.radius * .72,
            label: '${p.name}, ${p.role}',
            builder: (context, _) => Picture(
              p.photo,
              p.name,
              size: side
                  ? 88
                  : wide
                  ? clampD(17 * cq, 116, 220) * box.grow
                  : clampD(22 * cq, 84, 176) * box.grow,
              radius:
                  look.radius *
                  .72 /
                  (side
                      ? 88
                      : wide
                      ? clampD(17 * cq, 116, 220) * box.grow
                      : clampD(22 * cq, 84, 176) * box.grow),
            ),
          );

    final h1 = look.display(
      look.low
          ? clampD(7 * cq, 2 * rem, 3 * rem)
          : wide
          ? clampD(9.4 * cq, 3 * rem, 7 * rem) * box.grow
          : clampD(10.2 * cq, 2 * rem, 5 * rem) * box.grow,
    );
    final roleSize = side
        ? 1.125 * rem
        : wide
        ? clampD(2.35 * cq, 1.125 * rem, 1.75 * rem) * box.grow
        : clampD(2.9 * cq, 1.0625 * rem, 1.5 * rem) * box.grow;
    final role = look.body(
      roleSize,
      weight: look.wBold,
      height: 1.28,
      spacing: -.015,
    );

    Widget plain(
      String text,
      String url,
      TextStyle style, {
      bool balance = true,
      bool underline = true,
    }) => Tap(
      url: url,
      radius: 6,
      builder: (context, s) {
        final t = Text(
          whole(text),
          style: style.copyWith(
            decoration: s.hovered && underline
                ? TextDecoration.underline
                : null,
          ),
        );
        return balance ? Balanced(child: t) : t;
      },
    );

    final who = Row(
      children: [
        if (photo != null) ...[
          photo,
          SizedBox(
            width: wide ? clampD(3.4 * cq, 24, 48) : clampD(4 * cq, 16, 34),
          ),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(
                1,
                child: Transform.translate(
                  offset: Offset(1, box.width <= 520 ? 0 : -2),
                  // The name has no line under the pointer.
                  child: plain(p.name, '/about', h1, underline: false),
                ),
              ),
              SizedBox(height: roleSize * .55 - (box.width <= 520 ? 2 : 0)),
              plain(p.role, '/experience', role, balance: false),
              if (p.role2.isNotEmpty)
                plain(
                  p.role2,
                  links.group(p.role2).isEmpty
                      ? '/experience'
                      : links.group(p.role2),
                  role,
                  balance: false,
                ),
            ],
          ),
        ),
      ],
    );

    final introSize = side
        ? 1.1875 * rem * box.fit
        : wide
        ? clampD(2.35 * cq, 1.25 * rem, 1.75 * rem) * box.fit
        : clampD(2.6 * cq, 1.0625 * rem, 1.375 * rem) * box.fit;
    final intro = p.intro.isEmpty || less >= 4
        ? null
        : Tap(
            url: '/about',
            excludeFocus: true,
            radius: 6,
            builder: (context, s) => Balanced(
              child: Text(
                whole(p.intro),
                style: look
                    .body(
                      introSize,
                      weight: look.wBold,
                      height: 1.35,
                      spacing: -.015,
                    )
                    .copyWith(
                      decoration: s.hovered ? TextDecoration.underline : null,
                    ),
              ),
            ),
          );

    // ------------------------------------------------------------ the facts
    final job = content.experience
        .where((x) => x.start.isNotEmpty && x.end.isEmpty)
        .firstOrNull;
    var rows = <Fact>[
      if (job != null)
        Fact(
          'Now',
          [
            job.name,
            brief(job.company),
          ].where((s) => s.isNotEmpty).join(' at '),
          links.entry(job.name),
        ),
      if (content.packages.isNotEmpty)
        Fact('Packages', '${content.packages.length} on pub.dev', '/packages'),
      for (final f in content.about.facts.take(5))
        Fact(
          f.label,
          f.value,
          factLink(f.label, f.value).isEmpty
              ? '/about'
              : factLink(f.label, f.value),
        ),
    ];
    // Each step of `data-less` leaves out a little more.
    if (less >= 5) {
      rows = [];
    } else if (less >= 4) {
      rows = rows.take(2).toList();
    } else if (less >= 3) {
      rows = rows.take(3).toList();
    } else if (less >= 1) {
      rows = rows.take(4).toList();
    }
    final dtSize = box.u * .9375 * look.n('noteSize', 100) / 100;
    final narrow = box.width <= 520;
    Widget dt(Fact f) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (factIcon(f.label).$1.isNotEmpty) ...[
          SiteIcon(
            factIcon(f.label).$1,
            size: dtSize * .98,
            tone: factIcon(f.label).$2,
            opacity: .86,
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            f.label,
            style: look.body(dtSize, height: 1.3, color: kInk2),
          ),
        ),
      ],
    );
    Widget dd(Fact f, bool hovered) => Balanced(
      child: Text(
        whole(f.value),
        style: look
            .body(
              box.u,
              weight: look.wBold,
              height: 1.35,
              spacing: narrow ? -.0025 : 0,
            )
            .copyWith(decoration: hovered ? TextDecoration.underline : null),
      ),
    );
    Widget fact(Fact f, {double? label}) => Tap(
      url: f.url,
      radius: 6,
      builder: (context, s) => label == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [dt(f), dd(f, s.hovered)],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(width: label, child: dt(f)),
                Expanded(child: dd(f, s.hovered)),
              ],
            ),
    );
    final labelW = math.min(
      box.u * textFactor(context) * (wide ? 7.6 : 7),
      box.inner * .42,
    );
    Widget brief0;
    if (wide) {
      brief0 = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, f) in rows.indexed) ...[
            if (i > 0) const Rule(),
            Padding(
              padding: EdgeInsets.only(
                top: i == 0 ? 0 : box.u * (side ? .42 : .52),
                bottom: i == rows.length - 1 ? 0 : box.u * (side ? .42 : .52),
              ),
              child: fact(f, label: labelW),
            ),
          ],
        ],
      );
    } else if (narrow) {
      brief0 = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, f) in rows.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            fact(f, label: labelW),
          ],
        ],
      );
    } else {
      brief0 = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Columns(
            count: 2,
            gapX: 24,
            gapY: 10,
            children: [for (final f in rows.take(4)) fact(f)],
          ),
          for (final f in rows.skip(4)) ...[
            const SizedBox(height: 10),
            fact(f),
          ],
        ],
      );
    }

    // ---------------------------------------------------------- the numbers
    final byStore = <String, StoreTotal>{};
    var total = 0;
    for (final x in content.experience) {
      for (final m in x.markets) {
        if (m.store.trim().isEmpty) continue;
        final count = parseDownloads(m.downloads);
        total += count;
        final cur = byStore.putIfAbsent(
          m.store.toLowerCase(),
          () => StoreTotal(m.store),
        );
        cur.total += count;
        cur.apps++;
      }
    }
    final stores = byStore.values.where((s) => s.total > 0).toList()
      ..sort((a, b) => b.total - a.total);
    final tiny = box.width <= 325;
    final numbers = [
      (total, 'installs', '', '/experience'),
      for (final s in stores)
        (
          s.total,
          s.store,
          logoOf(s.store).isEmpty ? 'store' : logoOf(s.store),
          storeLink(s.store),
        ),
    ];
    final strong = box.u * (wide ? 1.75 : 1.375);
    final caption = tiny
        ? box.u * .75
        : box.u * (wide ? .875 : .8125) * look.n('noteSize', 100) / 100;
    Widget number((int, String, String, String) n) => Lit(
      url: n.$4,
      bleed: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CountUp(
            formatDownloads(n.$1),
            style: look.body(
              strong,
              weight: look.wHeavy,
              height: 1.15,
              spacing: -.025,
              tabular: true,
            ),
          ),
          const SizedBox(height: 1),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              n.$3.isEmpty
                  ? SiteIcon(
                      'download',
                      size: box.u * .95,
                      tone: Tone.green,
                      opacity: .86,
                    )
                  : SiteLogo(n.$3, size: box.u * .95),
              SizedBox(width: tiny ? 4 : 5),
              Flexible(
                child: Text(
                  n.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: look.body(caption, height: 1.3, color: kInk2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    Widget? installs;
    if (total > 0 && less < 6) {
      // `justify-content: space-between`, and three columns where narrow.
      final per = box.width <= 605 ? 3 : numbers.length;
      installs = Semantics(
        label: 'Installs by app store',
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < numbers.length; i += per) ...[
              if (i > 0) SizedBox(height: box.width <= 520 ? 12 : 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < per; c++)
                    Flexible(
                      child: Stack(
                        children: [
                          // Every column is as wide as its widest entry.
                          Visibility(
                            visible: false,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: ExcludeSemantics(
                              child: Stack(
                                children: [
                                  for (var k = c; k < numbers.length; k += per)
                                    ExcludeFocus(child: number(numbers[k])),
                                ],
                              ),
                            ),
                          ),
                          if (i + c < numbers.length) number(numbers[i + c]),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    final skills = p.skills.isEmpty || less >= 3
        ? null
        : Semantics(
            label: 'Main skills',
            explicitChildNodes: true,
            child: Chain(
              fontSize: box.u,
              color: kInk,
              rowGap: box.width <= 520 ? 3 : 2,
              children: [
                for (final s in p.skills)
                  plain(
                    s,
                    links.group(s).isEmpty ? '/skills' : links.group(s),
                    look.body(box.u, weight: look.wBold),
                    balance: false,
                  ),
              ],
            ),
          );

    // ---------------------------------------------------------------- reach
    final ways = [
      if (content.contact.email.isNotEmpty)
        Link('Email', 'mailto:${content.contact.email}'),
      ...content.contact.links.take(2),
    ];
    Widget pill(Link w) => Pill(
      label: w.label,
      url: w.url,
      fontSize: narrow ? box.u * .9375 : box.u,
      minHeight: math.max(44, box.u * (narrow ? .9375 : 1) * 2.7),
      padding: narrow ? (box.width <= 345 ? 5 : 8) : null,
      center: narrow,
      lead: narrow || logoOf(w.label, w.url).isEmpty
          ? null
          : (s, _) => SiteLogo(logoOf(w.label, w.url), size: s),
    );
    final status = p.status.isEmpty || less >= 2
        ? null
        : plain(
            p.status,
            '/contact',
            look.body(box.u, weight: look.wBold, height: 1.35),
          );
    Widget pills;
    if (!narrow) {
      pills = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final w in ways) pill(w)],
      );
    } else {
      // `flex: 1 1 auto`: they share each row; very narrow, two and one.
      final per = box.width <= 325 || textFactor(context) > 1.3
          ? 2
          : ways.length;
      pills = Column(
        children: [
          for (var i = 0; i < ways.length; i += per) ...[
            if (i > 0) const SizedBox(height: 6),
            Row(
              children: [
                for (var c = i; c < math.min(i + per, ways.length); c++) ...[
                  if (c > i) const SizedBox(width: 6),
                  Expanded(child: pill(ways[c])),
                ],
              ],
            ),
          ],
        ],
      );
    }
    final Widget reach;
    if (wide) {
      reach = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (status != null) ...[status, SizedBox(height: box.u * .8)],
          pills,
        ],
      );
    } else {
      // The status and the links share a row when both fit.
      reach = Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [
          if (status != null) SizedBox(width: box.inner, child: status),
          SizedBox(width: narrow ? box.inner : null, child: pills),
        ],
      );
    }

    const rule = Rule();
    if (wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!side) ...[
            line(who),
            SizedBox(height: box.u * 1.5),
            rule,
            SizedBox(height: box.u * 1.4),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 114,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (side) ...[line(who), SizedBox(height: box.u)],
                    if (intro != null) line(intro),
                    if (skills != null) ...[
                      SizedBox(height: box.u * .9),
                      line(skills),
                    ],
                    SizedBox(height: side ? 12 : box.u * 1.4),
                    line(reach),
                  ],
                ),
              ),
              SizedBox(width: 5 * cq),
              Expanded(flex: 100, child: line(brief0)),
            ],
          ),
          if (installs != null) ...[
            SizedBox(height: side ? 12 : box.u * 1.4),
            rule,
            SizedBox(height: side ? 12 : box.u * 1.2),
            line(installs),
          ],
        ],
      );
    }
    final low = look.low;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(who),
        if (intro != null) ...[SizedBox(height: introSize * 1.1), line(intro)],
        if (rows.isNotEmpty) ...[
          SizedBox(height: narrow ? 18 : 13),
          rule,
          SizedBox(height: narrow ? 14 : 12),
          line(brief0),
        ],
        if (installs != null) ...[
          const SizedBox(height: 12),
          rule,
          SizedBox(height: narrow ? 12 : 15),
          line(installs),
        ],
        if (skills != null) ...[
          SizedBox(height: low ? 12 : (narrow ? 16 : 14)),
          line(skills),
        ],
        SizedBox(height: low ? 12 : 14),
        rule,
        const SizedBox(height: 14),
        line(reach),
        // Rounded line heights of the page add up to this.
        const SizedBox(height: 2),
      ],
    );
  }
}
