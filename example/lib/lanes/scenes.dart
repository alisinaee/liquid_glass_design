/// What the rows show in each place: a port of `site/scenes.ts` and of the
/// parts of `shared/links.js` that say where a phrase leads.
library;

import 'dart:math' as math;

enum SceneId {
  home,
  menu,
  simple,
  about,
  skills,
  experience,
  packages,
  contact,
}

/// The places that have a section of their own, in the order of the menu.
const List<SceneId> sections = [
  SceneId.about,
  SceneId.skills,
  SceneId.experience,
  SceneId.packages,
  SceneId.contact,
];

/// The big lanes that turn into the menu.
const List<int> menuLanes = [-4, -2, 0, 2, 4];

bool isMenuLane(int i) => i >= -4 && i <= 4 && i.isEven;

/// One phrase on a moving row, some with an app icon in front.
class LaneItem {
  const LaneItem(this.text, [this.icon = '']);
  final String text;

  /// The asset of the app icon, or empty.
  final String icon;

  @override
  bool operator ==(Object other) =>
      other is LaneItem && other.text == text && other.icon == icon;
  @override
  int get hashCode => Object.hash(text, icon);
  @override
  String toString() => icon.isEmpty ? text : '$text ($icon)';
}

/// 0..1 display values.
class Rgb {
  const Rgb(this.r, this.g, this.b);
  const Rgb.grey(double v, [double blue = 0]) : r = v, g = v, b = v + blue;
  final double r, g, b;

  static Rgb mix(Rgb a, Rgb b, double k) =>
      Rgb(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k);
  Rgb scale(double k) => Rgb(r * k, g * k, b * k);
}

class LanePaint {
  const LanePaint(this.bg, this.fg, [this.strength = 1, this.bright = 1]);
  final Rgb bg, fg;

  /// Strength and brightness of the app icons.
  final double strength, bright;
}

/// What the lanes show. Lane 0 is in the middle; even lanes are big, odd ones
/// small.
class LaneScene {
  const LaneScene({
    required this.text,
    required this.color,
    required this.drift,
    this.menu = false,
  });
  final List<LaneItem> Function(int lane) text;
  final LanePaint Function(int lane) color;

  /// The five big lanes in the middle become titles that stand still.
  final bool menu;
  final double drift;
}

/// The same rows before their text is there.
LaneScene emptyScene(LaneScene s) => LaneScene(
  text: s.text,
  menu: s.menu,
  drift: s.drift,
  color: (i) {
    final bg = s.color(i).bg;
    return LanePaint(bg, bg, 0, 1);
  },
);

/// The same rows in one colour and without text, like a sheet of paper.
LaneScene blankScene(LaneScene s, Rgb paper) => LaneScene(
  text: s.text,
  menu: s.menu,
  drift: s.drift,
  color: (i) => LanePaint(paper, paper, 0, 1),
);

class Scenes {
  const Scenes(this.home, this.menu, this.section, this.links);
  final LaneScene home;
  final LaneScene menu;
  final Map<SceneId, LaneScene> section;

  /// Where the texts on the rows lead.
  final Map<String, String> links;

  /// The rows of a place. The simple page has none of its own.
  LaneScene of(SceneId id) => switch (id) {
    SceneId.home || SceneId.simple => home,
    SceneId.menu => menu,
    _ => section[id]!,
  };
}

typedef _Json = Map<String, dynamic>;

_Json _map(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
List<dynamic> _list(Object? v) => v is List ? v : const [];
List<_Json> _maps(Object? v) => [for (final x in _list(v)) _map(x)];
String _str(Object? v) => v?.toString() ?? '';

final _web = RegExp(r'^(https?://|mailto:|tel:)', caseSensitive: false);
final _local = RegExp(r'^/(?!/)');
final _hash = RegExp(r'^#[\p{L}\p{N}-]+$', unicode: true);

String safeUrl(Object? v) {
  final url = _str(v).trim();
  if (_web.hasMatch(url)) return url;
  if (_local.hasMatch(url) || _hash.hasMatch(url)) return url;
  return '';
}

/// An icon is an address on the site, or already an asset of this app.
String _iconAsset(Object? v) {
  final url = _str(v).trim();
  if (url.startsWith('assets/')) return url;
  if (url.startsWith('/media/')) return 'assets$url';
  return '';
}

bool _even(int i) => i.isEven;

List<String> _unique(Iterable<Object?> list) =>
    {
      for (final v in list)
        if (_str(v).trim().isNotEmpty) _str(v).trim(),
    }.toList();

List<LaneItem> _uniqueItems(List<_Json> list) {
  final seen = <String>{};
  return [
    for (final x in list)
      if (_str(x['name']).trim().isNotEmpty && seen.add(_str(x['name']).trim()))
        LaneItem(_str(x['name']).trim(), _iconAsset(x['icon'])),
  ];
}

List<LaneItem> _items(List<String> texts) => [
  for (final t in texts) LaneItem(t),
];

/// Big lanes: bold topics, including experience and project names with their
/// icons.
(List<List<LaneItem>>, Map<SceneId, List<LaneItem>>) _topics(_Json c) {
  final groups = [for (final g in _maps(c['skills'])) _list(g['items'])];
  // Skills go round the groups, so a lane mixes languages, tools and AI work.
  final mixed = <Object?>[];
  for (var i = 0; i < 4; i++) {
    for (final g in groups) {
      if (i < g.length && _str(g[i]).isNotEmpty) mixed.add(g[i]);
    }
  }
  final exp = _uniqueItems(_maps(c['experience']));
  final pkg = _uniqueItems(_maps(c['packages']));
  final proj = _uniqueItems(_maps(c['projects']));
  final work = <LaneItem>[];
  for (var i = 0; i < math.max(exp.length, proj.length); i++) {
    if (i < exp.length) work.add(exp[i]);
    if (i < proj.length) work.add(proj[i]);
  }
  final profile = _map(c['profile']);
  final about = _items(_unique([profile['role'], profile['role2']]));
  final skills = _items(_unique([..._list(profile['skills']), ...mixed]));
  final contact = _items(
    _unique([
      profile['status'],
      for (final l in _maps(_map(c['contact'])['links'])) l['label'],
    ]),
  );
  return (
    [about, skills, exp, if (pkg.isNotEmpty) pkg, proj, contact],
    {
      SceneId.about: about,
      SceneId.skills: skills,
      SceneId.experience:
          work.isNotEmpty ? work : (exp.isNotEmpty ? exp : proj),
      SceneId.packages:
          pkg.isNotEmpty ? pkg : _items(['pub.dev', 'Flutter', 'Dart']),
      SceneId.contact: contact,
    },
  );
}

String _address(String url) => url
    .replaceFirst(RegExp(r'^https?://(www\.)?'), '')
    .replaceFirst(RegExp(r'/$'), '');

/// "Rastak Company (Hamkelasi System)" is "Rastak Company".
String _brief(String s) =>
    s.replaceAll(RegExp(r'\s*\(.*?\)'), '').split(',').first.trim();

String _fact(_Json f) {
  final value = _str(f['value']);
  return value.length > 42 ? _brief(value) : value;
}

/// Small lanes: name, email, phone and the other facts.
List<List<LaneItem>> _notes(_Json c) {
  final profile = _map(c['profile']);
  final contact = _map(c['contact']);
  return [
    _unique([
      profile['name'],
      contact['email'],
      profile['phone'],
      profile['place'],
    ]),
    _unique([
      for (final l in _maps(contact['links'])) _address(_str(l['url'])),
    ]),
    _unique([for (final f in _maps(_map(c['about'])['facts'])) _fact(f)]),
  ].where((list) => list.isNotEmpty).map(_items).toList();
}

// ------------------------------------------------------------------- links

final _marks = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

String _slug(String name) {
  final s = name
      .toLowerCase()
      .replaceAll(_marks, '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? 'item' : s;
}

List<String> _slugs(List<_Json> items) {
  final used = <String>{};
  return [
    for (final x in items)
      () {
        final base = _slug(_str(x['name']));
        var s = base;
        for (var n = 2; used.contains(s); n++) {
          s = '$base-$n';
        }
        used.add(s);
        return s;
      }(),
  ];
}

const _same = {
  'ble': 'bluetooth low energy',
  'flutter blue plus': 'bluetooth low energy',
  'flutter bloc': 'bloc',
  'sdui': 'server driven ui',
  'js': 'javascript',
  'ts': 'typescript',
};

String _plain(String text) =>
    text
        .toLowerCase()
        .replaceAll(
          RegExp(r'[^\p{L}\p{N}.+#]+|\.(?!\p{L})', unicode: true),
          ' ',
        )
        .replaceAll(RegExp(r'(?<=[a-z]{3})s\b'), '')
        .trim();

typedef _Name = ({String name, bool whole});

List<_Name> _namesIn(String text) => [
  for (final part in text
      .toLowerCase()
      .replaceFirst(RegExp(r'\s+with\s.*$'), '')
      .split(RegExp(r'\s*[,/()]\s*|\s+and\s+')))
    if (part.isNotEmpty)
      (name: _same[_plain(part)] ?? _plain(part), whole: part.contains('_')),
];

bool _holds(String long, String short) => ' $long '.contains(' $short ');

int _alike(String a, String b) {
  var most = 0;
  for (final x in _namesIn(a)) {
    for (final y in _namesIn(b)) {
      if (x.name == y.name) return 2;
      if (!x.whole &&
          !y.whole &&
          (_holds(x.name, y.name) || _holds(y.name, x.name))) {
        most = 1;
      }
    }
  }
  return most;
}

String _mapLink(String label, String value) {
  if (!RegExp('locat|place|city', caseSensitive: false).hasMatch(label)) {
    return '';
  }
  final away = RegExp(
    'remot|anywhere|worldwide|hybrid|on.?site',
    caseSensitive: false,
  );
  final place = value
      .split(',')
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty && !away.hasMatch(p))
      .join(', ');
  return place.isEmpty
      ? ''
      : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place)}';
}

String _factLink(String label, String value) {
  final map = _mapLink(label, value);
  if (map.isNotEmpty) return map;
  return RegExp('experienc', caseSensitive: false).hasMatch(label)
      ? '/experience'
      : '';
}

/// The texts on the rows lead to the same places as in the boxes.
Map<String, String> _linksFor(_Json c) {
  final work = [..._maps(c['experience']), ..._maps(c['projects'])];
  final keys = _slugs(work);
  final pkgs = _maps(c['packages']);
  final pkgKeys = _slugs(pkgs);
  final groups = _maps(c['skills']);
  final groupKeys = _slugs(groups);
  final skills = [
    for (var at = 0; at < groups.length; at++)
      for (final text in _list(groups[at]['items']))
        (text: _str(text), at: at, size: _list(groups[at]['items']).length),
  ];

  String entry(String name) {
    final names = _namesIn(name);
    bool named(_Json x) => _namesIn(
      _str(x['name']),
    ).any((a) => names.any((b) => a.name == b.name));
    final p = pkgs.indexWhere(named);
    if (p >= 0) return '/packages/${pkgKeys[p]}';
    final at = work.indexWhere(named);
    return at < 0 ? '' : '/experience/${keys[at]}';
  }

  String group(String word) {
    int named(int how) =>
        groups.indexWhere((g) => _alike(_str(g['name']), word) >= how);
    final like =
        [
          for (final s in skills)
            (at: s.at, size: s.size, how: _alike(s.text, word)),
        ].where((s) => s.how > 0).toList();
    final best = like.fold(0, (m, s) => math.max(m, s.how));
    final top = like.where((s) => s.how == best).toList();
    // The smallest group says most about it; the first one of that size.
    var first = top.isEmpty ? null : top.first;
    for (final s in top) {
      if (s.size < first!.size) first = s;
    }
    var at = -1;
    if (first?.how == 2) {
      at = first!.at;
    } else {
      for (final n in [named(2), first?.at ?? -1, named(1)]) {
        if (n >= 0) {
          at = n;
          break;
        }
      }
    }
    return at < 0 ? '' : '/skills/${groupKeys[at]}';
  }

  final p = _map(c['profile']);
  final contact = _map(c['contact']);
  final all = <String, String>{};
  void add(Object? text, String url) {
    final key = _str(text).trim();
    if (key.isNotEmpty && safeUrl(url).isNotEmpty) {
      all.putIfAbsent(key, () => url);
    }
  }

  for (final x in [...pkgs, ...work]) {
    add(x['name'], entry(_str(x['name'])));
  }
  add(p['name'], '/about');
  add(p['role'], '/experience');
  final two = group(_str(p['role2']));
  add(p['role2'], two.isEmpty ? '/experience' : two);
  add(p['status'], '/contact');
  add(p['place'], _mapLink('Location', _str(p['place'])));
  add(contact['email'], 'mailto:${_str(contact['email'])}');
  final tel = _str(p['phone']).trim();
  add(
    p['phone'],
    tel.isEmpty ? '' : 'tel:${tel.replaceAll(RegExp(r'[^+\d]'), '')}',
  );
  for (final l in _maps(contact['links'])) {
    for (final text in [_str(l['label']), _address(_str(l['url']))]) {
      add(text, _str(l['url']));
    }
  }
  for (final f in _maps(_map(c['about'])['facts'])) {
    final link = _factLink(_str(f['label']), _str(f['value']));
    add(_fact(f), link.isEmpty ? '/about' : link);
  }
  for (final text in [
    ..._list(p['skills']),
    for (final g in groups) ..._list(g['items']),
  ]) {
    var url = entry(_str(text));
    if (url.isEmpty) url = group(_str(text));
    add(text, url.isEmpty ? '/skills' : url);
  }
  return all;
}

// ------------------------------------------------------------------ scenes

const _space = [LaneItem(' ')];

/// A handful of phrases from a topic. The next lane with the same topic shows
/// the next handful.
List<LaneItem> _handful(List<LaneItem> list, int turn) {
  if (list.length <= 5) return list.isNotEmpty ? list : _space;
  final turns = math.min(3, (list.length / 4).ceil());
  return List.generate(4, (k) => list[(turn % turns * 4 + k) % list.length]);
}

/// Reads a number of the look.
double lookNum(Map<String, dynamic> look, String key, double fallback) {
  final v = look[key];
  return v is num ? v.toDouble() : fallback;
}

Scenes buildScenes(Map<String, dynamic> c) {
  final (homeCycle, topic) = _topics(c);
  final note = _notes(c);
  List<LaneItem> small(int i) =>
      note.isNotEmpty ? note[(i - 1) ~/ 2 % note.length] : _space;
  final look = _map(c['look']);
  final rowDim = lookNum(look, 'rowDim', 100) / 100;
  final smallDim = lookNum(look, 'smallDim', 100) / 100;
  final outerFade = lookNum(look, 'menuOuterFade', 100) / 100;
  final outerShade = lookNum(look, 'menuOuterShade', 100) / 100;
  final outerStyle = look['menuOuterStyle'] ?? 'alt';
  final menuSpeed = lookNum(look, 'menuSpeed', 60) / 100;
  final sectionSpeed = lookNum(look, 'sectionSpeed', 70) / 100;

  // A black row with white letters, and the other way round.
  (LanePaint, LanePaint) pair(double light, double dark) {
    final bg = Rgb.grey(dark / 100, 0.004);
    final fg = Rgb.grey(light / 100);
    return (LanePaint(bg, fg), LanePaint(fg, bg));
  }

  final (black, white) = pair(
    lookNum(look, 'white', 100),
    lookNum(look, 'black', 0),
  );
  final (titleBlack, titleWhite) = pair(
    lookNum(look, 'menuWhite', 100),
    lookNum(look, 'menuBlack', 0),
  );
  final outerBase = outerStyle == 'light' ? white.bg : black.bg;
  LanePaint dim(LanePaint p, double k) =>
      LanePaint(p.bg, Rgb.mix(p.bg, p.fg, k));
  LanePaint color(int i) =>
      dim(_even(i) ? black : white, _even(i) ? rowDim : rowDim * smallDim);

  final home = LaneScene(
    text: (i) {
      if (!_even(i)) return small(i);
      final at = i ~/ 2 + 2;
      return _handful(
        homeCycle[at % homeCycle.length],
        (at / homeCycle.length).floor(),
      );
    },
    color: color,
    drift: 1,
  );

  final menuNames = _map(c['menu']);
  final menu = LaneScene(
    menu: true,
    text: (i) {
      final idx = menuLanes.indexOf(i);
      if (idx >= 0) {
        final id = sections[idx].name;
        return [LaneItem(_str(menuNames[id] ?? id))];
      }
      return home.text(i);
    },
    // The five titles take turns in the black and white of the menu.
    color: (i) {
      if (i >= -4 && i <= 4) {
        return (i + 4) % 4 == 0 ? titleBlack : titleWhite;
      }
      final base = switch (outerStyle) {
        'dark' => black,
        'light' => white,
        _ => _even(i) ? black : white,
      };
      final dimmed = dim(base, _even(i) ? rowDim : rowDim * smallDim);
      Rgb faded(Rgb v) => Rgb.mix(outerBase, v.scale(outerShade), outerFade);
      return LanePaint(
        faded(dimmed.bg),
        faded(dimmed.fg),
        outerFade,
        outerShade,
      );
    },
    drift: menuSpeed,
  );

  // Behind a section every big lane carries that section's topic.
  final section = {
    for (final id in sections)
      id: LaneScene(
        text: (i) => _even(i) ? _handful(topic[id]!, i ~/ 2) : small(i),
        color: color,
        drift: sectionSpeed,
      ),
  };

  return Scenes(home, menu, section, _linksFor(c));
}
