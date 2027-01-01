import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'backgrounds.dart';

/// At most [most] backgrounds move at once: the ones that show the most.
class _Director {
  static const int most = 2;
  static final Map<_MovingWallpaperState, double> _asks =
      <_MovingWallpaperState, double>{};

  static void ask(_MovingWallpaperState view, double weight) {
    if (weight <= 0) {
      if (_asks.remove(view) == null) {
        view._allow(false);
        return;
      }
      view._allow(false);
    } else {
      if (_asks[view] == weight) return;
      _asks[view] = weight;
    }
    final List<_MovingWallpaperState> order = _asks.keys.toList()
      ..sort(
        (_MovingWallpaperState a, _MovingWallpaperState b) =>
            _asks[b]!.compareTo(_asks[a]!),
      );
    for (int i = 0; i < order.length; i++) {
      order[i]._allow(i < most);
    }
  }
}

/// A background that moves while it is on the screen.
///
/// It stands still off screen, on a page that is covered, with animations turned off and when
/// [playing] is false. A still one shows [Wallpaper.still] the first time, and the moment it
/// stopped at afterwards.
class MovingWallpaper extends StatefulWidget {
  const MovingWallpaper({
    super.key,
    required this.wallpaper,
    this.playing = true,
    this.priority = 1,
    this.speed = 1,
    this.pointer,
    this.phase = 0,
  });

  final Wallpaper wallpaper;
  final bool playing;

  /// Seconds added to its time, so that neighbours with one wallpaper differ.
  final double phase;

  /// How fast it moves, 1 as it was made.
  final double speed;

  /// Ranks it among the others on the screen; more wins.
  final double priority;

  /// Where the pointer is, from -1 to 1.
  final ValueNotifier<Offset>? pointer;

  @override
  State<MovingWallpaper> createState() => _MovingWallpaperState();
}

class _MovingWallpaperState extends State<MovingWallpaper>
    with SingleTickerProviderStateMixin {
  late final ValueNotifier<WallpaperMoment> _moment = ValueNotifier(
    WallpaperMoment(widget.wallpaper.still + widget.phase),
  );
  late final Ticker _ticker;
  ScrollPosition? _scroll;
  Duration _last = Duration.zero;
  bool _allowed = false;
  bool _calm = false;
  bool _started = false;
  // The mean time between frames; a slow machine gets every second frame of the movement.
  double _frame = 1 / 60;
  bool _half = false;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  void _tick(Duration now) {
    // Only as fast as the frames come, so that a pause does not make it jump.
    final double passed = (now - _last).inMicroseconds / 1e6;
    if (passed > 0 && passed < 0.2) _frame += (passed - _frame) * 0.1;
    if (_frame > 0.020) {
      _half = !_half;
      if (_half) return;
    }
    final double dt = passed.clamp(0.0, 0.05);
    _last = now;
    final WallpaperMoment old = _moment.value;
    final Offset to = widget.pointer?.value ?? Offset.zero;
    _moment.value = WallpaperMoment(
      old.seconds + dt * widget.speed,
      Offset.lerp(old.pointer, to, (dt * 3).clamp(0.0, 1.0))!,
    );
  }

  void _allow(bool allowed) {
    _allowed = allowed;
    _run();
  }

  void _run() {
    if (!mounted) return;
    if (_allowed && !_calm) {
      if (_ticker.isActive) return;
      if (!_started) {
        _started = true;
        _moment.value = WallpaperMoment(
          widget.wallpaper.still +
              widget.phase +
              wallpaperClock.elapsedMicroseconds / 1e6,
        );
      }
      _last = Duration.zero;
      _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  // How much of it shows, once the layout is done.
  void _look() {
    if (!mounted || _gone) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    double weight = 0;
    if (widget.playing && !_calm && TickerMode.valuesOf(context).enabled) {
      final Rect on = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      final Rect screen = Offset.zero & MediaQuery.sizeOf(context);
      final Rect seen = on.intersect(screen);
      if (seen.width > 0 && seen.height > 0) {
        // The nearer the middle, the more it counts.
        final double middle =
            1 - (seen.center.dy - screen.center.dy).abs() / screen.height;
        // Coarse, so that scrolling does not sort again in every frame.
        weight =
            widget.priority *
            ((seen.width * seen.height * middle) / 20000).ceilToDouble();
      }
    }
    _Director.ask(this, weight);
  }

  void _lookSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    _look();
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    TickerMode.valuesOf(context);
    final ScrollPosition? scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_look);
      _scroll = scroll?..addListener(_look);
    }
    _run();
    _lookSoon();
  }

  @override
  void didUpdateWidget(MovingWallpaper old) {
    super.didUpdateWidget(old);
    if (old.wallpaper != widget.wallpaper && !_ticker.isActive) {
      _started = false;
      _moment.value = WallpaperMoment(widget.wallpaper.still + widget.phase);
    }
    if (old.playing != widget.playing || old.priority != widget.priority) {
      _lookSoon();
    }
  }

  @override
  void activate() {
    super.activate();
    _gone = false;
    _lookSoon();
  }

  @override
  void deactivate() {
    _gone = true;
    _Director.ask(this, 0);
    super.deactivate();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_look);
    _Director._asks.remove(this);
    _ticker.dispose();
    _moment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: WallpaperPainter(
        widget.wallpaper,
        _moment,
        MediaQuery.devicePixelRatioOf(context),
        light: Theme.of(context).brightness == Brightness.light,
      ),
    ),
  );
}
