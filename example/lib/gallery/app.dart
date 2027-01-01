import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'backdrop.dart';
import 'catalog.dart';
import 'entry.dart';
import 'pages/component.dart';
import 'pages/home.dart';
import 'pages/shot.dart';

/// The gallery of the kit.
///
/// `/` lists the components, `/button` shows one, and `/shot/button?theme=dark` shows it alone
/// on the background, which is what the pictures of the README are taken from.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.initialRoute});

  /// Where to start; the address of the browser without it.
  final String? initialRoute;

  /// Goes from light to dark and back.
  static void toggleTheme(BuildContext context) {
    final _GalleryAppState app = context
        .findAncestorStateOfType<_GalleryAppState>()!;
    app._set(
      Theme.of(context).brightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  // Glass shows best in the dark. `?theme=light` in an address asks for the other.
  ThemeMode _mode = ThemeMode.dark;

  void _set(ThemeMode mode) => setState(() => _mode = mode);

  static Entry? _entry(String slug) {
    for (final Entry e in catalog) {
      if (e.slug == slug) return e;
    }
    return null;
  }

  Route<void> _route(RouteSettings settings) {
    final Uri uri = Uri.parse(settings.name ?? '/');
    final List<String> parts = uri.pathSegments
        .where((String p) => p.isNotEmpty)
        .toList();
    final String? theme = uri.queryParameters['theme'];
    final ThemeMode? asked = ThemeMode.values.asNameMap()[theme];
    if (asked != null) _mode = asked;
    Widget page = const HomePage();
    if (parts.length == 2 && parts.first == 'shot') {
      if (parts[1] == 'hero') {
        page = const HeroShot();
      } else if (_entry(parts[1]) case final Entry entry) {
        page = ShotPage(entry);
      }
    } else if (parts.length == 1) {
      if (_entry(parts.first) case final Entry entry) {
        page = ComponentPage(entry);
      }
    }
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) =>
          Material(type: MaterialType.transparency, child: page),
      // One page fades out before the next one fades in: they have no ground of their own.
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> a,
            Animation<double> b,
            child,
          ) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            return FadeTransition(
              opacity: b.drive(
                Tween<double>(
                  begin: 1,
                  end: 0,
                ).chain(CurveTween(curve: const Interval(0, 0.45))),
              ),
              child: FadeTransition(
                opacity: a.drive(CurveTween(curve: const Interval(0.45, 1))),
                child: child,
              ),
            );
          },
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Liquid Glass Design',
    debugShowCheckedModeBanner: false,
    themeMode: _mode,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    initialRoute: widget.initialRoute,
    onGenerateRoute: _route,
    // A deep link opens with the start page below it, so that there is a way back.
    onGenerateInitialRoutes: (String name) => <Route<void>>[
      if (name != '/' && !name.startsWith('/shot/'))
        _route(const RouteSettings(name: '/')),
      _route(RouteSettings(name: name)),
    ],
    builder: (BuildContext context, Widget? child) => AppleTheme(
      data: Theme.of(context).brightness == Brightness.dark
          ? AppleThemeData.dark()
          : AppleThemeData.light(),
      child: GlassScene(background: const Backdrop(), child: child!),
    ),
  );

  static ThemeData _theme(Brightness brightness) {
    final AppleColorScheme colors = brightness == Brightness.dark
        ? AppleColorScheme.dark
        : AppleColorScheme.light;
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.sky.plate,
        brightness: brightness,
        primary: colors.sky.line,
        onSurface: colors.label,
        onSurfaceVariant: colors.label,
      ),
    );
  }
}
