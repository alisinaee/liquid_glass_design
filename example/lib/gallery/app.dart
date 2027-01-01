import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'catalog/registry.dart';
import 'design/scroll.dart';
import 'design/tokens.dart';
import 'design/warmup.dart';
import 'pages/component.dart';
import 'pages/components.dart';
import 'pages/examples.dart';
import 'pages/home.dart';
import 'pages/playground.dart';
import 'pages/shot.dart';
import 'shell/nav.dart';
import 'shell/search.dart';
import 'shell/shell.dart';
import 'shell/shell_state.dart';

/// The catalog of the kit.
///
/// `/` is the start page, `/components` every component, `/button` one of them, `/examples`
/// and `/playground` what their names say, and `/shot/button?theme=dark` one component alone
/// on its background, which is what the pictures of the README are taken from.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.initialRoute});

  /// Where to start; the address of the browser without it.
  final String? initialRoute;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late final _SiteRouter _router = _SiteRouter(
    onTheme: (ThemeMode mode) => setState(() => _mode = mode),
    theme: () => _mode,
  );
  late final PlatformRouteInformationProvider _routes =
      PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri.parse(
            widget.initialRoute ??
                WidgetsBinding.instance.platformDispatcher.defaultRouteName,
          ),
        ),
      );

  // Glass shows best in the dark. `?theme=light` in an address asks for the other.
  late ThemeMode _mode = _themeOf(_routes.value.uri) ?? ThemeMode.dark;

  @override
  void dispose() {
    _router.dispose();
    _routes.dispose();
    super.dispose();
  }

  static ThemeData _theme(Brightness brightness) {
    final Shade shade = brightness == Brightness.dark ? Shade.night : Shade.day;
    return ThemeData(
      brightness: brightness,
      fontFamily: textFamily,
      scaffoldBackgroundColor: shade.page,
      colorScheme: ColorScheme.fromSeed(
        seedColor: shade.accent,
        brightness: brightness,
        primary: shade.accent,
        surface: shade.page,
        onSurface: shade.ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Liquid Glass Design',
    debugShowCheckedModeBanner: false,
    themeMode: _mode,
    themeAnimationDuration: Motion.base,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    scrollBehavior: const SiteScrollBehavior(),
    routerDelegate: _router,
    routeInformationParser: const _Parser(),
    routeInformationProvider: _routes,
    backButtonDispatcher: RootBackButtonDispatcher(),
    builder: (BuildContext context, Widget? child) => AppleTheme(
      data: overlayTheme(Theme.of(context).brightness),
      child: WarmUp(child: child!),
    ),
  );
}

ThemeMode? _themeOf(Uri uri) =>
    ThemeMode.values.asNameMap()[uri.queryParameters['theme']];

class _Parser extends RouteInformationParser<Uri> {
  const _Parser();

  @override
  Future<Uri> parseRouteInformation(RouteInformation information) =>
      SynchronousFuture<Uri>(information.uri);

  @override
  RouteInformation restoreRouteInformation(Uri configuration) =>
      RouteInformation(uri: configuration);
}

String _slugOf(Uri uri) =>
    uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;

class _SiteRouter extends RouterDelegate<Uri>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Uri>
    implements SiteRouting {
  _SiteRouter({required this.onTheme, required this.theme});

  final ValueChanged<ThemeMode> onTheme;
  final ThemeMode Function() theme;

  final ShellState _shell = ShellState();
  final GlobalKey<NavigatorState> _pages = GlobalKey<NavigatorState>();
  final HeroController _heroes = MaterialApp.createMaterialHeroController();
  List<Uri> _stack = <Uri>[Uri.parse('/')];

  /// Of the dialogs, sheets and toasts, which lie above the bars.
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Uri get location => _stack.last;

  @override
  Uri get currentConfiguration => _stack.last;

  bool get _bare => _slugOf(location) == 'shot';

  // The pages below [to]: its way back.
  List<Uri> _stackFor(Uri to) {
    final Uri home = Uri.parse('/');
    final String slug = _slugOf(to);
    // Going back to a page that is below keeps it, with its scroll position.
    final int at = _stack.indexWhere((Uri u) => u.path == to.path);
    if (at >= 0) return <Uri>[..._stack.take(at), to];
    if (slug == 'shot' || to.pathSegments.isEmpty) return <Uri>[to];
    final Uri catalog = Uri.parse('/components');
    return <Uri>[
      home,
      if (componentOf(slug) != null &&
          _stack.any((Uri u) => u.path == '/components'))
        catalog,
      if (slug == 'examples' && to.pathSegments.length > 1)
        Uri.parse('/examples'),
      to,
    ];
  }

  void _open(Uri to) {
    // Also asked for while the first page is built, so it waits until that is done.
    final ThemeMode? asked = _themeOf(to);
    if (asked != null && asked != theme()) {
      scheduleMicrotask(() => onTheme(asked));
    }
    _stack = _stackFor(to);
    _shell.section.value = null;
    notifyListeners();
  }

  @override
  Future<void> setInitialRoutePath(Uri configuration) {
    _open(configuration);
    return SynchronousFuture<void>(null);
  }

  @override
  Future<void> setNewRoutePath(Uri configuration) =>
      setInitialRoutePath(configuration);

  @override
  void go(String address) {
    final Uri to = Uri.parse(address);
    if (to == location) return;
    // Sheets and dialogs do not stay over another page.
    navigatorKey.currentState?.popUntil((Route<void> r) => r.isFirst);
    _open(to);
  }

  @override
  void replace(BuildContext context, String address) {
    Router.neglect(context, () {
      _stack = <Uri>[..._stack.take(_stack.length - 1), Uri.parse(address)];
      notifyListeners();
    });
  }

  @override
  void back() {
    if (_stack.length > 1) {
      _stack = _stack.sublist(0, _stack.length - 1);
      notifyListeners();
    } else {
      go('/');
    }
  }

  @override
  void toggleTheme() {
    final BuildContext? context = _pages.currentContext;
    if (context == null) return;
    onTheme(
      Theme.of(context).brightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }

  @override
  Future<bool> popRoute() {
    // First what lies on the page, then the page.
    final NavigatorState? above = navigatorKey.currentState;
    if (above != null && above.canPop()) {
      above.pop();
      return SynchronousFuture<bool>(true);
    }
    if (_stack.length > 1) {
      back();
      return SynchronousFuture<bool>(true);
    }
    return SynchronousFuture<bool>(false);
  }

  static Widget _screen(Uri uri) {
    final List<String> parts = uri.pathSegments
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return const HomePage();
    switch (parts.first) {
      case 'components':
        return const ComponentsPage();
      case 'examples':
        return parts.length > 1 ? ExamplePage(parts[1]) : const ExamplesPage();
      case 'playground':
        return const PlaygroundPage();
      case 'shot' when parts.length == 2:
        if (parts[1] == 'hero') return const HeroShot();
        if (componentOf(parts[1]) case final Component c) return ShotPage(c);
    }
    if (parts.length == 1) {
      if (componentOf(parts.first) case final Component c) {
        return ComponentPage(c);
      }
    }
    return const HomePage();
  }

  @override
  Widget build(BuildContext context) {
    final Widget pages = HeroControllerScope(
      controller: _heroes,
      child: Navigator(
        key: _pages,
        pages: <Page<void>>[
          for (final Uri uri in _stack)
            _Page(
              key: ValueKey<String>(uri.path),
              name: uri.path,
              child: _screen(uri),
            ),
        ],
        onDidRemovePage: (Page<Object?> page) {
          final int at = _stack.indexWhere((Uri u) => u.path == page.name);
          if (at > 0) {
            _stack = _stack.sublist(0, at);
            notifyListeners();
          }
        },
      ),
    );
    return SiteNav(
      routing: this,
      child: ShellScope(
        state: _shell,
        child: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _search,
            const SingleActivator(LogicalKeyboardKey.keyK, control: true):
                _search,
            const SingleActivator(LogicalKeyboardKey.escape): () {
              if (_stack.length > 1) back();
            },
          },
          child: Navigator(
            key: navigatorKey,
            reportsRouteUpdateToEngine: false,
            pages: <Page<void>>[
              MaterialPage<void>(
                child: Material(
                  type: MaterialType.transparency,
                  child: _bare
                      ? pages
                      : Shell(
                          state: _shell,
                          path: location.path.isEmpty ? '/' : location.path,
                          child: pages,
                        ),
                ),
              ),
            ],
            onDidRemovePage: (_) {},
          ),
        ),
      ),
    );
  }

  void _search() {
    final BuildContext? context = _pages.currentContext;
    if (context != null && !_bare) showSiteSearch(context, this);
  }

  @override
  void dispose() {
    _shell.dispose();
    super.dispose();
  }
}

/// A page that fades through: the old one leaves quickly, the new one rises a little. A
/// stage that both have grows from one into the other.
class _Page extends Page<void> {
  const _Page({required super.key, required super.name, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    transitionDuration: Motion.of(context, Motion.page),
    reverseTransitionDuration: Motion.of(context, Motion.page),
    pageBuilder: (BuildContext context, _, _) =>
        (ModalRoute.of(context)!.settings as _Page).child,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> cover,
          Widget child,
        ) {
          return FadeTransition(
            opacity: cover.drive(
              Tween<double>(
                begin: 1,
                end: 0,
              ).chain(CurveTween(curve: const Interval(0, 0.3))),
            ),
            child: FadeTransition(
              opacity: enter.drive(
                CurveTween(curve: const Interval(0.2, 0.75)),
              ),
              child: SlideTransition(
                position: enter.drive(
                  Tween<Offset>(
                    begin: const Offset(0, 0.015),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Motion.move)),
                ),
                child: child,
              ),
            ),
          );
        },
  );
}
