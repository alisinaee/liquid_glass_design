// Contact: the headline, the address, and every way as a tile.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'about.dart';
import 'content.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';
import 'parts.dart';
import 'section.dart';
import 'widgets.dart';

/// Every way to reach the owner of the site.
List<Link> waysOf(SiteContent c) => [
  if (c.contact.email.isNotEmpty)
    Link('Email', 'mailto:${c.contact.email}', c.contact.email),
  if (c.profile.phone.trim().isNotEmpty)
    Link(
      'Phone',
      'tel:${c.profile.phone.replaceAll(RegExp(r'[^+\d]'), '')}',
      c.profile.phone.trim(),
    ),
  ...c.contact.links.where((l) => l.url.isNotEmpty),
];

/// A text that breaks behind the @ of an email address, when it has to.
String soft(String s) => s.replaceFirst('@', '@\u200b');

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SiteScope.of(context).content;
    return Section(
      need: 60,
      main: (context, box) => _main(c, box),
      detail: (context, box) => _ways(c, box),
    );
  }

  Widget _main(SiteContent c, BoxCtx box) {
    final look = box.look;
    final line = Liner();
    final x = c.contact;
    final headline = look.heading(
      clampD(4.6 * box.cq, 1.375 * look.rem, 1.875 * look.rem) * box.grow,
      height: 1.22,
    );
    final mail = look.body(box.u * 1.1875, weight: look.wBold, spacing: -.015);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(
          PaneHead(
            box,
            icon: 'contact',
            tone: Tone.green,
            title: c.menu['contact'] ?? 'Contact',
          ),
        ),
        line(Balanced(child: Text(whole(x.headline), style: headline))),
        SizedBox(height: headline.fontSize! * .6),
        numbered(
          Paragraphs(
            x.text,
            style: look.body(box.u * 1.0625, weight: look.wMid),
          ),
          line,
        ),
        if (x.email.isNotEmpty)
          line(
            Padding(
              padding: EdgeInsets.only(top: box.u * 1.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Rule(),
                  SizedBox(height: box.u * 1.4),
                  Tap(
                    url: 'mailto:${x.email}',
                    radius: 6,
                    builder: (context, s) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SiteLogo('mail', size: box.u * 1.575),
                        SizedBox(width: mail.fontSize! * .5),
                        Flexible(
                          child: Text(
                            soft(x.email),
                            style: mail.copyWith(
                              decoration: TextDecoration.underline,
                              decorationThickness: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: box.u * .75),
                  CopyButton(value: x.email, label: 'Copy email'),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _ways(SiteContent c, BoxCtx box) {
    final look = box.look;
    final ways = [
      ...waysOf(c),
      if (c.profile.resume.isNotEmpty) Link('Résumé', c.profile.resume, 'PDF'),
    ];
    String mark(Link w) => logoOf(w.label, w.url);
    final line = Liner();
    final noteSize = box.u * look.n('noteSize', 100) / 100;

    Widget logo(Link w, double size) => mark(w).isEmpty
        ? SiteIcon('globe', size: size, tone: Tone.teal)
        : SiteLogo(mark(w), size: size);

    if (!look.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in ways.indexed) ...[
            if (i > 0) const Rule(),
            line(
              Tap(
                url: w.url,
                radius: 6,
                builder: (context, s) => ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.u * 4.75),
                  child: Row(
                    children: [
                      logo(w, box.u * 2.75),
                      SizedBox(width: box.u * .875),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.label,
                              style: look.heading(box.u * 1.1875, height: 1.15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              soft(w.note),
                              style: look.body(
                                noteSize,
                                height: 1.3,
                                color: kInk2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: box.u * .875),
                      if (box.width > 330) SiteIcon('out', size: box.u * 1.375),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    final label =
        clampD(3.6 * box.cq, 1.25 * look.rem, 1.5 * look.rem) * box.grow;
    final logoSize = clampD(.074 * look.vh, 40, box.u * 3.5);
    final count = ways.length;
    Widget tile(int i) {
      final w = ways[i];
      final left = i.isEven;
      return line(
        Tap(
          url: w.url,
          radius: look.radius * .6,
          ringOffset: -3,
          builder: (context, s) => Container(
            constraints: BoxConstraints(minHeight: box.u * 8),
            // The first and last rows reach into the room of the box.
            padding: EdgeInsets.fromLTRB(
              box.u * (left ? .25 : 1.5),
              math.max(0, box.u * 1.25 - (i < 2 ? box.pad * .4 : 0)),
              box.u,
              math.max(0, box.u * 1.25 - (i >= count - 2 ? box.pad * .4 : 0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    logo(w, logoSize),
                    const Spacer(),
                    Eased(
                      s.hovered,
                      ms: 400,
                      curve: kSpring,
                      builder: (context, t, child) => Transform.translate(
                        offset: Offset(3 * t, -3 * t),
                        child: child,
                      ),
                      child: SiteIcon('out', size: box.u * 1.375, opacity: .7),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Eased(
                  s.hovered,
                  ms: 500,
                  curve: kSpring,
                  builder: (context, t, child) => Transform.translate(
                    offset: Offset(6 * t, 0),
                    child: child,
                  ),
                  child: Text(
                    w.label,
                    style: look.heading(label, height: 1.15),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  soft(w.note),
                  style: look.body(
                    math.min(noteSize, 3.35 * box.cq),
                    height: 1.3,
                    color: kInk2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    const side = BorderSide(color: kLine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i += 2)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i + 2 < count ? const Border(bottom: side) : null,
            ),
            child: i + 1 < count
                ? Stack(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: tile(i)),
                          Expanded(child: tile(i + 1)),
                        ],
                      ),
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: Center(
                            child: SizedBox(
                              width: 1,
                              height: double.infinity,
                              child: ColoredBox(color: kLine),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : tile(i),
          ),
      ],
    );
  }
}
