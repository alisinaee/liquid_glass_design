// Skills: the groups, and the words of the open one with the work they were
// used in.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'about.dart';
import 'content.dart';
import 'icons.dart';
import 'list.dart';
import 'look.dart';
import 'parts.dart';
import 'section.dart';
import 'widgets.dart';

/// The button above an entry on a phone.
class BackButtonPill extends StatefulWidget {
  const BackButtonPill(this.label, {super.key});
  final String label;

  @override
  State<BackButtonPill> createState() => _BackButtonPillState();
}

class _BackButtonPillState extends State<BackButtonPill> {
  late String _label = widget.label;

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    // The entry keeps its label while it slides away.
    if (scope.controller.item != null) _label = widget.label;
    final look = scope.look;
    return Align(
      alignment: Alignment.centerLeft,
      child: Tap(
        button: true,
        onTap: scope.controller.leaveItem,
        radius: 22,
        builder: (context, s) => Container(
          height: 44,
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: s.pressed ? kLine : const Color(0x00000000),
              width: 1.5,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                SiteIcon('back', size: look.rem * 1.375),
                const SizedBox(width: 2),
                Text(_label, style: look.body(look.rem, weight: look.wBold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the page before is called.
String nameOf(SiteScope scope, String fallback) {
  final r = scope.controller.previous;
  if (r == null || r.scene.name == scope.controller.scene.name) {
    return fallback;
  }
  if (!r.scene.isSection) return r.scene.name == 'simple' ? 'Simple' : 'Home';
  return scope.content.menu[r.scene.name] ?? r.scene.name;
}

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final c = scope.content;
    final controller = scope.controller;
    if (c.skills.isEmpty) return const SizedBox();
    final found = c.skillKeys.indexOf(controller.item ?? '');
    final at = math.max(0, found);
    final key = c.skillKeys[at];
    final title = c.menu['skills'] ?? 'Skills';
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
              PaneHead(box, icon: 'skills', tone: Tone.violet, title: title),
            ),
            SiteList(
              box,
              line: line,
              current: key,
              onSelect: (k) => controller.select(k, wide: box.look.wide),
              rows: [
                for (final (i, g) in c.skills.indexed)
                  RowData(
                    key: c.skillKeys[i],
                    title: g.name,
                    sub: g.note,
                    url: '/skills/${c.skillKeys[i]}',
                    picture: (size) => Badge(g.name, size: size),
                    meta: (_) => Text('${g.items.length}'),
                  ),
              ],
            ),
          ],
        );
      },
      detail: (context, box) => Entrance(
        key: ValueKey(key),
        delay: _first(context) ? 0.54 : 0,
        child: _detail(scope, c.skills[at], box),
      ),
    );
  }

  static bool _first(BuildContext context) =>
      !(Entrance.of(context)?.controller.isCompleted ?? false);

  Widget _detail(SiteScope scope, SkillGroup group, BoxCtx box) {
    final c = scope.content;
    final look = box.look;
    final few = group.items.length < 7;
    final narrow = box.width <= 420;
    final size = box.u * (narrow ? 1 : 1.125) * look.n('wordSize', 100) / 100;
    final style = look.body(size, weight: look.wordW, height: 1.25);
    final count = narrow
        ? (few ? 1 : 2)
        : Columns.fit(box.inner, size * (few ? 16 : 11.25), size * 1.75);
    final line = Liner();

    Widget word(String text) {
      final (url: url, count: used) = c.links.skill(group, text);
      // A long name like "flutter_blue_plus" breaks between its parts.
      final shown = whole(text).replaceAll(RegExp('_(?=.)'), '_\u200b');
      return Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: kLine)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Lit(
          url: url,
          bleed: EdgeInsets.symmetric(horizontal: size * .6),
          child: null,
          builder: (context, hovered) => ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                box.width >= 660 ? size * 4 - 7 : 40,
                size * 2.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(child: Text(shown, style: style)),
                if (used > 0) ...[
                  SizedBox(width: size * .45),
                  Text(
                    '$used',
                    semanticsLabel:
                        ', used in $used ${used == 1 ? 'product' : 'products'}',
                    style: look.body(
                      size * .8 * look.n('noteSize', 100) / 100,
                      color: kInk2,
                    ),
                  ),
                ],
                if (url.isNotEmpty) ...[
                  SizedBox(width: size * .45),
                  Arrow(url, size: size, hovered: hovered),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final uses = c.links.usersOf(group);
    Widget? usedIn;
    if (uses.isNotEmpty) {
      final large = few && box.width >= 660;
      final f = box.u * (large ? 1.125 : 1);
      usedIn = LineColumn([
        if (!large) Ruled(box, child: _usedHead(box)) else _usedHead(box),
        SizedBox(height: f * (large ? .9 : .5)),
        Columns(
          count: Columns.fit(
            box.inner,
            f * (large ? 16 : 10.5),
            large ? f * 1.75 : 14,
          ),
          gapX: large ? f * 1.75 : 14,
          gapY: large ? 8 : 4,
          children: [
            for (final u in uses)
              Lit(
                url: '/experience/${u.key}',
                bleed: EdgeInsets.symmetric(horizontal: box.u * .5),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: f * (large ? 3.75 : 3.25),
                  ),
                  child: Row(
                    children: [
                      Picture(
                        u.x.icon,
                        u.x.name,
                        size: f * (large ? 2.75 : 2.25),
                      ),
                      SizedBox(width: f * .7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Balanced(
                              child: Text(
                                u.x.name,
                                style: look.body(
                                  f,
                                  weight: look.wBold,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            Text(
                              '${u.words.take(2).map((w) => w.replaceAll(RegExp(r'\s+with\s.*$'), '')).join(', ')}'
                              '${u.words.length > 2 ? ' +${u.words.length - 2}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: look.body(
                                box.u * .8125 * look.n('noteSize', 100) / 100,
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
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(
          DetailHead(
            box,
            picture: (s) => Badge(group.name, size: s, radius: .24),
            title: group.name,
            note: group.note.isEmpty ? null : Text(group.note),
          ),
        ),
        SizedBox(height: box.u * 1.375),
        Columns(
          count: count,
          gapX: size * (narrow ? 1.25 : 1.75),
          children: [for (final t in group.items) word(t)],
        ).lined(line),
        if (usedIn != null) ...[
          SizedBox(height: box.u * 1.375),
          numbered(usedIn, line),
        ],
      ],
    );
  }

  Widget _usedHead(BoxCtx box) =>
      SubHead(box, 'experience', Tone.amber, 'Used in');
}
