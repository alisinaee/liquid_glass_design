// Where the visitor is: the scene, the open entry, the filter of Work, the part
// of About, and the history. Also the browser addresses, with the # strategy.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'browser_back_stub.dart'
    if (dart.library.js_interop) 'browser_back_web.dart';

/// The places of the site. Their names are the strings the site uses.
enum SiteScene {
  home,
  menu,
  simple,
  about,
  skills,
  experience,
  packages,
  contact;

  static const sections = [about, skills, experience, packages, contact];
  bool get isSection => sections.contains(this);
  bool get isList => this == skills || this == experience || this == packages;
}

@immutable
class SiteRoute {
  const SiteRoute(this.scene, {this.item, this.only = ''});

  /// Reads "/skills/mobile" or "/experience?with=bloc".
  factory SiteRoute.parse(Uri uri) {
    final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return const SiteRoute(SiteScene.home);
    final name = parts.first == 'projects' ? 'experience' : parts.first;
    final scene = SiteScene.values.asNameMap()[name];
    if (scene == null || scene == SiteScene.menu) {
      return const SiteRoute(SiteScene.home);
    }
    final item = parts.length > 1 ? parts[1] : null;
    var only = '';
    if (scene == SiteScene.experience) {
      for (final key in ['store', 'with']) {
        final v = uri.queryParameters[key];
        if (v != null) only = '$key=${Uri.encodeQueryComponent(v)}';
      }
    }
    return SiteRoute(scene, item: item, only: only);
  }

  final SiteScene scene;
  final String? item;

  /// The part of Work that a link asks for: "store=google-play".
  final String only;

  Uri get uri {
    if (scene == SiteScene.home || scene == SiteScene.menu) {
      return Uri(path: '/');
    }
    return Uri(
      path: '/${scene.name}${item == null ? '' : '/$item'}',
      query: only.isEmpty ? null : only,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SiteRoute &&
      other.scene == scene &&
      other.item == item &&
      other.only == only;

  @override
  int get hashCode => Object.hash(scene, item, only);
}

/// How the last change goes into the history of the browser.
enum HistoryStep { push, replace }

class SiteController extends ChangeNotifier {
  SiteController({SiteRoute? initial, Future<bool> Function(Uri)? launch})
    : _route = initial ?? const SiteRoute(SiteScene.home),
      launch = launch ?? _launch;

  // A mail or a call is started in this tab, as a plain link does.
  static Future<bool> _launch(Uri uri) => launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: uri.scheme == 'mailto' || uri.scheme == 'tel'
        ? '_self'
        : null,
  );

  /// Opens a link that leads away from the site.
  final Future<bool> Function(Uri) launch;

  SiteRoute _route;
  final List<SiteRoute> _history = [];
  HistoryStep step = HistoryStep.replace;
  String _filter = 'all';

  SiteRoute get route => _route;
  SiteScene get scene => _route.scene;
  String? get item => _route.item;

  /// 'all', 'experience', 'project', or what a link asks for.
  String get filter => _route.only.isNotEmpty ? _route.only : _filter;

  /// The part of the second box of About that is open.
  int get part => _part;
  int _part = 0;

  /// The last change only took the menu away from a place: its boxes then
  /// come sooner.
  bool get fromMenu => _fromMenu;
  bool _fromMenu = false;

  /// The place that leads back from here, if this one was opened by a link.
  SiteRoute? get previous => _history.isEmpty ? null : _history.last;

  void _push(SiteRoute next) {
    if (next == _route) return;
    _history.add(_route);
    _route = next;
    step = HistoryStep.push;
    notifyListeners();
  }

  void _replace(SiteRoute next) {
    _route = next;
    step = HistoryStep.replace;
    notifyListeners();
  }

  void open(SiteScene scene, {String? item, String only = ''}) {
    final next = SiteRoute(scene, item: item, only: only);
    _fromMenu = false;
    // The menu is replaced by what is chosen in it.
    if (_route.scene == SiteScene.menu) return _replace(next);
    _push(next);
  }

  /// Follows an address of the site, or a link that leads away.
  void follow(String url) {
    if (url.startsWith('/')) {
      final r = SiteRoute.parse(Uri.parse(url));
      open(r.scene, item: r.item, only: r.only);
    } else if (url.isNotEmpty) {
      launch(Uri.parse(url));
    }
  }

  void goHome() => open(SiteScene.home);

  /// The PDF button of the bar saves the file, where the browser can.
  Future<void> save(String url) async {
    if (!await browserDownload(url)) follow(url);
  }

  void toggleMenu() {
    if (scene != SiteScene.menu) return _push(const SiteRoute(SiteScene.menu));
    closeMenu();
  }

  void closeMenu() {
    if (scene != SiteScene.menu) return;
    back();
  }

  /// The switch of the simple mode. It opens at the same part.
  void toggleSimple() {
    if (scene != SiteScene.simple) {
      return open(SiteScene.simple, item: scene.isSection ? scene.name : null);
    }
    final from = previous?.scene ?? SiteScene.home;
    final part = item;
    if (from.name == (part ?? 'home')) return back();
    final section = SiteScene.values.asNameMap()[part];
    open(section != null && section.isSection ? section : SiteScene.home);
  }

  /// One step back, as the browser would do it.
  void back() {
    _fromMenu = scene == SiteScene.menu;
    if (_history.isNotEmpty && browserBack()) return;
    _replaceBack(
      _history.isEmpty
          ? SiteRoute(scene.isSection ? scene : SiteScene.home)
          : _history.removeLast(),
    );
  }

  void _replaceBack(SiteRoute next) {
    _route = next == _route ? const SiteRoute(SiteScene.home) : next;
    step = HistoryStep.replace;
    notifyListeners();
  }

  /// Opens an entry of a list. Wide, it only changes what is shown; on a
  /// phone the entry is a page of its own.
  void select(String key, {required bool wide}) {
    if (key == item) return;
    final next = SiteRoute(scene, item: key, only: _route.only);
    wide ? _replace(next) : _push(next);
  }

  /// The button above an entry on a phone.
  void leaveItem() {
    if (_history.isNotEmpty) return back();
    _replace(SiteRoute(scene, only: _route.only));
  }

  void setFilter(String wanted, {String? keep}) {
    _filter = wanted;
    _replace(SiteRoute(scene, item: keep ?? item));
  }

  void setPart(int next) {
    _part = next;
    notifyListeners();
  }

  void setSimplePart(String? id) =>
      _replace(SiteRoute(SiteScene.simple, item: id));

  /// The Escape key.
  void escape({required bool wide}) {
    switch (scene) {
      case SiteScene.menu:
        closeMenu();
      case SiteScene.simple:
        toggleSimple();
      case SiteScene.home:
        break;
      default:
        !wide && item != null && scene.isList ? leaveItem() : goHome();
    }
  }

  /// An address came from the browser: typed, or with back or forward.
  void restore(Uri uri) {
    final next = SiteRoute.parse(uri);
    step = HistoryStep.replace;
    if (next == _route) return;
    _fromMenu = scene == SiteScene.menu;
    if (_history.isNotEmpty && _history.last.uri == next.uri) {
      _history.removeLast();
    } else if (_route.scene != SiteScene.menu || next.uri != _route.uri) {
      _history.add(_route);
    }
    _route = next;
    notifyListeners();
  }
}

// ------------------------------------------------------------------- router

class SiteRouteParser extends RouteInformationParser<Uri> {
  const SiteRouteParser();

  @override
  Future<Uri> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(routeInformation.uri);

  @override
  RouteInformation restoreRouteInformation(Uri configuration) =>
      RouteInformation(uri: configuration);
}

class SiteRouterDelegate extends RouterDelegate<Uri>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Uri> {
  SiteRouterDelegate(this.controller, this.builder) {
    controller.addListener(notifyListeners);
  }

  final SiteController controller;
  final WidgetBuilder builder;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Uri get currentConfiguration => controller.scene == SiteScene.menu
      // The menu has no address of its own: it lies over the page.
      ? (controller.previous?.uri ?? Uri(path: '/'))
      : controller.route.uri;

  @override
  Future<void> setNewRoutePath(Uri configuration) {
    controller.restore(configuration);
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() async {
    if (controller.previous == null) return false;
    controller.back();
    return true;
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [_SitePage(builder)],
    onDidRemovePage: (_) {},
  );

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    super.dispose();
  }
}

class _SitePage extends Page<void> {
  const _SitePage(this.builder) : super(key: const ValueKey('site'));
  final WidgetBuilder builder;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    pageBuilder: (context, a, b) => Builder(
      builder: (context) =>
          (ModalRoute.of(context)!.settings as _SitePage).builder(context),
    ),
  );
}

/// Pushes or replaces, as the controller says.
class _SiteAddresses extends PlatformRouteInformationProvider {
  _SiteAddresses(this.controller, {required super.initialRouteInformation});
  final SiteController controller;

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    super.routerReportsNewRouteInformation(
      routeInformation,
      type: controller.step == HistoryStep.push
          ? RouteInformationReportingType.navigate
          : RouteInformationReportingType.neglect,
    );
  }
}

/// For `MaterialApp.router(routerConfig: ...)`.
RouterConfig<Uri> siteRouter(SiteController controller, WidgetBuilder home) {
  final start = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  return RouterConfig<Uri>(
    routeInformationProvider: _SiteAddresses(
      controller,
      initialRouteInformation: RouteInformation(uri: Uri.parse(start)),
    ),
    routeInformationParser: const SiteRouteParser(),
    routerDelegate: SiteRouterDelegate(controller, home),
    backButtonDispatcher: RootBackButtonDispatcher(),
  );
}
