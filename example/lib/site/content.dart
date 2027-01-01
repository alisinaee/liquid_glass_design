// The typed model of assets/content.json, and what belongs together in it:
// skills and the work they were used in, stores and apps, names and pages.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

String _s(Object? v) => v?.toString() ?? '';
num _n(Object? v) => v is num ? v : num.tryParse(_s(v)) ?? 0;
Map<String, dynamic> _m(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};
List<T> _l<T>(Object? v, T Function(Object?) f) =>
    v is List ? v.map(f).toList() : <T>[];
List<String> _strings(Object? v) => _l(v, _s);

class TitledText {
  TitledText(Object? v) : title = _s(_m(v)['title']), text = _s(_m(v)['text']);
  final String title;
  final String text;
}

class Fact {
  const Fact(this.label, this.value, [this.url = '']);
  final String label;
  final String value;
  final String url;
}

class Link {
  const Link(this.label, this.url, [this.note = '']);
  factory Link.of(Object? v) =>
      Link(_s(_m(v)['label']), _s(_m(v)['url']), _s(_m(v)['note']));
  final String label;
  final String url;
  final String note;
}

class Market {
  const Market(this.store, this.url, this.downloads);
  factory Market.of(Object? v) =>
      Market(_s(_m(v)['store']), _s(_m(v)['url']), _s(_m(v)['downloads']));
  final String store;
  final String url;
  final String downloads;
}

class Profile {
  Profile(Map<String, dynamic> v)
    : photo = _s(v['photo']),
      name = _s(v['name']),
      role = _s(v['role']),
      role2 = _s(v['role2']),
      phone = _s(v['phone']),
      place = _s(v['place']),
      intro = _s(v['intro']),
      skills = _strings(v['skills']),
      status = _s(v['status']),
      // The site makes its PDF from the content, and offers that one.
      resume = _s(v['resume']).isEmpty
          ? ''
          : 'https://alisinaee.github.io/Ali-Sinaee-Resume.pdf';
  final String photo, name, role, role2, phone, place, intro, status, resume;
  final List<String> skills;
}

class AboutPart {
  const AboutPart(this.title, this.items);
  final String title;
  final List<TitledText> items;
}

class About {
  About(Map<String, dynamic> v)
    : summary = _s(v['summary']),
      facts = _l(
        v['facts'],
        (f) => Fact(_s(_m(f)['label']), _s(_m(f)['value'])),
      ),
      servicesTitle = _s(v['servicesTitle']),
      services = _l(v['services'], TitledText.new),
      more = _l(
        v['more'],
        (p) =>
            AboutPart(_s(_m(p)['title']), _l(_m(p)['items'], TitledText.new)),
      );
  final String summary, servicesTitle;
  final List<Fact> facts;
  final List<TitledText> services;
  final List<AboutPart> more;

  /// What the second box of About shows.
  List<AboutPart> get parts => [
    AboutPart(servicesTitle, services),
    ...more,
  ].where((p) => p.title.isNotEmpty && p.items.isNotEmpty).toList();
}

class SkillGroup {
  SkillGroup(Object? v)
    : name = _s(_m(v)['name']),
      note = _s(_m(v)['note']),
      items = _strings(_m(v)['items']);
  final String name, note;
  final List<String> items;
}

/// A job or an open-source project: one entry of Work.
class WorkItem {
  WorkItem(Object? v, {required this.isProject})
    : icon = _s(_m(v)['icon']),
      name = _s(_m(v)['name']),
      company = _s(_m(v)['company']),
      role = _s(_m(v)['role']),
      type = _s(_m(v)['type']),
      place = _s(_m(v)['place']),
      platforms = _strings(_m(v)['platforms']),
      what = _s(_m(v)['what']),
      start = _s(_m(v)['start']),
      end = _s(_m(v)['end']),
      summary = _s(_m(v)['summary']),
      url = _s(_m(v)['url']),
      pub = _s(_m(v)['pub']),
      stars = _n(_m(v)['stars']).toInt(),
      downloads = _n(_m(v)['downloads']).toInt(),
      points = _strings(_m(v)['points']),
      stack = _strings(_m(v)['stack']),
      details = _l(_m(v)['details'], TitledText.new),
      markets = _l(_m(v)['markets'], Market.of),
      links = _l(_m(v)['links'], Link.of);
  final bool isProject;
  final String icon, name, company, role, type, place, start, end;
  final String summary, url, pub, what;
  final int stars, downloads;
  final List<String> platforms, points, stack;
  final List<TitledText> details;
  final List<Market> markets;
  final List<Link> links;
}

class Package {
  Package(Object? v)
    : icon = _s(_m(v)['icon']),
      name = _s(_m(v)['name']),
      pub = _s(_m(v)['pub']),
      version = _s(_m(v)['version']),
      score = _s(_m(v)['score']),
      downloads = _n(_m(v)['downloads']).toInt(),
      stars = _n(_m(v)['stars']).toInt(),
      repo = _s(_m(v)['repo']),
      start = _s(_m(v)['start']),
      install = _s(_m(v)['install']),
      what = _s(_m(v)['what']),
      summary = _s(_m(v)['summary']),
      platforms = _strings(_m(v)['platforms']),
      points = _strings(_m(v)['points']),
      stack = _strings(_m(v)['stack']),
      links = _l(_m(v)['links'], Link.of),
      companions = _l(
        _m(v)['companions'],
        (c) => (name: _s(_m(c)['name']), text: _s(_m(c)['text'])),
      );
  final String icon, name, pub, version, score, repo, start, install, what;
  final String summary;
  final int downloads, stars;
  final List<String> platforms, points, stack;
  final List<Link> links;
  final List<({String name, String text})> companions;

  String get pubName => RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(pub) ? pub : '';
}

class Contact {
  Contact(Map<String, dynamic> v)
    : headline = _s(v['headline']),
      text = _s(v['text']),
      email = _s(v['email']),
      links = _l(v['links'], Link.of);
  final String headline, text, email;
  final List<Link> links;
}

class SiteContent {
  SiteContent(Map<String, dynamic> v)
    : profile = Profile(_m(v['profile'])),
      about = About(_m(v['about'])),
      skills = _l(v['skills'], SkillGroup.new),
      experience = _l(v['experience'], (x) => WorkItem(x, isProject: false)),
      projects = _l(v['projects'], (x) => WorkItem(x, isProject: true)),
      packages = _l(v['packages'], Package.new),
      contact = Contact(_m(v['contact'])),
      menu = _m(v['menu']).map((k, x) => MapEntry(k, _s(x))),
      look = _m(v['look']);

  factory SiteContent.parse(String json) => SiteContent(_m(jsonDecode(json)));

  static Future<SiteContent> load() async =>
      SiteContent.parse(await rootBundle.loadString('assets/content.json'));

  final Profile profile;
  final About about;
  final List<SkillGroup> skills;
  final List<WorkItem> experience, projects;
  final List<Package> packages;
  final Contact contact;
  final Map<String, String> menu;
  final Map<String, dynamic> look;

  late final List<WorkItem> work = [...experience, ...projects];
  late final List<String> workKeys = slugs(work.map((x) => x.name));
  late final List<String> packageKeys = slugs(packages.map((x) => x.name));
  late final List<String> skillKeys = slugs(skills.map((x) => x.name));
  late final Links links = Links(this);
}

// ------------------------------------------------------------------ addresses

String slug(String name) {
  var s = name.toLowerCase().replaceAll('é', 'e-');
  s = s
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? 'item' : s;
}

List<String> slugs(Iterable<String> names) {
  final used = <String>{};
  return names.map((name) {
    final base = slug(name);
    var s = base;
    for (var n = 2; used.contains(s); n++) {
      s = '$base-$n';
    }
    used.add(s);
    return s;
  }).toList();
}

// -------------------------------------------------------------------- numbers

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "2024-10" becomes "Oct 2024".
String month(String v) {
  final m = RegExp(r'^(\d{4})(?:-(\d{2}))?$').firstMatch(v);
  if (m == null) return v;
  if (m[2] == null) return m[1]!;
  return '${_months[(int.parse(m[2]!) - 1).clamp(0, 11)]} ${m[1]}';
}

/// A company name without what stands in brackets or behind a comma.
String brief(String s) =>
    s.replaceAll(RegExp(r'\s*\(.*?\)'), '').split(',').first.trim();

String span(WorkItem x) => x.start.isEmpty
    ? ''
    : x.start == x.end
    ? month(x.start)
    : '${month(x.start)} to ${x.end.isEmpty ? 'now' : month(x.end)}';

String years(WorkItem x) {
  String year(String v) => v.length < 4 ? v : v.substring(0, 4);
  final a = year(x.start);
  final b = x.end.isEmpty ? 'now' : year(x.end);
  return a.isEmpty
      ? ''
      : a == b
      ? a
      : '$a to $b';
}

int parseDownloads(String v) {
  final m = RegExp(r'^(\d+(?:\.\d+)?)\s*([kmb]?)\s*\+?$', caseSensitive: false)
      .firstMatch(
        v
            .replaceAll(
              RegExp(r',|installs?|downloads?', caseSensitive: false),
              '',
            )
            .trim(),
      );
  if (m == null) return 0;
  const scale = {'k': 1e3, 'm': 1e6, 'b': 1e9};
  return (double.parse(m[1]!) * (scale[m[2]!.toLowerCase()] ?? 1)).round();
}

String formatDownloads(int n) {
  if (n >= 1000000) {
    final v = ((n ~/ 100000) / 10).toStringAsFixed(1);
    return '${v.replaceAll(RegExp(r'\.0$'), '')}M+';
  }
  if (n >= 1000) return '${n ~/ 1000}K+';
  return n > 0 ? '$n+' : '';
}

int itemDownloads(WorkItem x) =>
    x.markets.fold(0, (sum, m) => sum + parseDownloads(m.downloads));

class StoreTotal {
  StoreTotal(this.store);
  final String store;
  int total = 0;
  int apps = 0;
}

// ---------------------------------------------------------------------- links

const _same = {
  'ble': 'bluetooth low energy',
  'flutter blue plus': 'bluetooth low energy',
  'flutter bloc': 'bloc',
  'sdui': 'server driven ui',
  'js': 'javascript',
  'ts': 'typescript',
};

String _plain(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}.+#]+|\.(?!\p{L})', unicode: true), ' ')
    .replaceAll(RegExp(r'(?<=[a-z]{3})s\b'), '')
    .trim();

typedef _Name = ({String name, bool whole});

List<_Name> _namesIn(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'\s+with\s.*$'), '')
    .split(RegExp(r'\s*[,/()]\s*|\s+and\s+'))
    .where((p) => p.isNotEmpty)
    .map((part) {
      final name = _plain(part);
      return (name: _same[name] ?? name, whole: part.contains('_'));
    })
    .toList();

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

/// Where a name stands in a text, as a word of its own. -1 when it does not.
int placeOf(String text, String name) {
  final m = RegExp(
    '(?<![\\p{L}\\p{N}])${RegExp.escape(name)}(?![\\p{L}\\p{N}])',
    unicode: true,
  ).firstMatch(text);
  return m?.start ?? -1;
}

bool isPackages(SkillGroup g) =>
    RegExp(r'packag|librar|pub\.dev', caseSensitive: false).hasMatch(g.name);

String storeLink(String store) => '/experience?store=${slug(store)}';

String mapLink(String label, String value) {
  if (!RegExp(r'locat|place|city', caseSensitive: false).hasMatch(label)) {
    return '';
  }
  final away = RegExp(
    r'remot|anywhere|worldwide|hybrid|on.?site',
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

String factLink(String label, String value) {
  final map = mapLink(label, value);
  if (map.isNotEmpty) return map;
  return label.toLowerCase().contains('experienc') ? '/experience' : '';
}

typedef Use = ({String key, WorkItem x, List<String> words});
typedef Only = ({String kind, String key, String name, List<String> entries});
typedef _Skill = ({String text, int at, int size});

class Links {
  Links(this.c) {
    for (var at = 0; at < c.skills.length; at++) {
      final items = c.skills[at].items;
      for (final text in items) {
        _skills.add((text: text, at: at, size: items.length));
      }
    }
    for (var i = 0; i < c.work.length; i++) {
      _uses[c.workKeys[i]] = {
        for (final word in c.work[i].stack)
          for (final s in _skillsLike(word).$1) s.text,
      };
    }
  }

  final SiteContent c;
  final List<_Skill> _skills = [];
  final Map<String, Set<String>> _uses = {};
  final Map<String, (List<_Skill>, int)> _like = {};

  (List<_Skill>, int) _skillsLike(String word) => _like.putIfAbsent(word, () {
    var best = 0;
    final hows = [for (final s in _skills) _alike(s.text, word)];
    for (final h in hows) {
      if (h > best) best = h;
    }
    return (
      [
        for (var i = 0; i < _skills.length; i++)
          if (best > 0 && hows[i] == best) _skills[i],
      ],
      best,
    );
  });

  List<String> usedIn(String text) => [
    for (final key in c.workKeys)
      if (_uses[key]?.contains(text) ?? false) key,
  ];

  static bool _sameName(String a, String b) =>
      _namesIn(a).any((x) => _namesIn(b).any((y) => x.name == y.name));

  /// The address of the entry with this name.
  String entry(String name) {
    final p = c.packages.indexWhere((x) => _sameName(x.name, name));
    if (p >= 0) return '/packages/${c.packageKeys[p]}';
    final at = c.work.indexWhere((x) => _sameName(x.name, name));
    return at < 0 ? '' : '/experience/${c.workKeys[at]}';
  }

  /// The group of skills that a word belongs to.
  String group(String word) {
    int named(int how) =>
        c.skills.indexWhere((g) => _alike(g.name, word) >= how);
    final (list, how) = _skillsLike(word);
    final sorted = [...list]..sort((a, b) => a.size - b.size);
    final first = sorted.isEmpty ? null : sorted.first;
    final int at;
    if (first != null && how == 2) {
      at = first.at;
    } else {
      at = [
        named(2),
        first?.at ?? -1,
        named(1),
      ].firstWhere((n) => n >= 0, orElse: () => -1);
    }
    return at < 0 ? '' : '/skills/${c.skillKeys[at]}';
  }

  /// The group of skills that a text is mostly about.
  String topic(String text) {
    final said = _plain(text).split(' ').map((w) => _same[w] ?? w).join(' ');
    int count(String t) =>
        _namesIn(t).where((n) => !n.whole && _holds(said, n.name)).length;
    var most = 0, at = -1;
    for (var i = 0; i < c.skills.length; i++) {
      final g = c.skills[i];
      final mark =
          count(g.name) * 2 + g.items.where((t) => count(t) > 0).length;
      if (mark > most) {
        most = mark;
        at = i;
      }
    }
    return at < 0 ? '' : '/skills/${c.skillKeys[at]}';
  }

  /// Where a point about the owner leads.
  String about(String text) {
    final named =
        <({int at, int size, String url})>[
            for (var i = 0; i < c.packages.length; i++)
              (
                at: placeOf(text, c.packages[i].name),
                size: c.packages[i].name.length,
                url: '/packages/${c.packageKeys[i]}',
              ),
            for (var i = 0; i < c.work.length; i++)
              (
                at: placeOf(text, c.work[i].name),
                size: c.work[i].name.length,
                url: '/experience/${c.workKeys[i]}',
              ),
          ].where((x) => x.at >= 0).toList()
          ..sort((a, b) => a.at != b.at ? a.at - b.at : b.size - a.size);
    if (named.isNotEmpty) return named.first.url;
    return RegExp(r'freelanc|contract', caseSensitive: false).hasMatch(text)
        ? '/contact'
        : topic(text);
  }

  String market(Market m) {
    if (m.url.isNotEmpty) return m.url;
    final there = c.work.where(
      (x) => x.markets.any((o) => slug(o.store) == slug(m.store)),
    );
    return there.length < 2 ? m.url : storeLink(m.store);
  }

  List<Use> usersOf(SkillGroup g) {
    final out = <Use>[];
    for (var i = 0; i < c.work.length; i++) {
      final words = c.work[i].stack
          .where((w) => _skillsLike(w).$1.any((s) => c.skills[s.at] == g))
          .toList();
      if (words.isNotEmpty) {
        out.add((key: c.workKeys[i], x: c.work[i], words: words));
      }
    }
    return out;
  }

  /// Where a skill leads, and in how many entries it was used.
  ({String url, int count}) skill(SkillGroup g, String text) {
    final own = entry(text);
    if (own.isNotEmpty) return (url: own, count: 0);
    final name = text
        .replaceAll(RegExp(r'\s*\(.*?\)'), '')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_');
    if (isPackages(g) && RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name)) {
      return (url: 'https://pub.dev/packages/$name', count: 0);
    }
    final count = usedIn(text).length;
    return (
      url: count > 0 ? '/experience?with=${slug(text)}' : '',
      count: count,
    );
  }

  /// Names that a text can mention, the longest first.
  late final List<({String name, String url})> names =
      [
          for (var i = 0; i < c.packages.length; i++)
            (name: c.packages[i].name, url: '/packages/${c.packageKeys[i]}'),
          for (var i = 0; i < c.work.length; i++)
            (name: c.work[i].name, url: '/experience/${c.workKeys[i]}'),
          for (final l in c.contact.links) (name: l.label, url: l.url),
        ].where((n) => n.name.length > 2).toList()
        ..sort((a, b) => b.name.length - a.name.length);

  /// The part of Work that "store=google-play" or "with=bloc" asks for.
  Only? only(String ask) {
    final q = Uri.splitQueryString(ask);
    final store = q['store'];
    final skill = q['with'];
    if (store != null) {
      final at = [
        for (var i = 0; i < c.work.length; i++)
          if (c.work[i].markets.any((m) => slug(m.store) == store))
            c.workKeys[i],
      ];
      if (at.isEmpty) return null;
      final name = c.work
          .expand((x) => x.markets)
          .firstWhere((m) => slug(m.store) == store)
          .store;
      return (kind: 'store', key: store, name: name, entries: at);
    }
    final match = _skills.where((s) => slug(s.text) == skill);
    if (match.isEmpty) return null;
    final at = usedIn(match.first.text);
    return at.isEmpty
        ? null
        : (kind: 'with', key: skill!, name: match.first.text, entries: at);
  }
}

// -------------------------------------------------------------------- titles

/// What the owner chose for the pages of the site, which the content of this
/// copy does not carry.
const Map<String, String> _chosen = {
  'about': 'Freelance Flutter Developer & AI-Agent Engineer',
  'skills': 'Flutter, Dart, iOS, MCP and AI-agent skills',
  'experience': 'Flutter Portfolio: Fintech, AI, VPN & IoT Apps',
  'packages': 'Flutter & Dart Packages on pub.dev',
  'contact': 'Hire a Remote Flutter & AI-Agent Developer',
};

/// `pageOf`: what the tab says is open.
String titleOf(SiteContent c, String section, String? item) {
  final name = c.profile.name, role = c.profile.role;
  final role2 = c.profile.role2;
  final home = role2.isEmpty ? '$name, $role' : '$name, $role and $role2';
  final chosen = _chosen[section];
  if (chosen == null) return home;
  String by(String what, [String? job]) {
    final long = '$what | $name, ${job ?? role}';
    return long.length <= 60 ? long : '$what | $name';
  }

  String named(String what) =>
      what.contains(name) || what.length + name.length + 3 > 64
      ? what
      : '$what | $name';
  if (item != null) {
    if (section == 'skills') {
      final at = c.skillKeys.indexOf(item);
      if (at >= 0) {
        final g = c.skills[at];
        var words = '';
        for (final w in g.items) {
          final next = words.isEmpty ? w : '$words, $w';
          if (words.isNotEmpty &&
              words.length + w.length + 2 > 55 - g.name.length - name.length) {
            continue;
          }
          words = next;
        }
        return words.isEmpty ? by(g.name) : '${g.name}: $words | $name';
      }
    }
    if (section == 'packages') {
      final at = c.packageKeys.indexOf(item);
      if (at >= 0) {
        final p = c.packages[at];
        return p.what.isEmpty
            ? by('${p.name}, Flutter package')
            : named('${p.name}: ${p.what}');
      }
    }
    if (section == 'experience') {
      final at = c.workKeys.indexOf(item);
      if (at >= 0) {
        final x = c.work[at];
        if (x.what.isNotEmpty) return named('${x.name}: ${x.what}');
        return x.isProject
            ? by('${x.name}, open source')
            : by(x.name, x.role.isEmpty ? role : x.role);
      }
    }
  }
  return named(chosen);
}
