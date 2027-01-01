import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'nav.dart';
import 'shell_state.dart';

/// How far a page is scrolled, from 0 at the top to 1 where the bars have changed.
double _under(ScrollController? c) => c == null || !c.hasClients
    ? 0
    : (c.positions.last.pixels / Measure.barScroll).clamp(0.0, 1.0);

/// The floating bar at the top. It changes with the scroll position, not in two states: it
/// gets lower and frosts over, and the title of the page comes into it.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.info, required this.onSearch});

  final PageInfo info;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final SiteRouting routing = SiteNav.of(context);
    final Brightness page = Theme.of(context).brightness;
    return ListenableBuilder(
      listenable: info.controller ?? const AlwaysStoppedAnimation<double>(0),
      builder: (BuildContext context, _) {
        final double t = _under(info.controller);
        final AppleThemeData theme = AppleTheme.of(context);
        // Wide enough at rest for the buttons it has.
        final double rest = info.deep ? 148 : 100;
        final Color ink = theme.colors.label;
        Widget round(IconData icon, String label, VoidCallback onPressed) =>
            GlassPressable(
              onPressed: onPressed,
              semanticsLabel: label,
              minSize: 40,
              child: Icon(icon, size: 20, color: ink),
            );
        return SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              screen.phone ? Gap.s : Gap.m,
              Gap.xs,
              screen.phone ? Gap.s : Gap.m,
              0,
            ),
            child: Align(
              // Beside the sidebar it is a small capsule at the top of a page, and grows
              // into a bar as content comes under it.
              alignment: screen.wide ? Alignment.topRight : Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: screen.wide
                      ? rest +
                            (Measure.content - rest) * Motion.ease.transform(t)
                      : Measure.content,
                ),
                child: GlassNavigationBar(
                  height: 52 - 8 * t,
                  borderRadius: Round.pill,
                  padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                  // At rest over the bare page it is clear; with content under it, it
                  // darkens as far as its title needs.
                  spec: theme.glass.copyWith(
                    blurSigma: 4 + 8 * t,
                    tint: page == Brightness.dark
                        ? -0.1 - 0.46 * t
                        : 0.5 + 0.2 * t,
                  ),
                  leading: info.deep
                      ? round(
                          Icons.arrow_back_ios_new_rounded,
                          'Back',
                          routing.back,
                        )
                      : Center(
                          widthFactor: 1,
                          child: Padding(
                            padding: const EdgeInsets.only(left: Gap.s),
                            child: Text(
                              screen.wide ? '' : 'Liquid Glass',
                              style: type(15, weight: 700, color: ink),
                            ),
                          ),
                        ),
                  title: ExcludeSemantics(
                    excluding: t < 0.5,
                    child: Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 6 * (1 - t)),
                        child: Text(
                          screen.phone && !info.deep ? '' : info.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (screen.phone && info.deep)
                        const SizedBox.shrink()
                      else ...<Widget>[
                        if (!screen.phone && !screen.wide)
                          round(Icons.search_rounded, 'Search', onSearch),
                        round(
                          Icons.code_rounded,
                          'Source on GitHub',
                          () => openLink(repository),
                        ),
                      ],
                      round(
                        page == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        page == Brightness.dark
                            ? 'Light appearance'
                            : 'Dark appearance',
                        routing.toggleTheme,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

const List<(String, String, IconData, IconData)> _tabs =
    <(String, String, IconData, IconData)>[
      ('/', 'Home', Icons.home_outlined, Icons.home_rounded),
      ('/components', 'Catalog', Icons.widgets_outlined, Icons.widgets),
      (
        '/examples',
        'Examples',
        Icons.phone_iphone_rounded,
        Icons.phone_iphone_rounded,
      ),
      ('/playground', 'Playground', Icons.tune_rounded, Icons.tune_rounded),
    ];

/// The floating tab bar of phones and tablets. It shrinks as far as the page is scrolled
/// down, and comes back as far as it is scrolled up.
class SiteTabBar extends StatefulWidget {
  const SiteTabBar({
    super.key,
    required this.path,
    required this.info,
    required this.onSearch,
  });

  final String path;
  final PageInfo info;
  final VoidCallback onSearch;

  @override
  State<SiteTabBar> createState() => _SiteTabBarState();
}

class _SiteTabBarState extends State<SiteTabBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _small;
  ScrollController? _controller;
  ScrollPosition? _position;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    _small = AnimationController.unbounded(vsync: this);
    _follow();
  }

  @override
  void didUpdateWidget(SiteTabBar old) {
    super.didUpdateWidget(old);
    if (old.info.controller != widget.info.controller) {
      _follow();
      _settle(0);
    }
  }

  void _follow() {
    _controller?.removeListener(_scrolled);
    _position?.isScrollingNotifier.removeListener(_ended);
    _position = null;
    _controller = widget.info.controller?..addListener(_scrolled);
    _last = 0;
    if (_controller?.hasClients ?? false) _attach();
  }

  void _attach() {
    final ScrollPosition p = _controller!.positions.last;
    if (p == _position) return;
    _position?.isScrollingNotifier.removeListener(_ended);
    _position = p..isScrollingNotifier.addListener(_ended);
    _last = p.pixels;
  }

  void _scrolled() {
    _attach();
    final double now = _position!.pixels;
    final double by = now - _last;
    _last = now;
    _small
      ..stop()
      ..value = now <= 0
          ? 0
          : (_small.value + by / Measure.barScroll).clamp(0.0, 1.0);
  }

  void _ended() {
    if (!(_position?.isScrollingNotifier.value ?? true)) {
      _settle(_small.value > 0.5 ? 1 : 0);
    }
  }

  void _settle(double to) {
    if (!mounted) return;
    if (Motion.calm(context)) {
      _small.value = to;
    } else {
      _small.animateWith(Motion.standard.run(_small.value, to));
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_scrolled);
    _position?.isScrollingNotifier.removeListener(_ended);
    _small.dispose();
    super.dispose();
  }

  int get _index {
    for (int i = _tabs.length - 1; i > 0; i--) {
      if (widget.path.startsWith(_tabs[i].$1)) return i;
    }
    // A component belongs to the components.
    return widget.path == '/' ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final SiteRouting routing = SiteNav.of(context);
    final int index = _index;
    return AnimatedBuilder(
      animation: _small,
      builder: (BuildContext context, _) => GlassTabBar(
        maxWidth: math.min(440, MediaQuery.sizeOf(context).width - 94),
        items: <GlassTabItem>[
          for (final (_, String label, IconData icon, IconData on) in _tabs)
            GlassTabItem(label: label, icon: Icon(icon), activeIcon: Icon(on)),
        ],
        currentIndex: index,
        minimizeProgress: _small.value.clamp(0.0, 1.0),
        onTap: (int i) {
          if (_small.value > 0.5 && i == index) {
            _settle(0);
          } else {
            routing.go(_tabs[i].$1);
          }
        },
        searchIcon: const Icon(Icons.search_rounded),
        onSearchTap: widget.onSearch,
      ),
    );
  }
}
