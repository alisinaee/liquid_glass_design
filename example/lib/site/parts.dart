// What several boxes show in the same way: heads, facts, stores, links, points.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'content.dart';
import 'icons.dart';
import 'look.dart';
import 'section.dart';
import 'widgets.dart';

// ------------------------------------------------------------------- icons

(String, Tone?) factIcon(String label) {
  final s = label.toLowerCase();
  bool has(String re) => RegExp(re).hasMatch(s);
  if (has('locat|place|city')) return ('pin', Tone.coral);
  if (has('experienc|date|year|since')) return ('clock', Tone.sky);
  if (has('lang')) return ('globe', Tone.teal);
  if (has('edu|school|univ|degree')) return ('edu', Tone.indigo);
  if (has('compan|org|client')) return ('building', Tone.sky);
  if (has('stack|tech|tool')) return ('code', Tone.green);
  if (has('star')) return ('star', null);
  if (has('type|kind|packag|pub\\.dev|sdk|version')) {
    return ('pkg', Tone.orange);
  }
  if (has('platform')) return ('device', Tone.violet);
  if (has('now|current')) return ('spark', Tone.amber);
  return ('', null);
}

(String, Tone) serviceIcon(String title) {
  final s = title.toLowerCase();
  bool has(String re) => RegExp(re).hasMatch(s);
  if (has('mvp|scratch|launch|freelanc')) return ('rocket', Tone.orange);
  if (has('bank|secur|verif|trust')) return ('shield', Tone.green);
  if (has('achiev|award|cultur')) return ('star', Tone.amber);
  if (has('measur|cost|number')) return ('chart', Tone.sky);
  if (has('school|educat|knowledge')) return ('edu', Tone.indigo);
  if (has('store|platform|palette')) return ('device', Tone.violet);
  if (has('vpn|global')) return ('globe', Tone.teal);
  if (has('runtime|engine')) return ('layers', Tone.indigo);
  if (has(r'\bai\b|llm|agent|model')) return ('cpu', Tone.violet);
  if (has('rescue|refactor|clean')) return ('wrench', Tone.amber);
  if (has(r'blue|\bble\b|iot|track')) return ('bluetooth', Tone.sky);
  if (has('now|sdui')) return ('clock', Tone.sky);
  if (has('logspy|debug|source')) return ('code', Tone.green);
  return ('spark', Tone.amber);
}

String skillIcon(String name) {
  final s = name.toLowerCase();
  bool has(String re) => RegExp(re).hasMatch(s);
  if (has(r'\bios\b|swift|apple')) return 'apple';
  if (has('secur|identity|crypt')) return 'shield';
  if (has(r'design|\bux\b')) return 'brush';
  if (has('mobile|app|flutter') && !has('package')) return 'phone';
  if (has('ai|llm|agent')) return 'cpu';
  if (has('arch|sdui|system')) return 'layers';
  if (has('state|bloc|riverpod')) return 'branch';
  if (has('tool|ci|cd|devops')) return 'wrench';
  if (has('lang|code|other')) return 'code';
  if (has('pack|lib|pub')) return 'pkg';
  return 'layers';
}

Tone skillTone(String name) {
  final s = name.toLowerCase();
  bool has(String re) => RegExp(re).hasMatch(s);
  if (has(r'\bios\b|swift|apple')) return Tone.grey;
  if (has('secur|identity|crypt')) return Tone.coral;
  if (has(r'design|\bux\b')) return Tone.teal;
  if (has('mobile|app|flutter') && !has('package')) return Tone.sky;
  if (has('ai|llm|agent')) return Tone.violet;
  if (has('arch|sdui|system')) return Tone.indigo;
  if (has('state|bloc|riverpod')) return Tone.green;
  if (has('tool|ci|cd|devops')) return Tone.amber;
  if (has('lang|code|other')) return Tone.pink;
  if (has('pack|lib|pub')) return Tone.orange;
  return Tone.indigo;
}

/// One full colour with a white drawing on it.
class Badge extends StatelessWidget {
  const Badge(this.name, {super.key, required this.size, this.radius = .27});
  final String name;
  final double size, radius;

  @override
  Widget build(BuildContext context) {
    final plate = skillTone(name).plate;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(const Color(0xFFFFFFFF), plate, .84)!, plate],
          ),
        ),
        child: SiteIcon(
          skillIcon(name),
          size: size * .56,
          color: kInk,
          shadow: false,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- texts

/// The small heading of a part: an icon, a name, and a figure on the right.
class SubHead extends StatelessWidget {
  const SubHead(
    this.box,
    this.icon,
    this.tone,
    this.title, {
    super.key,
    this.figure,
    this.level = 4,
  });
  final BoxCtx box;
  final String icon, title;
  final Tone tone;
  final String? figure;
  final int level;

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final f = box.u * .9375 * look.n('noteSize', 100) / 100;
    return Heading(
      level,
      child: Row(
        children: [
          SiteIcon(icon, size: f * .98, tone: tone, opacity: .86),
          SizedBox(width: f * .45),
          Expanded(
            child: Text(title, style: look.body(f, height: 1.35, color: kInk2)),
          ),
          if (figure != null && figure!.isNotEmpty)
            Text(
              figure!,
              style: look.body(f, weight: look.wBold, height: 1.35),
            ),
        ],
      ),
    );
  }
}

class Paragraphs extends StatelessWidget implements Lined {
  const Paragraphs(
    this.text, {
    super.key,
    required this.style,
    this.links,
    this.gap = .9,
    this.from,
  });

  /// The number of its first line, when they come in one after the other.
  final int? from;
  final String text;
  final TextStyle style;
  final LinkedText? links;
  final double gap;

  static Iterable<String> _split(String text) =>
      text.split(RegExp(r'\n{2,}')).where((p) => p.trim().isNotEmpty);

  @override
  Widget lined(Liner line) => Paragraphs(
    text,
    style: style,
    links: links,
    gap: gap,
    from: line.take(_split(text).length),
  );

  @override
  Widget build(BuildContext context) {
    final list = _split(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in list.indexed) ...[
          if (i > 0) SizedBox(height: style.fontSize! * gap),
          _numbered(
            from,
            i,
            links == null
                ? Text(whole(p.trim()), style: style)
                : Pretty(
                    links!.split(p.trim()),
                    style: style,
                    builder: (parts) => LinkText(parts, style: style),
                  ),
          ),
        ],
      ],
    );
  }
}

Widget _numbered(int? from, int i, Widget child) =>
    from == null ? child : Line(from + i, child: child);

final Map<TextStyle, double> _zeros = <TextStyle, double>{};

/// How wide [count] zeros are, which is what `66ch` means in CSS.
double ch(TextStyle style, double count) =>
    count *
    (_zeros[style] ??= (TextPainter(
      text: TextSpan(text: '0', style: style.copyWith(letterSpacing: 0)),
      textDirection: TextDirection.ltr,
    )..layout()).width);

/// A paragraph as a browser lays it out. With `text-wrap: pretty` the lines above a short last line
/// give it some words, and lines are as high as they are set, where Flutter rounds to whole pixels.
class Pretty extends StatelessWidget {
  const Pretty(
    this.parts, {
    super.key,
    required this.style,
    required this.builder,
  });

  /// Texts that follow each other, and where each one leads.
  final List<(String, String)> parts;
  final TextStyle style;

  /// Builds one line.
  final Widget Function(List<(String, String)> parts) builder;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final String text = parts.map((p) => p.$1).join();
    final double high = scaler.scale(style.fontSize!) * style.height!;
    return LayoutBuilder(
      builder: (context, box) {
        final List<int> starts = _starts(text, box.maxWidth, scaler);
        final int count = starts.length;
        double top(int line) =>
            line == count ? count * high : (line * high).roundToDouble();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < count; i++)
              SizedBox(
                height: top(i + 1) - top(i),
                child: OverflowBox(
                  alignment: AlignmentDirectional.topStart,
                  maxHeight: double.infinity,
                  child: builder(
                    _line(
                      starts[i],
                      i + 1 < count ? starts[i + 1] : text.length,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  List<(String, String)> _line(int from, int to) {
    final List<(String, String)> out = [];
    int at = 0;
    for (final (String text, String url) in parts) {
      final int a = math.max(from - at, 0);
      final int b = math.min(to - at, text.length);
      if (a < b) out.add((text.substring(a, b), url));
      at += text.length;
    }
    if (out.isNotEmpty) out.last = (out.last.$1.trimRight(), out.last.$2);
    return out;
  }

  TextPainter _lay(
    String text,
    TextScaler scaler, [
    double width = double.infinity,
  ]) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout(maxWidth: width);

  /// Where each line starts.
  List<int> _starts(String text, double width, TextScaler scaler) {
    final TextPainter usual = _lay(text, scaler, width);
    final List<LineMetrics> lines = usual.computeLineMetrics();
    final List<int> starts = [
      for (final LineMetrics line in lines)
        usual
            .getPositionForOffset(Offset(0, line.baseline - line.ascent / 2))
            .offset,
    ];
    if (!width.isFinite || lines.length < 2 || lines.last.width >= width / 3) {
      return starts;
    }
    // Only the last four lines move.
    final int count = math.min(4, lines.length);
    final int start = starts[lines.length - count];
    final String tail = text.substring(start);
    final TextPainter row = _lay(tail, scaler);
    final List<int> spaces = [
      for (int i = 1; i < tail.length; i++)
        if (tail.codeUnitAt(i) == 0x20) i,
    ];
    if (spaces.length < 2) return starts;
    final Map<int, double> at = {
      for (final int i in [
        0,
        ...spaces,
        ...spaces.map((i) => i + 1),
        tail.length,
      ])
        i: row.getOffsetForCaret(TextPosition(offset: i), Rect.zero).dx,
    };
    // The most even lines win. What is left over in the last one does not count, but it gets more
    // than one word.
    (double, List<int>)? best(int from, int left) {
      if (left == 1) {
        final bool fits = at[tail.length]! - at[from]! <= width;
        return fits && spaces.last > from ? (0, const []) : null;
      }
      (double, List<int>)? found;
      for (final int end in spaces) {
        if (end <= from) continue;
        final double rest = width - (at[end]! - at[from]!);
        if (rest < 0) break;
        final (double, List<int>)? next = best(end + 1, left - 1);
        if (next == null) continue;
        final double score = rest * rest + next.$1;
        if (found == null || score < found.$1) {
          found = (score, [start + end, ...next.$2]);
        }
      }
      return found;
    }

    final List<int>? ends = best(0, count)?.$2;
    if (ends == null) return starts;
    return [
      ...starts.take(lines.length - count + 1),
      for (final int end in ends) end + 1,
    ];
  }
}

/// `max-width: 66ch` and the like.
class Measure extends StatelessWidget implements Lined {
  const Measure(this.width, {super.key, required this.child});
  final double width;
  final Widget child;

  @override
  Widget lined(Liner line) => Measure(width, child: numbered(child, line));

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

/// A name, a value, and where it leads.
class Facts extends StatelessWidget implements Lined {
  const Facts(
    this.box,
    this.rows, {
    super.key,
    required this.columns,
    this.from,
  });
  final int? from;
  final BoxCtx box;
  final List<Fact> rows;
  final int columns;

  Iterable<Fact> get _shown => rows.where((r) => r.value.isNotEmpty);

  @override
  Widget lined(Liner line) =>
      Facts(box, rows, columns: columns, from: line.take(_shown.length));

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final f = box.u * .9375 * look.n('noteSize', 100) / 100;
    return Columns(
      count: columns,
      gapX: box.u * 1.5,
      gapY: box.u * .875,
      children: [
        for (final (i, r) in _shown.indexed)
          _numbered(
            from,
            i,
            Tap(
              url: r.url,
              builder: (context, s) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (factIcon(r.label).$1.isNotEmpty) ...[
                        SiteIcon(
                          factIcon(r.label).$1,
                          size: f * .98,
                          tone: factIcon(r.label).$2,
                          opacity: .86,
                        ),
                        SizedBox(width: f * .45),
                      ],
                      Flexible(
                        child: Text(
                          r.label,
                          style: look.body(f, height: 1.35, color: kInk2),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: box.u * .12),
                  Balanced(
                    child: Text(
                      whole(r.value),
                      style: look
                          .body(box.u, weight: look.wBold, height: 1.4)
                          .copyWith(
                            decoration: s.hovered
                                ? TextDecoration.underline
                                : null,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Where an app can be found: mark, number and name of each store.
class Stores extends StatelessWidget implements Lined {
  const Stores(
    this.box,
    this.items,
    this.total, {
    super.key,
    this.title = 'App stores',
    this.level = 4,
    this.from,
  });
  final int? from;
  final BoxCtx box;
  final List<Market> items;
  final int total;
  final String title;
  final int level;

  List<Market> get _main => items
      .where(
        (m) =>
            parseDownloads(m.downloads) > 0 ||
            logoOf(m.store, m.url).isNotEmpty,
      )
      .toList();

  /// Its heading, each tile, and the line of the others.
  @override
  Widget lined(Liner line) => Stores(
    box,
    items,
    total,
    title: title,
    level: level,
    from: line.take(1 + _main.length + (items.length > _main.length ? 1 : 0)),
  );

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final main = _main;
    final also = items.where((m) => !main.contains(m)).toList();
    final small = box.u * .8125 * look.n('noteSize', 100) / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _numbered(
          from,
          0,
          SubHead(
            box,
            'download',
            Tone.green,
            title,
            figure: total > 0 ? '${formatDownloads(total)} installs' : null,
            level: level,
          ),
        ),
        if (main.isNotEmpty) ...[
          SizedBox(height: box.u * .6),
          Columns(
            count: box.width >= 460
                ? Columns.fit(box.inner, box.u * 9.5, 14)
                : 2,
            gapX: 14,
            gapY: 6,
            children: [
              for (final (i, m) in main.indexed)
                _numbered(
                  from,
                  1 + i,
                  Tile(
                    box,
                    url: m.url,
                    logo: logoOf(m.store, m.url),
                    value: m.downloads.isEmpty ? 'Live' : m.downloads,
                    label: m.store,
                  ),
                ),
            ],
          ),
        ],
        if (also.isNotEmpty) ...[
          SizedBox(height: box.u * .6),
          _numbered(
            from,
            1 + main.length,
            LinkText(
              [
                (main.isEmpty ? 'On ' : 'Also on ', ''),
                for (final (i, m) in also.indexed) ...[
                  if (i > 0) (i == also.length - 1 ? ' and ' : ', ', ''),
                  (m.store, m.url),
                ],
              ],
              style: look.body(small * 1.08, color: kInk2),
              line: kInk2,
            ),
          ),
        ],
      ],
    );
  }
}

/// A mark, a large figure and what it counts.
class Tile extends StatelessWidget {
  const Tile(
    this.box, {
    super.key,
    required this.url,
    required this.logo,
    required this.value,
    required this.label,
  });
  final BoxCtx box;
  final String url, logo, value, label;

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final small = box.u * .8125 * look.n('noteSize', 100) / 100;
    return Lit(
      url: url,
      bleed: EdgeInsets.symmetric(horizontal: box.u * .5),
      child: null,
      builder: (context, hovered) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.u * 3.25),
        child: Row(
          children: [
            SiteLogo(logo, size: box.u * 2.25),
            SizedBox(width: box.u * .7),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountUp(
                    value,
                    style: look.body(
                      box.u * 1.1875,
                      weight: look.wHeavy,
                      height: 1.15,
                      spacing: -.02,
                      tabular: true,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: look.body(small, height: 1.35, color: kInk2),
                        ),
                      ),
                      if (url.isNotEmpty) ...[
                        const SizedBox(width: 2),
                        Arrow(url, size: small * 1.05, hovered: hovered),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Points extends StatelessWidget implements Lined {
  const Points(
    this.box,
    this.points, {
    super.key,
    required this.links,
    this.from,
  });
  final int? from;
  final BoxCtx box;
  final List<String> points;
  final LinkedText links;

  @override
  Widget lined(Liner line) =>
      Points(box, points, links: links, from: line.take(points.length));

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final style = look.body(box.u, weight: look.wMid);
    final wide = box.width >= 660;
    // The same split for each build, so each name is linked once.
    final items = [for (final t in points) links.split(t)];
    Widget point(List<(String, String)> parts) => Stack(
      children: [
        Positioned(
          left: 2,
          top: look.leading * box.u * .5 - .21 * box.u,
          child: Container(
            width: .42 * box.u,
            height: .42 * box.u,
            decoration: BoxDecoration(
              color: kInk,
              borderRadius: BorderRadius.circular(.135 * box.u),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: box.u * 1.375),
          child: Pretty(
            parts,
            style: style,
            builder: (line) => LinkText(line, style: style),
          ),
        ),
      ],
    );
    Widget column(
      Iterable<List<(String, String)>> list,
      double gap, [
      int skip = 0,
    ]) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in list.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          _numbered(from, skip + i, point(p)),
        ],
      ],
    );
    if (!wide) return column(items, box.u * .65);
    // Columns of nearly the same height, as the site balances them.
    final gap = clampD(4 * box.cq, 24, 56);
    final room = (box.inner - gap) / 2 - box.u * 1.375;
    final heights = [
      for (final t in points)
        (TextPainter(
          text: TextSpan(text: whole(t), style: style),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: math.max(0, room))).height,
    ];
    double tall(int from, int to) =>
        heights.sublist(from, to).fold(0.0, (sum, h) => sum + h + box.u * .8);
    var half = (items.length + 1) ~/ 2;
    for (var i = 1; i < items.length; i++) {
      if (math.max(tall(0, i), tall(i, items.length)) <
          math.max(tall(0, half), tall(half, items.length))) {
        half = i;
      }
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(items.take(half), box.u * .8)),
        SizedBox(width: gap),
        Expanded(child: column(items.skip(half), box.u * .8, half)),
      ],
    );
  }
}

/// The head of an entry.
class DetailHead extends StatelessWidget {
  const DetailHead(
    this.box, {
    super.key,
    required this.picture,
    required this.title,
    required this.note,
  });
  final BoxCtx box;
  final Widget Function(double size) picture;
  final String title;
  final Widget? note;

  static double pictureSize(BoxCtx box) =>
      clampD(9 * box.cq, 56, 76) * box.grow;

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    return Row(
      children: [
        picture(pictureSize(box)),
        SizedBox(width: box.u * 1.125),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(
                3,
                child: Text(
                  title,
                  style: look.heading(
                    clampD(3.7 * box.cq, 1.4375 * look.rem, 1.875 * look.rem) *
                        box.grow,
                  ),
                ),
              ),
              if (note != null) ...[
                SizedBox(height: box.u * .3),
                DefaultTextStyle.merge(
                  style: look.body(box.u, weight: look.wMid, color: kInk2),
                  child: note!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A part of an entry that has a line above it where the box is wide.
class Ruled extends StatelessWidget implements Lined {
  const Ruled(this.box, {super.key, this.padding = 1.125, required this.child});
  final BoxCtx box;
  final double padding;
  final Widget child;

  @override
  Widget lined(Liner line) =>
      Ruled(box, padding: padding, child: numbered(child, line));

  @override
  Widget build(BuildContext context) => box.width < 660
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Rule(),
            SizedBox(height: box.u * padding),
            child,
          ],
        );
}

/// A part of an entry whose own parts come in one after the other, as the
/// lines of the site do.
abstract interface class Lined {
  /// Itself with its parts numbered by [line].
  Widget lined(Liner line);
}

/// One part below the other, each a line of its own or several. Gaps are none.
class LineColumn extends StatelessWidget implements Lined {
  const LineColumn(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget lined(Liner line) =>
      LineColumn([for (final c in children) numbered(c, line)]);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  );
}

/// [c] with its lines numbered: its own parts, or itself as one of them.
Widget numbered(Widget c, Liner line) => switch (c) {
  final Lined l => l.lined(line),
  final Columns l => l.lined(line),
  SizedBox(child: null) => c,
  _ => line(c),
};

/// The parts of an entry, one below the other.
class DetailColumn extends StatelessWidget {
  const DetailColumn(this.box, this.children, {super.key});
  final BoxCtx box;
  final List<Widget?> children;

  @override
  Widget build(BuildContext context) {
    final line = Liner();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.nonNulls.indexed) ...[
          if (i > 0) SizedBox(height: box.u * 1.375),
          numbered(c, line),
        ],
      ],
    );
  }
}

/// The end of an entry: what it is made with, and where to find it.
class DetailFoot extends StatelessWidget implements Lined {
  const DetailFoot(
    this.box, {
    super.key,
    required this.stack,
    required this.ways,
    required this.group,
    this.from,
  });
  final int? from;
  final BoxCtx box;
  final List<String> stack;
  final List<Link> ways;
  final String Function(String) group;

  @override
  Widget lined(Liner line) => DetailFoot(
    box,
    stack: stack,
    ways: ways,
    group: group,
    from: line.take((stack.isEmpty ? 0 : 1) + (ways.isEmpty ? 0 : 1)),
  );

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final style = look.body(box.u, weight: look.wBold, height: 1.6);
    return Ruled(
      box,
      child: _Foot(
        least: box.u * 16,
        gapX: box.u * 2,
        gapY: box.u * 1.25,
        children: [
          if (stack.isNotEmpty)
            _numbered(
              from,
              0,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SubHead(box, 'code', Tone.green, 'Made with'),
                  SizedBox(height: box.u * .35),
                  Chain(
                    fontSize: box.u,
                    color: kInk,
                    step: 1.42,
                    dot: .3,
                    children: [
                      for (final s in stack)
                        Tap(
                          url: group(s),
                          radius: 6,
                          builder: (context, state) => Text(
                            s,
                            style: style.copyWith(
                              decoration: state.hovered
                                  ? TextDecoration.underline
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          if (ways.isNotEmpty)
            _numbered(
              from,
              stack.isEmpty ? 0 : 1,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final l in ways)
                    Pill(
                      label: l.label,
                      url: l.url,
                      fontSize: box.u,
                      out: l.url.startsWith('http'),
                      // On white a toned drawing turns darker at once.
                      lead: (s, hovered) => logoOf(l.label, l.url).isEmpty
                          ? SiteIcon(
                              'globe',
                              size: s,
                              opacity: .86,
                              color: hovered ? Tone.teal.dark : Tone.teal.line,
                            )
                          : SiteLogo(logoOf(l.label, l.url), size: s),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// `.detail-foot`: the links stand at the end of the last line of what it was
/// made with, as long as that keeps [least] of width; else they go below.
class _Foot extends MultiChildRenderObjectWidget {
  const _Foot({
    required this.least,
    required this.gapX,
    required this.gapY,
    required super.children,
  });
  final double least, gapX, gapY;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFoot(least, gapX, gapY);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFoot)
      ..least = least
      ..gapX = gapX
      ..gapY = gapY
      ..markNeedsLayout();
  }
}

class _FootData extends ContainerBoxParentData<RenderBox> {}

class _RenderFoot extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FootData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FootData> {
  _RenderFoot(this.least, this.gapX, this.gapY);
  double least, gapX, gapY;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FootData) child.parentData = _FootData();
  }

  @override
  void performLayout() {
    final wide = constraints.maxWidth;
    final first = firstChild, second = first == null ? null : childAfter(first);
    final side = second?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    if (second != null && least + gapX + side <= wide) {
      first!.layout(
        BoxConstraints.tightFor(width: wide - side - gapX),
        parentUsesSize: true,
      );
      second.layout(BoxConstraints.tightFor(width: side), parentUsesSize: true);
      final high = math.max(first.size.height, second.size.height);
      (first.parentData! as _FootData).offset = Offset(
        0,
        high - first.size.height,
      );
      (second.parentData! as _FootData).offset = Offset(
        wide - side,
        high - second.size.height,
      );
      size = constraints.constrain(Size(wide, high));
      return;
    }
    var y = 0.0;
    for (var child = first; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: wide), parentUsesSize: true);
      if (y > 0) y += gapY;
      (child.parentData! as _FootData).offset = Offset(0, y);
      y += child.size.height;
    }
    size = constraints.constrain(Size(wide, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
