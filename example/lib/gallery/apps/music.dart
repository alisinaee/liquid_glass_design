/// A music player: a library, a mini player that grows into Now Playing and can be dragged
/// back down, and the queue. There is no sound.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'art.dart';
import 'shared.dart';

const double _miniHeight = 64;

class MusicApp extends StatefulWidget {
  const MusicApp({super.key});

  @override
  State<MusicApp> createState() => _MusicAppState();
}

class _MusicAppState extends State<MusicApp> with TickerProviderStateMixin {
  // From the mini player (0) to Now Playing (1).
  late final AnimationController _open = AnimationController.unbounded(
    vsync: this,
  );
  // The queue, from away (0) to there (1).
  late final AnimationController _queue = AnimationController.unbounded(
    vsync: this,
  );
  // The cover shrinks while it is paused.
  late final AnimationController _rest = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final Ticker _clock = createTicker(_tick);
  Duration _last = Duration.zero;

  final ValueNotifier<int> _track = ValueNotifier<int>(0);
  final ValueNotifier<bool> _playing = ValueNotifier<bool>(false);
  final ValueNotifier<double> _position = ValueNotifier<double>(48);
  final ValueNotifier<double> _phase = ValueNotifier<double>(2);
  final ValueNotifier<double> _volume = ValueNotifier<double>(0.6);
  final FocusNode _node = FocusNode(debugLabel: 'music');
  bool _wantsOpen = false;
  bool _wantsQueue = false;
  bool _calm = false;
  double _travel = 600;

  late final Widget _library = _Library(
    onPlay: _play,
    current: _track,
    playing: _playing,
  );

  Track get _now => tracks[_track.value];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = Motion.calm(context);
  }

  @override
  void dispose() {
    _clock.dispose();
    _open.dispose();
    _queue.dispose();
    _rest.dispose();
    _track.dispose();
    _playing.dispose();
    _position.dispose();
    _phase.dispose();
    _volume.dispose();
    _node.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    if (!_calm) _phase.value += dt;
    final double next = _position.value + dt;
    if (next >= _now.seconds) {
      _skip(1);
    } else {
      _position.value = next;
    }
  }

  void _setPlaying(bool on) {
    _playing.value = on;
    if (on && !_clock.isActive) {
      _last = Duration.zero;
      _clock.start();
    } else if (!on) {
      _clock.stop();
    }
    _rest.springTo(context, on ? 1 : 0, spring: Motion.hero);
  }

  void _play(int index) {
    _track.value = index;
    _position.value = 0;
    _setPlaying(true);
  }

  void _skip(int by) {
    // Back goes to the start of the title first.
    if (by < 0 && _position.value > 3) {
      _position.value = 0;
      return;
    }
    _track.value = (_track.value + by) % tracks.length;
    _position.value = 0;
  }

  void _expand(bool open, {double? velocity}) {
    setState(() => _wantsOpen = open);
    if (!open && _wantsQueue) _showQueue(false);
    _open.springTo(
      context,
      open ? 1 : 0,
      spring: Motion.hero,
      velocity: velocity,
    );
    // The keys are the player's now, so that Escape closes what it opened.
    _node.requestFocus();
  }

  void _showQueue(bool show, {double? velocity}) {
    setState(() => _wantsQueue = show);
    _node.requestFocus();
    _queue.springTo(context, show ? 1 : 0, velocity: velocity);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (_wantsQueue) {
      _showQueue(false);
    } else if (_wantsOpen) {
      _expand(false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // Finger on the player: it goes with it, and springs on with its speed.
  void _drag(DragUpdateDetails d) {
    _open.stop();
    final double next = _open.value - d.primaryDelta! / _travel;
    _open.value = next.clamp(-0.02, 1.02);
  }

  void _dragEnd(DragEndDetails d) {
    final double speed = -(d.primaryVelocity ?? 0) / _travel;
    final bool open = speed.abs() > 0.8 ? speed > 0 : _open.value > 0.6;
    _expand(open, velocity: speed);
  }

  @override
  Widget build(BuildContext context) => AppSurface(
    brightness: Brightness.dark,
    child: Focus(
      focusNode: _node,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final Size size = room.biggest;
          final EdgeInsets pad = MediaQuery.paddingOf(context);
          final Rect mini = Rect.fromLTWH(
            12,
            size.height - pad.bottom - 12 - _miniHeight,
            size.width - 24,
            _miniHeight,
          );
          final Rect full = Rect.fromLTRB(
            8,
            pad.top + 8,
            size.width - 8,
            size.height - math.max(pad.bottom, 8),
          );
          final Rect head = Rect.fromLTWH(
            full.left,
            full.top,
            full.width,
            _miniHeight + 8,
          );
          _travel = math.max(1, mini.top - full.top);
          return GlassScene(
            background: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ListenableBuilder(
                  listenable: _open,
                  builder: (BuildContext context, Widget? child) => Offstage(
                    offstage: _open.value > 0.995,
                    child: ExcludeFocus(
                      excluding: _wantsOpen,
                      child: ExcludeSemantics(
                        excluding: _wantsOpen,
                        child: child,
                      ),
                    ),
                  ),
                  child: _library,
                ),
                // The cover again, large and soft, behind Now Playing.
                ListenableBuilder(
                  listenable: Listenable.merge(<Listenable>[_open, _track]),
                  builder: (BuildContext context, _) {
                    final double t = _open.value.clamp(0.0, 1.0);
                    if (t <= 0) return const SizedBox();
                    return IgnorePointer(
                      child: CustomPaint(
                        painter: AlbumPainter(
                          _now.album,
                          phase: _phase,
                          opacity: t,
                          dim: 0.35,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            child: ListenableBuilder(
              listenable: Listenable.merge(<Listenable>[_open, _queue, _track]),
              builder: (BuildContext context, _) {
                final double t = _open.value;
                final double q = _queue.value;
                final Rect panel = Rect.lerp(
                  Rect.lerp(mini, full, t),
                  head,
                  q.clamp(0.0, 1.0),
                )!;
                final Rect list = Rect.fromLTWH(
                  full.left,
                  lerpDouble(size.height + 8, head.bottom + 8, q)!,
                  full.width,
                  math.max(0, full.bottom - head.bottom - 8),
                );
                return Stack(
                  children: <Widget>[
                    Positioned(
                      left: 12,
                      top: pad.top + 8,
                      child: BackGlass(presence: (1 - t * 3).clamp(0.0, 1.0)),
                    ),
                    Positioned.fromRect(
                      rect: panel,
                      child: _player(panel.size, full.size, t, q),
                    ),
                    if (q > 0.001)
                      Positioned.fromRect(rect: list, child: _queueSheet()),
                  ],
                );
              },
            ),
          );
        },
      ),
    ),
  );

  Widget _player(Size panel, Size full, double t, double q) {
    final Album album = _now.album;
    // How much of the mini row and of the large controls shows.
    final double small = math.max(1 - t * 4, q * 3 - 2).clamp(0.0, 1.0);
    final double large = (math.min(
      (t - 0.45) / 0.5,
      1 - q * 3,
    )).clamp(0.0, 1.0);
    final bool wide = full.width > full.height;
    final double art = wide
        ? math.min(full.height - 48, full.width * 0.4)
        : math.max(80, math.min(full.width - 48, full.height - 380));
    final Rect big = wide
        ? Rect.fromLTWH(24, (full.height - art) / 2, art, art)
        : Rect.fromLTWH((full.width - art) / 2, 64, art, art);
    const Rect little = Rect.fromLTWH(10, 10, 44, 44);
    final Rect head = little.translate(0, 4);
    final Rect cover = Rect.lerp(
      Rect.lerp(little, big, t),
      head,
      q.clamp(0.0, 1.0),
    )!;
    return GestureDetector(
      onVerticalDragUpdate: _drag,
      onVerticalDragEnd: _dragEnd,
      child: GlassSurface(
        borderRadius: lerpDouble(32, 38, (t * (1 - q)).clamp(0.0, 1.0))!,
        child: Stack(
          children: <Widget>[
            if (large > 0)
              Positioned.fill(
                child: Opacity(
                  opacity: large,
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minWidth: full.width,
                    maxWidth: full.width,
                    minHeight: full.height,
                    maxHeight: full.height,
                    child: _NowPlaying(state: this, cover: big, wide: wide),
                  ),
                ),
              ),
            if (small > 0)
              Positioned(
                left: 0,
                top: q > 0.5 ? 4 : 0,
                width: panel.width,
                height: _miniHeight,
                child: Opacity(opacity: small, child: _miniRow(t > 0.5)),
              ),
            Positioned.fromRect(
              rect: cover,
              child: IgnorePointer(
                child: ListenableBuilder(
                  listenable: _rest,
                  builder: (BuildContext context, Widget? child) =>
                      Transform.scale(
                        scale:
                            1 -
                            0.12 *
                                (1 - _rest.value) *
                                (t * (1 - q)).clamp(0.0, 1.0),
                        child: child,
                      ),
                  child: Cover(
                    album,
                    phase: _phase,
                    radius: lerpDouble(10, 20, (t * (1 - q)).clamp(0.0, 1.0))!,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The mini player, and the head of the queue.
  Widget _miniRow(bool head) => Row(
    children: <Widget>[
      const SizedBox(width: 60),
      Expanded(
        child: GlassPressable(
          onPressed: () => head ? _showQueue(false) : _expand(true),
          semanticsLabel:
              '${head ? 'Back to' : 'Open'} Now Playing: '
              '${_now.title}, ${_now.album.artist}',
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _Titles(_now.title, _now.album.artist, size: 15),
          ),
        ),
      ),
      _playButton(44, 28),
      RoundButton(
        icon: Icons.skip_next_rounded,
        label: 'Next title',
        onPressed: () => _skip(1),
      ),
      const SizedBox(width: 8),
    ],
  );

  Widget _playButton(double size, double icon, {Color? fill, Color? color}) =>
      ValueListenableBuilder<bool>(
        valueListenable: _playing,
        builder: (BuildContext context, bool on, _) => RoundButton(
          icon: on ? Icons.pause_rounded : Icons.play_arrow_rounded,
          label: on ? 'Pause' : 'Play',
          size: size,
          iconSize: icon,
          fill: fill,
          color: color,
          onPressed: () => _setPlaying(!on),
        ),
      );

  Widget _queueSheet() => GestureDetector(
    onVerticalDragUpdate: (DragUpdateDetails d) {
      _queue.stop();
      _queue.value = (_queue.value - d.primaryDelta! / _travel).clamp(0.0, 1.0);
    },
    onVerticalDragEnd: (DragEndDetails d) =>
        _showQueue((d.primaryVelocity ?? 0) < 300 && _queue.value > 0.6),
    child: GlassSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Queue', style: type(20, weight: 700)),
                ),
              ),
              RoundButton(
                icon: Icons.close_rounded,
                label: 'Close the queue',
                onPressed: () => _showQueue(false),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                for (int i = 0; i < tracks.length; i++)
                  _TrackRow(
                    tracks[i],
                    current: i == _track.value,
                    onPressed: () => _play(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// The large controls of Now Playing, laid out at their full size.
class _NowPlaying extends StatelessWidget {
  const _NowPlaying({
    required this.state,
    required this.cover,
    required this.wide,
  });

  final _MusicAppState state;
  final Rect cover;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Track now = state._now;
    final Color dim = AppleTheme.of(context).colors.secondaryLabel;
    final Widget controls = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        _Titles(now.title, now.album.artist, size: 22),
        const SizedBox(height: 12),
        ValueListenableBuilder<double>(
          valueListenable: state._position,
          builder: (BuildContext context, double at, _) => Column(
            children: <Widget>[
              GlassSlider(
                value: at.clamp(0, now.seconds.toDouble()),
                max: now.seconds.toDouble(),
                activeColor: const Color(0xFFF5F5F7),
                semanticsLabel: 'Position',
                onChanged: (double v) => state._position.value = v,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(clockText(at), style: type(12, color: dim)),
                  Text(
                    '-${clockText(now.seconds - at.floorToDouble())}',
                    style: type(12, color: dim),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            RoundButton(
              icon: Icons.skip_previous_rounded,
              label: 'Previous title',
              size: 56,
              iconSize: 36,
              onPressed: () => state._skip(-1),
            ),
            state._playButton(
              72,
              40,
              fill: const Color(0xFFF5F5F7),
              color: const Color(0xFF101014),
            ),
            RoundButton(
              icon: Icons.skip_next_rounded,
              label: 'Next title',
              size: 56,
              iconSize: 36,
              onPressed: () => state._skip(1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Icon(Icons.volume_mute_rounded, size: 18, color: dim),
            const SizedBox(width: 8),
            Expanded(
              child: ValueListenableBuilder<double>(
                valueListenable: state._volume,
                builder: (BuildContext context, double v, _) => GlassSlider(
                  value: v,
                  activeColor: const Color(0xFFF5F5F7),
                  semanticsLabel: 'Volume',
                  onChanged: (double next) => state._volume.value = next,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.volume_up_rounded, size: 18, color: dim),
          ],
        ),
      ],
    );
    return Stack(
      children: <Widget>[
        // The grabber.
        Positioned(
          top: 10,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: dim.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        Positioned(
          left: 8,
          top: 12,
          child: RoundButton(
            icon: Icons.keyboard_arrow_down_rounded,
            label: 'Close Now Playing',
            iconSize: 30,
            onPressed: () => state._expand(false),
          ),
        ),
        Positioned(
          right: 8,
          top: 12,
          child: RoundButton(
            icon: Icons.queue_music_rounded,
            label: 'Show the queue',
            onPressed: () => state._showQueue(true),
          ),
        ),
        Positioned(
          left: wide ? cover.right + 24 : 24,
          right: 24,
          top: wide ? 56 : cover.bottom + 8,
          bottom: 16,
          child: FittedBox(
            // A very short screen gets them smaller, never cut off.
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: wide
                  ? math.max(240, MediaQuery.sizeOf(context).width * 0.4)
                  : cover.width < 260
                  ? 272
                  : cover.left * 2 + cover.width - 48,
              child: controls,
            ),
          ),
        ),
      ],
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles(this.title, this.artist, {required this.size});

  final String title;
  final String artist;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: size > 18
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: type(size, weight: 700, height: 1.3),
      ),
      Text(
        artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: type(
          size > 18 ? 16 : 13,
          color: AppleTheme.of(context).colors.secondaryLabel,
          height: 1.3,
        ),
      ),
    ],
  );
}

class _TrackRow extends StatelessWidget {
  const _TrackRow(this.track, {required this.current, required this.onPressed});

  final Track track;
  final bool current;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color dim = AppleTheme.of(context).colors.secondaryLabel;
    return GlassPressable(
      onPressed: onPressed,
      semanticsLabel: 'Play ${track.title}, ${track.album.artist}',
      selected: current,
      radius: 12,
      fill: current ? const Color(0x24FFFFFF) : null,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: <Widget>[
          SizedBox.square(dimension: 44, child: Cover(track.album, radius: 8)),
          const SizedBox(width: 12),
          Expanded(child: _Titles(track.title, track.album.artist, size: 15)),
          const SizedBox(width: 8),
          if (current)
            const Icon(Icons.graphic_eq_rounded, size: 18)
          else
            Text(
              clockText(track.seconds.toDouble()),
              style: type(12, color: dim),
            ),
        ],
      ),
    );
  }
}

// What lies under the player: the records and their titles.
class _Library extends StatelessWidget {
  const _Library({
    required this.onPlay,
    required this.current,
    required this.playing,
  });

  final ValueChanged<int> onPlay;
  final ValueListenable<int> current;
  final ValueListenable<bool> playing;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final bool host = AppHost.backOf(context) != null;
    final Color dim = AppleTheme.of(context).colors.secondaryLabel;
    return ColoredBox(
      color: const Color(0xFF0C0C10),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final int columns = room.maxWidth < 600 ? 2 : 4;
          final double width =
              (room.maxWidth - 32 - (columns - 1) * 12) / columns;
          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              pad.top + (host ? 60 : 12),
              16,
              pad.bottom + _miniHeight + 32,
            ),
            children: <Widget>[
              Semantics(
                header: true,
                child: Text('Library', style: type(32, weight: 700)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (final Album a in albums)
                    SizedBox(
                      width: width,
                      child: GlassPressable(
                        onPressed: () => onPlay(
                          tracks.indexWhere((Track t) => t.album == a),
                        ),
                        semanticsLabel: 'Play ${a.title}, ${a.artist}',
                        radius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            SizedBox.square(
                              dimension: width,
                              child: Cover(a, radius: 16),
                            ),
                            const SizedBox(height: 6),
                            _Titles(a.title, a.artist, size: 14),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text('Titles', style: type(20, weight: 700)),
              ),
              const SizedBox(height: 4),
              Text(
                'No sound: the player only shows what it plays.',
                style: type(13, color: dim),
              ),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: current,
                builder: (BuildContext context, _) => Column(
                  children: <Widget>[
                    for (int i = 0; i < tracks.length; i++)
                      _TrackRow(
                        tracks[i],
                        current: i == current.value,
                        onPressed: () => onPlay(i),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
