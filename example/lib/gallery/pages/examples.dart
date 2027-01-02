/// The example apps. Each gets its own folder and page; see the README of the catalog.
library;

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../apps/calendar/entry.dart';
import '../apps/control_centre.dart';
import '../apps/frame.dart';
import '../apps/liquid/app.dart';
import '../apps/liquid/background.dart';
import '../apps/music.dart';
import '../apps/maps.dart';
import '../apps/photos.dart';
import '../apps/previews.dart';
import '../apps/shared.dart';
import '../apps/studio/app.dart';
import '../backgrounds/backgrounds.dart';
import '../controls/look_picker.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';
import '../studio/state.dart';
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
    this.overlay,
    this.uses = const <String>[],
    this.code = '',
    this.wide = false,
    this.glass,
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

  /// The moving glass of its card, if it is one of the featured films.
  final Widget Function(ValueListenable<double> time)? overlay;

  /// The components it uses, and how a part of it is written.
  final List<String> uses;
  final String code;

  /// It takes the width of the page instead of a phone, and is featured.
  final bool wide;

  /// Its own glass, if that is not the apps' usual one: where a look glides from.
  final GlassOpticalSpec Function(GlassOpticalSpec base)? glass;
}

Widget _studio(BuildContext context) => const StudioApp();
CustomPainter _studioPreview(ValueListenable<double> time) =>
    StudioPreview(time);
Widget _studioShapes(ValueListenable<double> time) => StudioShapes(time);
Widget _liquidDrops(ValueListenable<double> time) => LiquidDrops(time);
Widget _liquid(BuildContext context) => const LiquidApp();
CustomPainter _liquidPreview(ValueListenable<double> time) =>
    LiquidBackground(time);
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
    'studio',
    'Studio',
    'A short film in black and white, lit like a product shoot.',
    Icons.lightbulb_rounded,
    'mercury',
    about:
        'Forty-five seconds, one take: a drop of glass falls in a black studio, '
        'becomes a form, divides into parts, and joins into a title. Every frame '
        'is worked out from its second, so it can be scrubbed. Touch it and the '
        'studio is yours: drag the lamps along their rail, throw the glass, '
        'change between Noir, Gallery and Neon. A phone moves the light as it '
        'leans. Space plays and pauses, the arrows change chapter.',
    build: _studio,
    preview: _studioPreview,
    overlay: _studioShapes,
    uses: <String>['merge', 'surface', 'scene', 'springs'],
    wide: true,
    code: '''
// The film is a plain function of the second: where every piece is, the lamps,
// the light. The same six glassIds all the way through.
final FilmFrame now = filmAt(seconds, wide: false);

GlassMerge(
  spacing: now.spacing,
  child: CustomMultiChildLayout(
    delegate: Places(now, relayout: frame), // no rebuild per frame
    children: [
      for (var i = 0; i < pieceCount; i++)
        LayoutId(
          id: i,
          child: GlassSurface(
            glassId: i,
            // Where the film says, with no spring behind it.
            glassTransition: GlassTransition.identity,
            child: contentOf(now.parts[i]),
          ),
        ),
    ],
  ),
)''',
  ),
  ExampleApp(
    'liquid',
    'Liquid',
    'Drops of glass that flow together into a working screen.',
    Icons.water_drop_rounded,
    'orbits',
    about:
        'Twelve pieces of glass in one GlassMerge. Drag and fling the drops, stir '
        'them with the pointer or tap the water, and watch the same drops swell '
        'into a home screen, a player and controls. Pull a card hard and a drop '
        'tears off and flows home. Tilt a phone to pour them.',
    build: _liquid,
    preview: _liquidPreview,
    overlay: _liquidDrops,
    uses: <String>['merge', 'surface', 'scene', 'slider', 'springs'],
    wide: true,
    glass: liquidGlass,
    code: '''
// Every piece keeps its glassId, so the drop that floated becomes the card.
// A simulation moves the boxes in each frame; the GlassMerge joins them.
GlassScene(
  background: CustomPaint(painter: poster),
  child: GlassMerge(
    spacing: 22,
    spec: AppleTheme.of(context).glass.copyWith(
      blurSigma: 2.5, edgeWidth: 52, edgeBend: 104, prism: 0.6),
    child: CustomMultiChildLayout(
      delegate: Water(simulation, relayout: frame), // no rebuild per frame
      children: [
        for (final body in simulation.bodies)
          LayoutId(
            id: body.index,
            child: GlassSurface(
              glassId: body.index,
              borderRadius: body.goal.radius,
              cornerExponent: body.goal.exponent,
              child: contentOf(body),
            ),
          ),
      ],
    ),
  ),
)''',
  ),
  calendarExample,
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

// The featured apps that are films, and the glass on the card of one that brings none.
const Set<String> _films = <String>{'studio', 'liquid'};
Widget _calendarGlass(ValueListenable<double> time) => CalendarGlass(time);

/// The apps as a gallery of their own: the featured ones across the page, then the others in
/// a calm grid, and the portfolio that is built with the kit.
class ExampleCards extends StatefulWidget {
  const ExampleCards({super.key});

  @override
  State<ExampleCards> createState() => _ExampleCardsState();
}

class _ExampleCardsState extends State<ExampleCards> {
  // The card of the grid that moves: the one under the pointer.
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final SiteRouting routing = SiteNav.of(context);
    final Shade shade = Shade.of(context);
    final List<ExampleApp> others = <ExampleApp>[
      for (final ExampleApp a in exampleApps)
        if (!a.wide) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final ExampleApp film in exampleApps)
          if (film.wide) ...<Widget>[
            _Featured(
              app: film,
              open: () => routing.go('/examples/${film.slug}'),
            ),
            const SizedBox(height: Gap.l),
          ],
        const SizedBox(height: Gap.xl),
        Semantics(header: true, child: Text('Apps', style: Type.h2(shade.ink))),
        const SizedBox(height: Gap.m),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) {
            final int columns = room.maxWidth >= 1000
                ? 5
                : room.maxWidth >= 600
                ? 3
                : 2;
            final double width =
                (room.maxWidth - (columns - 1) * Gap.m) / columns;
            return Wrap(
              spacing: Gap.m,
              runSpacing: Gap.l,
              children: <Widget>[
                for (int i = 0; i <= others.length; i++)
                  SizedBox(
                    width: width,
                    child: _card(
                      context,
                      i,
                      i < others.length ? others[i] : null,
                      routing,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    int i,
    ExampleApp? app,
    SiteRouting routing,
  ) {
    final Shade shade = Shade.of(context);
    final String name = app?.name ?? 'Portfolio';
    final String summary = app?.summary ?? 'A whole site built with the kit.';
    final CustomPainter Function(ValueListenable<double>)? painter =
        app?.preview;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = i),
      onExit: (_) => setState(() => _hover = null),
      child: GlassPressable(
        onPressed: app == null
            ? openPortfolio
            : () => routing.go('/examples/${app.slug}'),
        semanticsLabel: 'Open $name',
        radius: Round.stage,
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // The picture turns like an object. Its glass is hidden under it, so the
              // plainest is enough.
              GlassSurface(
                tilt: MediaQuery.disableAnimationsOf(context)
                    ? null
                    : GlassTilt.subtle,
                borderRadius: Round.stage,
                tierPolicy: const GlassTierPolicy(
                  forcedTier: GlassRendererTier.accessible,
                ),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Round.stage),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        RepaintBoundary(
                          child: painter == null
                              ? CustomPaint(painter: _still(context, 'arcs'))
                              : Living(
                                  moving: i == _hover,
                                  builder: (_, ValueListenable<double> time) =>
                                      CustomPaint(painter: painter(time)),
                                ),
                        ),
                        Center(
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: const BoxDecoration(
                              color: Color(0x8C0A0A0C),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              app?.icon ?? Icons.arrow_outward_rounded,
                              size: 28,
                              color: const Color(0xFFFFFFFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Gap.s),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Type.h3(shade.ink),
              ),
              const SizedBox(height: Gap.xxs),
              Text(
                summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Type.ui(shade.dim, weight: 400),
              ),
            ],
          ),
        ),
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

// One across the page: its ground moves, and real glass lies on it.
class _Featured extends StatelessWidget {
  const _Featured({required this.app, required this.open});

  final ExampleApp app;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFFFFFFFF);
    final bool phone = Screen.of(context).phone;
    return AppSurface(
      brightness: Brightness.dark,
      child: SizedBox(
        height: phone ? 420 : 440,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Round.stage),
          child: Living(
            moving: true,
            builder: (BuildContext context, ValueListenable<double> time) =>
                GlassScene(
                  background: RepaintBoundary(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: app.preview!(time),
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: (app.overlay ?? _calendarGlass)(time),
                      ),
                      Positioned(
                        left: Gap.m,
                        bottom: Gap.m,
                        right: Gap.m,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: GlassSurface(
                              tilt: MediaQuery.disableAnimationsOf(context)
                                  ? null
                                  : GlassTilt.card,
                              borderRadius: Round.stage,
                              tint: const Color(0x990B0A22),
                              onPressed: open,
                              semanticsLabel: 'Open ${app.name}',
                              padding: const EdgeInsets.all(Gap.l),
                              child: ExcludeSemantics(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      _films.contains(app.slug)
                                          ? 'FEATURED FILM'
                                          : 'FEATURED APP',
                                      style: Type.over(const Color(0xCCFFFFFF)),
                                    ),
                                    const SizedBox(height: Gap.xs),
                                    Text(
                                      app.name,
                                      style: type(
                                        34,
                                        weight: 700,
                                        color: ink,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: Gap.xs),
                                    Text(app.summary, style: Type.body(ink)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          ),
        ),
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
                child: Text('Examples', style: Type.display(screen, shade.ink)),
              ),
              const SizedBox(height: Gap.s),
              Text(
                'Whole apps made of the kit, to use right here.',
                style: Type.body(shade.dim),
              ),
              const SizedBox(height: Gap.xl),
              const ExampleCards(),
            ],
          ),
          bottom: Gap.xxl,
        ),
      ],
    );
  }
}

/// The id of the look an app has of its own.
const String _original = 'original';

// An app with the switcher of looks: the chosen one is handed to it, and stands in the
// address.
class _Looks extends StatefulWidget {
  const _Looks({super.key, required this.app});

  final ExampleApp app;

  @override
  State<_Looks> createState() => _LooksState();
}

class _LooksState extends State<_Looks> with SingleTickerProviderStateMixin {
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: Motion.page,
    value: 1,
  );
  String? _look;
  GlassOpticalSpec? _from;

  String get _path => '/examples/${widget.app.slug}';

  GlassOpticalSpec get _own {
    final GlassOpticalSpec usual = appTheme(Brightness.dark).glass;
    return widget.app.glass?.call(usual) ?? usual;
  }

  GlassOpticalSpec _specOf(String id) =>
      id == _original ? _own : presetOf(id).spec;

  // The glass as it is right now on the way to the chosen look.
  GlassOpticalSpec get _now => _glide.isCompleted
      ? _specOf(_look!)
      : GlassOpticalSpec.lerp(
          _from ?? _own,
          _specOf(_look!),
          Curves.easeInOut.transform(_glide.value),
        );

  String _asked(Uri at) {
    final String? id = at.queryParameters['look'];
    return presets.any((Preset p) => p.id == id) ? id! : _original;
  }

  void _choose(String id) {
    if (id == _look) return;
    setState(() {
      _from = _now;
      _look = id;
      Motion.calm(context) ? _glide.value = 1 : _glide.forward(from: 0);
    });
    final SiteRouting routing = SiteNav.of(context);
    final Map<String, String> query = <String, String>{
      ...routing.location.queryParameters,
      'look': id,
    };
    if (id == _original) query.remove('look');
    routing.replace(
      context,
      Uri(
        path: _path,
        queryParameters: query.isEmpty ? null : query,
      ).toString(),
    );
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  Widget _strip(BuildContext context) => _LookStrip(
    selected: _look!,
    onChanged: _choose,
    // Beside a phone frame and over a phone there is little room.
    compact: true,
  );

  @override
  Widget build(BuildContext context) {
    final Uri at = SiteNav.of(context).location;
    // The address may also change by itself, by the browser's back and forward.
    if (at.path == _path && (_look == null || _asked(at) != _look)) {
      _look = _asked(at);
    }
    _look ??= _original;
    final ExampleApp app = widget.app;
    return AnimatedBuilder(
      animation: _glide,
      builder: (BuildContext context, _) {
        final bool own = _look == _original && _glide.isCompleted;
        final int tint = _look == _original ? 0 : presetOf(_look!).tint;
        return AppLook(
          spec: own ? null : _now,
          tint: tint == 0 ? null : Color(tint),
          picker: app.wide ? (BuildContext context) => _strip(context) : null,
          child: AppPage(
            name: app.name,
            about: app.about,
            uses: app.uses,
            code: app.code,
            app: app.build!,
            wide: app.wide,
            strip: _strip(context),
          ),
        );
      },
    );
  }
}

// A mouse drags the strip too: there is no wheel that goes sideways.
class _Dragged extends MaterialScrollBehavior {
  const _Dragged();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

// The app's own look first, then the looks of the studio.
class _LookStrip extends StatefulWidget {
  const _LookStrip({
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final String selected;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  State<_LookStrip> createState() => _LookStripState();
}

class _LookStripState extends State<_LookStrip> {
  late final ScrollController _scroll = () {
    final int at = presets.indexWhere((Preset p) => p.id == widget.selected);
    return ScrollController(
      initialScrollOffset: at < 2
          ? 0
          : (at - 1) * ((widget.compact ? 84 : 128) + Gap.xs),
    );
  }();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String selected = widget.selected;
    final ValueChanged<String> onChanged = widget.onChanged;
    final bool compact = widget.compact;
    final Shade shade = Shade.of(context);
    final bool own = selected == _original;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 68,
          child: GlassPressable(
            onPressed: () => onChanged(_original),
            semanticsLabel: 'Look: Original',
            selected: own,
            radius: Round.card,
            padding: const EdgeInsets.all(3),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    height: compact ? 56 : 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: shade.raised,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: own ? shade.accent : shade.line,
                        width: own ? 3 : 1,
                      ),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 20,
                      color: shade.ink,
                    ),
                  ),
                  const SizedBox(height: Gap.xxs),
                  Text(
                    'Original',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Type.ui(shade.ink, weight: own ? 700 : 500),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: Gap.xs),
        // The cards of the studio's LookPicker, which has no room for "Original".
        Expanded(
          child: SizedBox(
            height:
                (compact ? 56 : 84) +
                6 +
                (compact ? 24 : 38) * MediaQuery.textScalerOf(context).scale(1),
            child: ScrollConfiguration(
              behavior: const _Dragged(),
              child: ListView.separated(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                itemCount: presets.length,
                separatorBuilder: (_, _) => const SizedBox(width: Gap.xs),
                itemBuilder: (BuildContext context, int i) => SizedBox(
                  width: compact ? 84 : 128,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: LookCard(
                      preset: presets[i],
                      selected: selected == presets[i].id,
                      height: compact ? 56 : 84,
                      note: !compact,
                      onPressed: () => onChanged(presets[i].id),
                    ),
                  ),
                ),
              ),
            ),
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
    if (app.build != null) {
      return _Looks(key: ValueKey<String>(app.slug), app: app);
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
