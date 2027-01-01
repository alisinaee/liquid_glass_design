/// The example apps. Each gets its own folder and page; see the README of the catalog.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';
import 'page.dart';

/// One example app.
class ExampleApp {
  const ExampleApp(
    this.slug,
    this.name,
    this.summary,
    this.icon,
    this.wallpaper,
  );

  final String slug;
  final String name;
  final String summary;
  final IconData icon;
  final String wallpaper;
}

const List<ExampleApp> exampleApps = <ExampleApp>[
  ExampleApp(
    'music',
    'Music player',
    'A mini player that grows into Now Playing.',
    Icons.graphic_eq_rounded,
    'orbits',
  ),
  ExampleApp(
    'control-centre',
    'Control centre',
    'Tiles and sliders that stretch like rubber.',
    Icons.tune_rounded,
    'ribbon',
  ),
  ExampleApp(
    'maps',
    'Maps',
    'Streets bend through the route capsule.',
    Icons.near_me_rounded,
    'grid',
  ),
  ExampleApp(
    'photos',
    'Photos',
    'A toolbar that adapts to what scrolls under it.',
    Icons.photo_rounded,
    'mercury',
  ),
];

/// The cards of the apps, and the portfolio that is built with the kit.
class ExampleCards extends StatelessWidget {
  const ExampleCards({super.key});

  @override
  Widget build(BuildContext context) {
    final SiteRouting routing = SiteNav.of(context);
    Widget card(
      String name,
      String summary,
      IconData icon,
      String wallpaper,
      VoidCallback open,
    ) => _AppCard(name, summary, icon, wallpaper, open);
    final List<Widget> cards = <Widget>[
      for (final ExampleApp a in exampleApps)
        card(
          a.name,
          a.summary,
          a.icon,
          a.wallpaper,
          () => routing.go('/examples/${a.slug}'),
        ),
      card(
        'Portfolio',
        'A whole site built with the kit.',
        Icons.arrow_outward_rounded,
        'arcs',
        openPortfolio,
      ),
    ];
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        if (room.maxWidth < 600) {
          // A row to swipe through, with a peek of the next.
          return SizedBox(
            height: 300,
            child: PageView(
              controller: PageController(
                viewportFraction: (280 / room.maxWidth).clamp(0.5, 0.9),
              ),
              padEnds: false,
              children: <Widget>[
                for (final Widget c in cards)
                  Padding(
                    padding: const EdgeInsets.only(right: Gap.s),
                    child: c,
                  ),
              ],
            ),
          );
        }
        final int columns = room.maxWidth >= 1000 ? 5 : 3;
        final double width = (room.maxWidth - (columns - 1) * Gap.m) / columns;
        return Wrap(
          spacing: Gap.m,
          runSpacing: Gap.m,
          children: <Widget>[
            for (final Widget c in cards)
              SizedBox(width: width, height: 320, child: c),
          ],
        );
      },
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard(this.name, this.summary, this.icon, this.wallpaper, this.open);

  final String name;
  final String summary;
  final IconData icon;
  final String wallpaper;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(Round.card),
      child: StageScene(
        wallpaper: wallpaperOf(wallpaper),
        playing: false,
        child: Builder(
          builder: (BuildContext context) {
            final Color ink = AppleTheme.of(context).colors.label;
            return Padding(
              padding: const EdgeInsets.all(Gap.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: Center(
                      child: GlassSurface(
                        borderRadius: Round.card,
                        child: SizedBox.square(
                          dimension: 72,
                          child: Icon(icon, size: 32, color: ink),
                        ),
                      ),
                    ),
                  ),
                  GlassSurface(
                    borderRadius: Round.card,
                    onPressed: open,
                    semanticsLabel: 'Open $name',
                    padding: const EdgeInsets.all(Gap.s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(name, style: Type.ui(ink, weight: 700)),
                        const SizedBox(height: 2),
                        Text(
                          summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Type.ui(ink, weight: 400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

class ExamplesPage extends StatelessWidget {
  const ExamplesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    return SitePage(
      title: 'Examples',
      slivers: <Widget>[
        pageBox(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text('Example apps', style: Type.h1(screen, shade.ink)),
              ),
              const SizedBox(height: Gap.s),
              Text(
                'Small apps made of the kit. The four of them are being built.',
                style: Type.body(shade.dim),
              ),
              const SizedBox(height: Gap.l),
              const ExampleCards(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The page of one app: a placeholder until it is there.
class ExamplePage extends StatelessWidget {
  const ExamplePage(this.slug, {super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    final ExampleApp app = exampleApps.firstWhere(
      (ExampleApp a) => a.slug == slug,
      orElse: () => exampleApps.first,
    );
    return SitePage(
      title: app.name,
      deep: true,
      slivers: <Widget>[
        pageBox(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(app.name, style: Type.h1(screen, shade.ink)),
              ),
              const SizedBox(height: Gap.s),
              Text(
                '${app.summary} This app is not built yet.',
                style: Type.body(shade.dim),
              ),
              const SizedBox(height: Gap.l),
              Stage(
                wallpaper: app.wallpaper,
                height: screen.phone ? 360 : 520,
                size: const Size(200, 200),
                maxScale: 1.2,
                child: Center(
                  child: Builder(
                    builder: (BuildContext context) => GlassSurface(
                      borderRadius: Round.stage,
                      draggable: true,
                      interactive: true,
                      semanticsLabel: '${app.name}, coming soon',
                      child: SizedBox.square(
                        dimension: 160,
                        child: Icon(
                          app.icon,
                          size: 56,
                          color: AppleTheme.of(context).colors.label,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          maxWidth: Measure.column,
        ),
      ],
    );
  }
}
