/// A rounded panel with a moving background, where the glass of the catalog lives.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../backgrounds/player.dart';
import '../catalog/look.dart';
import '../catalog/registry.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../studio/state.dart';

/// The look of text and glass on [wallpaper], on a page of [page].
AppleThemeData stageTheme(Wallpaper wallpaper, Brightness page) {
  final bool dark = wallpaper.on(page) == Brightness.dark;
  final AppleThemeData base = dark
      ? AppleThemeData.dark()
      : AppleThemeData.light();
  // The look of the kit, which is clear, with a deeper rim: lines are seen to bend well
  // inside the shape. A little less contrast lifts black backgrounds out of black.
  return base.copyWith(
    // Clear glass is no place for faint text.
    colors: base.colors.copyWith(secondaryLabel: base.colors.label),
    glass: base.glass.copyWith(
      blurSigma: 1.8,
      rimBlurSigma: 0.3,
      edgeWidth: 84,
      edgeBend: 180,
      bulge: 0.16,
      innerDark: 0.1,
      rimStrength: dark ? 1.5 : 1.2,
      contrast: 0.92,
      tint: dark ? wallpaper.tint : 0.38,
    ),
  );
}

/// A scene with [wallpaper] behind [child], and the theme that goes with it.
class StageScene extends StatelessWidget {
  const StageScene({
    super.key,
    required this.wallpaper,
    required this.child,
    this.playing = true,
    this.priority = 1,
    this.pointer,
    this.under,
    this.phase = 0,
  });

  final Wallpaper wallpaper;
  final Widget child;
  final bool playing;
  final double priority;
  final double phase;
  final ValueNotifier<Offset>? pointer;

  /// Painted on the wallpaper, where the glass sees it too.
  final Widget? under;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = stageTheme(
      wallpaper,
      Theme.of(context).brightness,
    );
    return AppleTheme(
      data: theme,
      child: DefaultTextStyle.merge(
        style: type(15, color: theme.colors.label),
        child: IconTheme.merge(
          data: IconThemeData(color: theme.colors.label),
          child: GlassScene(
            background: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                MovingWallpaper(
                  wallpaper: wallpaper,
                  playing: playing,
                  priority: priority,
                  pointer: pointer,
                  phase: phase,
                ),
                ?under,
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Follows the pointer over [child], from -1 to 1 around the middle.
class PointerLean extends StatelessWidget {
  const PointerLean({
    super.key,
    required this.pointer,
    required this.child,
    this.onHover,
  });

  final ValueNotifier<Offset> pointer;
  final Widget child;
  final ValueChanged<bool>? onHover;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => onHover?.call(true),
    onHover: (event) {
      final Size size = context.size ?? Size.zero;
      if (size.isEmpty) return;
      pointer.value = Offset(
        event.localPosition.dx / size.width * 2 - 1,
        event.localPosition.dy / size.height * 2 - 1,
      );
    },
    onExit: (_) {
      pointer.value = Offset.zero;
      onHover?.call(false);
    },
    child: child,
  );
}

/// The background of a stage on its own, standing still.
class StagePlaceholder extends StatelessWidget {
  const StagePlaceholder({
    super.key,
    required this.wallpaper,
    required this.height,
    this.phase = 0,
    this.radius = Round.stage,
  });

  final String wallpaper;
  final double height;
  final double phase;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: WallpaperPainter(
        wallpaperOf(wallpaper),
        AlwaysStoppedAnimation<WallpaperMoment>(
          WallpaperMoment(wallpaperOf(wallpaper).still + phase),
        ),
        MediaQuery.devicePixelRatioOf(context),
        light: Theme.of(context).brightness == Brightness.light,
      ),
    ),
  );
}

/// A component on a stage: scaled to fill about two thirds of it, with a toolbar to switch
/// the background and to stop its movement.
class Stage extends StatefulWidget {
  const Stage({
    super.key,
    required this.wallpaper,
    required this.child,
    required this.size,
    required this.height,
    this.toolbar = true,
    this.heroTag,
    this.fill = 0.66,
    this.maxScale = 2.2,
    this.radius = Round.stage,
    this.playOnHover = false,
    this.natural = false,
    this.phase = 0,
    this.look,
  });

  /// A look that is tried on the [child], instead of the stage's own glass.
  final Preset? look;

  /// The id of the background it starts with.
  final String wallpaper;

  /// The component, laid out in [size].
  final Widget child;
  final Size size;
  final double height;
  final bool toolbar;

  /// The tile and the page that share it grow into each other.
  final String? heroTag;

  /// How much of the width or height the component takes.
  final double fill;
  final double maxScale;
  final double radius;

  /// The [child] has a height of its own: only the width of [size] is given to it, and
  /// the height is what the scale is chosen by.
  final bool natural;

  /// See [MovingWallpaper.phase].
  final double phase;

  /// A small tile moves only while the pointer is over it.
  final bool playOnHover;

  @override
  State<Stage> createState() => _StageState();
}

class _StageState extends State<Stage> {
  late String _wallpaper = widget.wallpaper;
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);
  bool _playing = true;
  bool _hovered = false;
  bool _scrolling = false;
  ValueNotifier<bool>? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.playOnHover) return;
    final ValueNotifier<bool>? scroll = Scrollable.maybeOf(
      context,
    )?.position.isScrollingNotifier;
    if (scroll == _scroll) return;
    _scroll?.removeListener(_scrolled);
    _scroll = scroll?..addListener(_scrolled);
  }

  // Backgrounds that start one after another under a resting pointer cost a scroll frames.
  void _scrolled() {
    final bool scrolling = _scroll!.value;
    if (scrolling == _scrolling) return;
    _scrolling = scrolling;
    if (_hovered && mounted) setState(() {});
  }

  @override
  void didUpdateWidget(Stage old) {
    super.didUpdateWidget(old);
    if (old.wallpaper != widget.wallpaper) _wallpaper = widget.wallpaper;
  }

  @override
  void dispose() {
    _scroll?.removeListener(_scrolled);
    _pointer.dispose();
    super.dispose();
  }

  Widget _looked(Widget child) {
    final Preset? look = widget.look;
    final Widget layer = GlassLayerGroup(child: child);
    if (look == null) return layer;
    return Builder(
      builder: (BuildContext context) => AppleTheme(
        data: lookTheme(AppleTheme.of(context), look),
        child: LookScope(look: look, child: layer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Wallpaper wallpaper = wallpaperOf(_wallpaper);
    final Shade shade = Shade.of(context);
    final bool phone = MediaQuery.sizeOf(context).width < 720;
    Widget stage = Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: shade.line),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: PointerLean(
        pointer: _pointer,
        onHover: widget.playOnHover
            ? (bool over) {
                _hovered = over;
                if (!_scrolling) setState(() {});
              }
            : null,
        child: StageScene(
          wallpaper: wallpaper,
          playing:
              _playing && (!widget.playOnHover || (_hovered && !_scrolling)),
          priority: widget.playOnHover ? 4 : 1,
          pointer: _pointer,
          phase: widget.phase,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: widget.toolbar ? 56 : 0),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints room) {
                    final double w = room.maxWidth;
                    final double h = room.maxHeight;
                    // On a narrow stage the component may take nearly all of the width.
                    final double across = w < 480 ? 0.9 : widget.fill;
                    final double fit =
                        (w * across / widget.size.width) <
                            (h * (widget.fill + 0.14) / widget.size.height)
                        ? w * across / widget.size.width
                        : h * (widget.fill + 0.14) / widget.size.height;
                    final double scale = fit.clamp(0.3, widget.maxScale);
                    return Center(
                      child: SizedBox(
                        width: widget.size.width * scale,
                        height: widget.size.height * scale,
                        child: FittedBox(
                          child: widget.natural
                              ? SizedBox(
                                  width: widget.size.width,
                                  child: Center(
                                    heightFactor: 1,
                                    child: _looked(widget.child),
                                  ),
                                )
                              : SizedBox.fromSize(
                                  size: widget.size,
                                  child: _looked(widget.child),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (widget.toolbar)
                PositionedDirectional(
                  top: Gap.s,
                  end: Gap.s,
                  child: _Toolbar(
                    wallpaper: wallpaper,
                    playing: _playing,
                    compact: phone,
                    onWallpaper: (String id) => setState(() => _wallpaper = id),
                    onPlaying: () => setState(() => _playing = !_playing),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final String? tag = widget.heroTag;
    if (tag != null) {
      stage = Hero(
        tag: tag,
        // In flight there is no glass: the background alone, which is cheap and never empty.
        flightShuttleBuilder: (_, Animation<double> flight, _, _, _) =>
            AnimatedBuilder(
              animation: flight,
              builder: (BuildContext context, _) => ClipRRect(
                borderRadius: BorderRadius.circular(
                  Round.card + (Round.stage - Round.card) * flight.value,
                ),
                child: CustomPaint(
                  painter: WallpaperPainter(
                    wallpaper,
                    AlwaysStoppedAnimation<WallpaperMoment>(
                      WallpaperMoment(wallpaper.still + widget.phase),
                    ),
                    MediaQuery.devicePixelRatioOf(context),
                    light: Theme.of(context).brightness == Brightness.light,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
        child: stage,
      );
    }
    return RepaintBoundary(child: stage);
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.wallpaper,
    required this.playing,
    required this.compact,
    required this.onWallpaper,
    required this.onPlaying,
  });

  final Wallpaper wallpaper;
  final bool playing;
  final bool compact;
  final ValueChanged<String> onWallpaper;
  final VoidCallback onPlaying;

  @override
  Widget build(BuildContext context) {
    final Color ink = AppleTheme.of(context).colors.label;
    final Brightness page = Theme.of(context).brightness;
    final double side = compact ? 32 : 34;
    return GlassSurface(
      borderRadius: Round.pill,
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final Wallpaper w in wallpapers)
            GlassPressable(
              onPressed: () => onWallpaper(w.id),
              semanticsLabel: 'Background: ${w.name}',
              selected: w.id == wallpaper.id,
              minSize: side,
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.quick),
                width: w.id == wallpaper.id ? 22 : 16,
                height: w.id == wallpaper.id ? 22 : 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: w.swatch,
                    stops: const <double>[0.45, 0.55],
                  ),
                  border: Border.all(
                    color: ink.withValues(
                      alpha: w.id == wallpaper.id ? 1 : 0.35,
                    ),
                    width: w.id == wallpaper.id ? 2 : 1,
                  ),
                ),
              ),
            ),
          Container(
            width: 1,
            height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: ink.withValues(alpha: 0.25),
          ),
          GlassPressable(
            onPressed: onPlaying,
            semanticsLabel: playing
                ? 'Pause the background'
                : 'Play the background',
            minSize: side,
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 20,
              color: ink,
            ),
          ),
          if (!compact)
            GlassPressable(
              onPressed: () => SiteNav.of(context).toggleTheme(),
              semanticsLabel: page == Brightness.dark
                  ? 'Light appearance'
                  : 'Dark appearance',
              minSize: side,
              child: Icon(
                page == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                size: 19,
                color: ink,
              ),
            ),
        ],
      ),
    );
  }
}

/// The background of a component, and where in its movement it starts. Components without a
/// playground share a wallpaper by category, so each takes the next one and another moment.
(String, double) lookOf(Component component) {
  if (component.spec != null) return (component.wallpaper, 0);
  final int i = components
      .where((Component c) => c.info.category == component.info.category)
      .toList()
      .indexOf(component);
  final int from = wallpapers.indexOf(wallpaperOf(component.wallpaper));
  return (wallpapers[(from + i) % wallpapers.length].id, i * 7.3);
}
