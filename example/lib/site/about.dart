// About: the text about the person, and what they offer.
import 'package:flutter/widgets.dart';

import 'content.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';
import 'parts.dart';
import 'section.dart';
import 'widgets.dart';

/// The title of a box, with the icon of its section.
class PaneHead extends StatelessWidget {
  const PaneHead(
    this.box, {
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    this.note = '',
  });
  final BoxCtx box;
  final String icon, title, note;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final size =
        clampD(5.6 * box.cq, 1.5 * look.rem, 1.875 * look.rem) * box.grow;
    final style = look.heading(size);
    final f = style.fontSize!;
    return Padding(
      padding: EdgeInsets.only(bottom: box.u * 1.375),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(
            2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Its drawing starts where the text below starts.
                Transform.translate(
                  offset: Offset(-.12 * f, 0),
                  child: SiteIcon(icon, size: f * .92, tone: tone),
                ),
                SizedBox(width: f * .4 - .12 * f),
                Flexible(child: Text(title, style: style)),
              ],
            ),
          ),
          SizedBox(height: f * .09),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Balanced(
              child: Text(
                note,
                style: look.body(
                  box.u * look.n('noteSize', 100) / 100,
                  color: kInk2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final part = scope.controller.part;
    return Section(
      detailKey: '$part',
      main: (context, box) => _main(scope, box),
      detail: (context, box) => _detail(context, scope, box),
    );
  }

  Widget _main(SiteScope scope, BoxCtx box) {
    final c = scope.content;
    final look = box.look;
    final line = Liner();

    // Stores of all apps together.
    final byStore = <String, StoreTotal>{};
    var total = 0;
    for (final x in c.experience) {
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
    final stores =
        (byStore.values.toList()..sort(
              (a, b) =>
                  a.total != b.total ? b.total - a.total : b.apps - a.apps,
            ))
            .map(
              (s) => Market(
                s.store,
                storeLink(s.store),
                s.total > 0
                    ? formatDownloads(s.total)
                    : '${s.apps} ${s.apps == 1 ? 'app' : 'apps'}',
              ),
            )
            .where((m) => logoOf(m.store).isNotEmpty)
            .toList();

    Widget ruled(Widget child) => Padding(
      padding: EdgeInsets.only(top: box.u * 1.5 + (look.wide ? 0 : 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Rule(),
          SizedBox(height: box.u * 1.125),
          child,
        ],
      ),
    );

    final facts = [
      for (final f in c.about.facts)
        // A name stays on one line.
        Fact(
          f.label,
          whole(f.value.replaceAll('Bu-Ali Sina', 'Bu-Ali\u00A0Sina')),
          factLink(f.label, f.value),
        ),
    ];
    final prose = look.body(box.u * 1.0625, weight: look.wMid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(
          PaneHead(
            box,
            icon: 'about',
            tone: Tone.sky,
            title: c.menu['about'] ?? 'About',
          ),
        ),
        numbered(
          Measure(
            ch(prose, 66),
            child: Paragraphs(
              c.about.summary,
              style: prose,
              links: LinkedText(c.links.names),
            ),
          ),
          line,
        ),
        if (facts.isNotEmpty)
          ruled(numbered(Facts(box, facts, columns: 2), line)),
        if (stores.isNotEmpty)
          ruled(numbered(Stores(box, stores, total, level: 3), line)),
      ],
    );
  }

  Widget _detail(BuildContext context, SiteScope scope, BoxCtx box) {
    final c = scope.content;
    final look = box.look;
    final parts = c.about.parts;
    if (parts.isEmpty) return const SizedBox();
    final part = scope.controller.part.clamp(0, parts.length - 1);
    final line = Liner();

    final Widget head = parts.length > 1
        ? Semantics(
            label: 'More about me',
            explicitChildNodes: true,
            child: Filters(box, [
              for (final (i, p) in parts.indexed)
                FilterPill(
                  box,
                  icon: i == 0 ? 'rocket' : serviceIcon(p.title).$1,
                  tone: i == 0 ? Tone.orange : serviceIcon(p.title).$2,
                  label: p.title,
                  pressed: i == part,
                  onTap: () => scope.controller.setPart(i),
                ),
            ]),
          )
        : Heading(
            3,
            child: Text(
              c.about.servicesTitle,
              style: look.heading(
                clampD(3.8 * box.cq, 1.3125 * look.rem, 1.625 * look.rem) *
                    box.grow,
                height: 1.15,
              ),
            ),
          );

    final items = parts[part].items;
    final h4 = look.body(
      box.u * 1.1875,
      weight: look.wBold,
      height: 1.3,
      spacing: -.015,
    );
    final text = look.body(box.u, weight: look.wMid);
    Widget service(int i, TitledText s) {
      var url = part > 0
          ? c.links.about('${s.title}, ${s.text}')
          : c.links.topic('${s.title}, ${s.text}');
      if (url.isEmpty && part > 0) url = c.links.topic(parts[part].title);
      if (url.isEmpty) url = '/contact';
      final (icon, tone) = serviceIcon(s.title);
      return Container(
        decoration: BoxDecoration(
          border: i == items.length - 1 && look.wide
              ? null
              : const Border(bottom: BorderSide(color: kLine)),
        ),
        padding: EdgeInsets.only(
          top: box.u * .375,
          bottom: i == items.length - 1 && look.wide ? 0 : box.u * .375,
        ),
        child: Lit(
          url: url,
          bleed: EdgeInsets.symmetric(horizontal: box.u * .75),
          child: null,
          builder: (context, hovered) => Padding(
            padding: EdgeInsets.symmetric(vertical: box.u * .6875),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Heading(
                  4,
                  child: Row(
                    children: [
                      SiteIcon(
                        icon,
                        size: h4.fontSize! * .98,
                        tone: tone,
                        opacity: .86,
                      ),
                      SizedBox(width: h4.fontSize! * .45),
                      Expanded(child: Text(s.title, style: h4)),
                      Arrow(url, size: h4.fontSize!, hovered: hovered),
                    ],
                  ),
                ),
                SizedBox(height: box.u * .25),
                // `.services p` is `text-wrap: pretty`, and its words may
                // break at a hyphen, as the site does not keep them whole.
                Pretty(
                  [(s.text, '')],
                  style: text,
                  builder: (line) => Text(line.first.$1, style: text),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(head),
        SizedBox(height: box.u * .625),
        // The lines of the part that is opened come in again.
        Entrance(
          key: ValueKey(part),
          delay: Entrance.of(context)?.controller.isCompleted ?? false
              ? 0
              : 0.54,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in items.indexed) Line(i, child: service(i, s)),
            ],
          ),
        ),
      ],
    );
  }
}

class Filters extends StatelessWidget {
  const Filters(this.box, this.children, {super.key});
  final BoxCtx box;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Wrap(spacing: 6, runSpacing: 6, children: children),
  );
}

/// The white pill of the filter that is on.
class FilterPill extends StatelessWidget {
  const FilterPill(
    this.box, {
    super.key,
    required this.label,
    required this.pressed,
    required this.onTap,
    this.icon,
    this.logo,
    this.tone,
    this.close = false,
    this.semantics,
  });
  final BoxCtx box;
  final String label;
  final String? icon, logo, semantics;
  final Tone? tone;
  final bool pressed, close;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = box.look;
    final f = box.u * .875;
    return Tap(
      onTap: onTap,
      button: true,
      radius: 999,
      toggled: pressed,
      label: semantics,
      builder: (context, s) => AnimatedContainer(
        duration: Duration(milliseconds: calmOf(context) ? 0 : 200),
        curve: kEase,
        constraints: const BoxConstraints(minHeight: 34),
        padding: EdgeInsets.symmetric(horizontal: f * .85),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: pressed
              ? kWhite
              : s.hovered
              ? const Color(0x24FFFFFF)
              : const Color(0x00FFFFFF),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: pressed ? null : Border.all(color: kLine),
        ),
        // `color .2s ease`: the text turns as its ground does. The shadow
        // under it does not turn, it is there or not.
        child: Eased(
          pressed,
          builder: (context, t, child) => DefaultTextStyle.merge(
            style: TextStyle(
              color: Color.lerp(kInk, kBlack, t),
              shadows: pressed ? const [] : kHalo,
            ),
            child: child!,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Very narrow boxes keep the names only.
              if (box.width > 330 && logo != null) ...[
                SiteLogo(logo!, size: f * 1.08),
                const SizedBox(width: 6),
              ],
              if (box.width > 330 && icon != null) ...[
                Builder(
                  builder: (context) => SiteIcon(
                    icon!,
                    size: f * 1.08,
                    color: tone == null
                        ? null
                        : pressed
                        ? tone!.dark
                        : tone!.line,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Builder(
                  builder: (context) => Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: look.body(
                      f,
                      weight: look.wBold,
                      height: 1.25,
                      color: DefaultTextStyle.of(context).style.color!,
                    ),
                  ),
                ),
              ),
              if (close) ...[
                const SizedBox(width: 6),
                SiteIcon('close', size: f * 1.08, opacity: .7),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
