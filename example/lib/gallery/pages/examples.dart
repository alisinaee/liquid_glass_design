/// The example apps. Each gets its own folder and page; see the README of the catalog.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../apps/control_centre.dart';
import '../apps/frame.dart';
import '../apps/music.dart';
import '../apps/maps.dart';
import '../apps/photos.dart';
import '../apps/previews.dart';
import '../apps/shared.dart';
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
    this.wallpaper, {
    this.about = '',
    this.build,
    this.preview,
    this.uses = const <String>[],
    this.code = '',
  });

  final String slug;
  final String name;
  final String summary;
  final IconData icon;
  final String wallpaper;

  /// What its page says about it.
  final String about;

  /// The app itself; a placeholder stands for one that is not built.
  final WidgetBuilder? build;

  /// The moving ground of its card.
  final CustomPainter Function(ValueListenable<double> time)? preview;

  /// The components it uses, and how a part of it is written.
  final List<String> uses;
  final String code;
}

Widget _music(BuildContext context) => const MusicApp();
CustomPainter _musicPreview(ValueListenable<double> time) => MusicPreview(time);
Widget _controls(BuildContext context) => const ControlCentreApp();
CustomPainter _controlsPreview(ValueListenable<double> time) =>
    BandsPainter(time: time);
Widget _maps(BuildContext context) => const MapsApp();
CustomPainter _mapsPreview(ValueListenable<double> time) => CityPreview(time);
Widget _photos(BuildContext context) => const PhotosApp();
CustomPainter _photosPreview(ValueListenable<double> time) =>
    PhotosPreview(time);

const List<ExampleApp> exampleApps = <ExampleApp>[
  ExampleApp(
    'music',
    'Music player',
    'A mini player that grows into Now Playing.',
    Icons.graphic_eq_rounded,
    'orbits',
    about:
        'A library, a mini player that grows into Now Playing on one spring, and '
        'a queue. Drag Now Playing down to put it away; Escape does the same. '
        'There is no sound.',
    build: _music,
    preview: _musicPreview,
    uses: <String>['surface', 'slider', 'sheet', 'scene', 'springs'],
    code: '''
// The mini player is one glass that grows into Now Playing.
final Rect panel = Rect.lerp(mini, full, open.value)!;

Positioned.fromRect(
  rect: panel,
  child: GestureDetector(
    onVerticalDragUpdate: (d) => open.value -= d.primaryDelta! / travel,
    onVerticalDragEnd: (d) => open.animateWith(
      GlassSpring(start: open.value, end: 1, frequency: 1 / 0.44,
          dampingRatio: 0.82, velocity: -d.primaryVelocity! / travel),
    ),
    child: GlassSurface(borderRadius: 38, child: player),
  ),
)''',
  ),
  ExampleApp(
    'control-centre',
    'Control centre',
    'Tiles and sliders that stretch like rubber.',
    Icons.tune_rounded,
    'ribbon',
    about:
        'Hold a tile and it opens while the others give way. Pull brightness or '
        'volume past an end and the capsule stretches like rubber. The focus pill '
        'flows apart into its modes.',
    build: _controls,
    preview: _controlsPreview,
    uses: <String>['surface', 'merge', 'morph', 'switch', 'springs'],
    code: '''
// Past an end the capsule gets longer and thinner.
final double over = rubberBand((raw - value) * height, 40);

Positioned(
  left: over.abs() * 0.18,
  right: over.abs() * 0.18,
  top: over > 0 ? -over : 0,
  bottom: over < 0 ? over : 0,
  child: GlassSurface(borderRadius: 34, child: fill),
)

// Drops in a GlassMerge flow apart, and back into one pill.
GlassMerge(
  spacing: 20,
  child: split
      ? drops                 // one of them has glassId: 'focus'
      : GlassSurface(glassId: 'focus', child: pill),
)''',
  ),
  ExampleApp(
    'maps',
    'Maps',
    'Streets bend through the route capsule.',
    Icons.near_me_rounded,
    'grid',
    about:
        'A map of an invented city that pans and zooms by drag, wheel and pinch. '
        'Its streets bend through the search bar and the route capsule, and the '
        'sheet of a place has three heights.',
    build: _maps,
    preview: _mapsPreview,
    uses: <String>['search-bar', 'sheet', 'button-group', 'scene', 'surface'],
    code: '''
// The map is the background of a scene, so all glass on it bends its streets.
GlassScene(
  background: CustomPaint(painter: CityPainter(camera: camera)),
  child: Stack(
    children: [
      GlassSearchBar(controller: query, placeholder: 'Search places'),
      GlassButtonGroup(axis: Axis.vertical, items: zoomItems),
      GlassSheet(showGrabber: false, child: placeDetails),
    ],
  ),
)''',
  ),
  ExampleApp(
    'photos',
    'Photos',
    'A toolbar that adapts to what scrolls under it.',
    Icons.photo_rounded,
    'mercury',
    about:
        'A grid of pictures drawn by code. The toolbar turns light or dark with '
        'what scrolls under it. A picture grows out of its tile, is swiped and '
        'pulled down again, and for a selection the toolbar flows apart.',
    build: _photos,
    preview: _photosPreview,
    uses: <String>['merge', 'surface', 'button', 'scene', 'springs'],
    code: '''
// Under light pictures the glass turns light, and its ink dark.
final GlassOpticalSpec spec = AppleTheme.of(context).glass.copyWith(
  tint: light ? 0.62 : -0.52,
);

// For a selection one pane flows apart into three drops.
GlassMerge(
  spacing: 18,
  spec: spec,
  child: Row(
    children: [
      for (final (id, actions) in drops)
        GlassSurface(glassId: id, borderRadius: 999, child: actions),
    ],
  ),
)''',
  ),
];

/// The cards of the apps, and the portfolio that is built with the kit.
class ExampleCards extends StatefulWidget {
  const ExampleCards({super.key});

  @override
  State<ExampleCards> createState() => _ExampleCardsState();
}

class _ExampleCardsState extends State<ExampleCards> {
  // The card that moves: under the pointer, or the one in front on a phone. At rest none
  // moves on a wide screen: the bar's glass would redraw the whole page for it.
  int? _hover;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final SiteRouting routing = SiteNav.of(context);
    final int count = exampleApps.length + 1;
    ExampleApp? appAt(int i) => i < exampleApps.length ? exampleApps[i] : null;

    Widget front(int i) {
      final ExampleApp? a = appAt(i);
      return MouseRegion(
        onEnter: (_) => setState(() => _hover = i),
        onExit: (_) => setState(() => _hover = null),
        child: _CardFront(
          name: a?.name ?? 'Portfolio',
          summary: a?.summary ?? 'A whole site built with the kit.',
          icon: a?.icon ?? Icons.arrow_outward_rounded,
          open: a == null
              ? openPortfolio
              : () => routing.go('/examples/${a.slug}'),
        ),
      );
    }

    // The picture under the glass of a card.
    Widget ground(int i, bool phone) {
      final ExampleApp? a = appAt(i);
      final CustomPainter Function(ValueListenable<double>)? painter =
          a?.preview;
      return ClipRRect(
        borderRadius: BorderRadius.circular(Round.card),
        child: RepaintBoundary(
          child: painter == null
              ? CustomPaint(
                  size: Size.infinite,
                  painter: _still(context, a?.wallpaper ?? 'arcs'),
                )
              : Living(
                  moving: i == (_hover ?? (phone ? _page : -1)),
                  builder:
                      (BuildContext context, ValueListenable<double> time) =>
                          CustomPaint(
                            size: Size.infinite,
                            painter: painter(time),
                          ),
                ),
        ),
      );
    }

    return AppSurface(
      brightness: Brightness.dark,
      child: LayoutBuilder(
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
                onPageChanged: (int page) => setState(() => _page = page),
                children: <Widget>[
                  for (int i = 0; i < count; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: Gap.s),
                      child: GlassScene(
                        background: ground(i, true),
                        child: front(i),
                      ),
                    ),
                ],
              ),
            );
          }
          final int columns = room.maxWidth >= 1000 ? 5 : 3;
          final double width =
              (room.maxWidth - (columns - 1) * Gap.m) / columns;
          Widget grid(Widget Function(int i) of) => Wrap(
            spacing: Gap.m,
            runSpacing: Gap.m,
            children: <Widget>[
              for (int i = 0; i < count; i++)
                SizedBox(width: width, height: 320, child: of(i)),
            ],
          );
          // One scene for all of them: a scene each would have the bars take five
          // pictures of five scenes in every frame that one card moves.
          return GlassScene(
            background: grid((int i) => ground(i, false)),
            child: grid(front),
          );
        },
      ),
    );
  }

  CustomPainter _still(BuildContext context, String id) {
    final Wallpaper wallpaper = wallpaperOf(id);
    return WallpaperPainter(
      wallpaper,
      AlwaysStoppedAnimation<WallpaperMoment>(WallpaperMoment(wallpaper.still)),
      MediaQuery.devicePixelRatioOf(context),
      light: false,
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({
    required this.name,
    required this.summary,
    required this.icon,
    required this.open,
  });

  final String name;
  final String summary;
  final IconData icon;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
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
  }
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
                'Small apps made of the kit, to use right here.',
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
    final WidgetBuilder? build_ = app.build;
    if (build_ != null) {
      return AppPage(
        key: ValueKey<String>(app.slug),
        name: app.name,
        about: app.about,
        uses: app.uses,
        code: app.code,
        app: build_,
      );
    }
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
