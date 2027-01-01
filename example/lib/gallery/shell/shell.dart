/// The frame around every page: the quiet background, the sidebar and the floating bars.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'bars.dart';
import 'nav.dart';
import 'search.dart';
import 'shell_backdrop.dart';
import 'shell_state.dart';
import 'sidebar.dart';

/// The look of the shell's glass.
AppleThemeData shellTheme(Brightness page) {
  final bool dark = page == Brightness.dark;
  final AppleThemeData base = dark
      ? AppleThemeData.dark()
      : AppleThemeData.light();
  return base.copyWith(
    glass: base.glass.copyWith(
      blurSigma: 4,
      rimBlurSigma: 0.6,
      edgeWidth: 70,
      edgeBend: 150,
      tint: dark ? -0.1 : 0.5,
      rimStrength: dark ? 0.55 : 0.8,
      shadowOpacity: dark ? 0.35 : 0.12,
    ),
  );
}

/// The look of what opens over a page, such as sheets and toasts: frosted, so that its
/// text can be read on whatever lies under it.
AppleThemeData overlayTheme(Brightness page) {
  final bool dark = page == Brightness.dark;
  final AppleThemeData base = shellTheme(page);
  return base.copyWith(
    glass: base.glass.copyWith(
      blurSigma: 24,
      rimBlurSigma: 3,
      tint: dark ? -0.62 : 0.74,
    ),
  );
}

/// Where the content begins at the left.
double shellLeft(Screen screen) => screen.wide ? Measure.sidebar + Gap.m : 0;

class Shell extends StatelessWidget {
  const Shell({
    super.key,
    required this.state,
    required this.path,
    required this.child,
  });

  final ShellState state;
  final String path;

  /// The pages.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final SiteRouting routing = SiteNav.of(context);
    void search() => showSiteSearch(context, routing);
    final double left = shellLeft(screen);
    // The pages get the room beside the sidebar, and take it for the screen.
    final MediaQueryData media = MediaQuery.of(context);
    // An example app has no bars above it: on a phone it fills the screen and brings its
    // own way back, and on a wide one a bar's glass would take a picture of the whole app
    // in every frame.
    final bool app = path.startsWith('/examples/');

    // Below: the quiet background, and on it the sidebar and the pages. Its glass sees the
    // background.
    final Widget below = GlassScene(
      // The studio covers nearly all of it, and its own glass wants the frames.
      background: TickerMode(
        enabled: path != '/playground',
        child: const ShellBackdrop(),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(left: left, child: child),
          if (screen.wide)
            Positioned(
              left: Gap.xs,
              top: Gap.xs,
              bottom: Gap.xs,
              width: Measure.sidebar,
              child: ListenableBuilder(
                listenable: state.section,
                builder: (BuildContext context, _) => SiteSidebar(
                  path: path,
                  section: state.section.value,
                  onSearch: search,
                ),
              ),
            ),
        ],
      ),
    );

    // Above: the bars. Their glass sees all that is below, so that the content scrolls
    // under them.
    return AppleTheme(
      data: shellTheme(Theme.of(context).brightness),
      child: DefaultTextStyle(
        style: type(15, color: Shade.of(context).ink),
        child: GlassScene(
          background: below,
          child: ValueListenableBuilder<PageInfo>(
            valueListenable: state.page,
            builder: (BuildContext context, PageInfo info, _) => Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (!app)
                  Positioned(
                    left: left,
                    right: 0,
                    top: 0,
                    child: TopBar(info: info, onSearch: search),
                  ),
                if (!screen.wide && !app)
                  Positioned(
                    left: Gap.s,
                    right: Gap.s,
                    bottom: media.padding.bottom + Gap.s,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      // At the left, clear of the Copy of a code block.
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (info.action != null) ...<Widget>[
                          info.action!,
                          const SizedBox(height: Gap.s),
                        ],
                        Center(
                          heightFactor: 1,
                          child: SiteTabBar(
                            path: path,
                            info: info,
                            onSearch: search,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
