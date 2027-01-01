/// A map of an invented city: it pans and zooms by drag, wheel and pinch, its streets bend
/// through the search bar and the route capsule, and a place comes with a sheet of three
/// heights.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart' hide Type;
import 'city.dart';
import 'shared.dart';

const double _minScale = 0.55;
const double _maxScale = 3;
const double _peek = 132;

class MapsApp extends StatefulWidget {
  const MapsApp({super.key});

  @override
  State<MapsApp> createState() => _MapsAppState();
}

class _MapsAppState extends State<MapsApp> with TickerProviderStateMixin {
  final ValueNotifier<Camera> _camera = ValueNotifier<Camera>(
    Camera(crossing(home.$1, home.$2), 1),
  );
  // The height of the sheet in pixels.
  late final AnimationController _sheet = AnimationController.unbounded(
    vsync: this,
    value: _peek,
  );
  late final AnimationController _drawn = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final Ticker _ticker = createTicker(_tick);
  final TextEditingController _query = TextEditingController();
  final FocusNode _search = FocusNode(debugLabel: 'search');
  final FocusNode _node = FocusNode(debugLabel: 'map');

  // Where the camera wants to be, and how fast it is going there: x, y and the log of
  // the scale.
  late Offset _to = _camera.value.center;
  late double _toZoom = 0;
  Offset _speed = Offset.zero;
  double _zoomSpeed = 0;
  Offset? _anchorAt;
  Offset _anchor = Offset.zero;
  Duration _last = Duration.zero;

  Size _size = const Size(390, 844);
  Place? _place;
  bool _going = false;
  bool _searching = false;
  int _detent = 0;
  double _startScale = 1;
  Offset _startWorld = Offset.zero;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (_search.hasFocus && !_searching) setState(() => _searching = true);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _camera.dispose();
    _sheet.dispose();
    _drawn.dispose();
    _query.dispose();
    _search.dispose();
    _node.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    double left = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    const double w = 2 * math.pi / 0.34;
    Offset at = _camera.value.center;
    double zoom = math.log(_camera.value.scale);
    while (left > 0) {
      final double dt = math.min(left, 1 / 120);
      left -= dt;
      _speed += ((_to - at) * (w * w) - _speed * (2 * w)) * dt;
      at += _speed * dt;
      _zoomSpeed += ((_toZoom - zoom) * w * w - _zoomSpeed * 2 * w) * dt;
      zoom += _zoomSpeed * dt;
    }
    final double scale = math.exp(zoom);
    final Offset? anchor = _anchorAt;
    if (anchor != null) {
      // Zooming around the pointer: what is under it stays there.
      at = _anchor - (anchor - _size.center(Offset.zero)) / scale;
      _to = _anchor - (anchor - _size.center(Offset.zero)) / math.exp(_toZoom);
      _speed = Offset.zero;
    }
    _camera.value = Camera(at, scale);
    if ((_to - at).distance * scale < 0.3 &&
        _speed.distance * scale < 3 &&
        (_toZoom - zoom).abs() < 0.002 &&
        _zoomSpeed.abs() < 0.02) {
      _anchorAt = null;
      _ticker.stop();
    }
  }

  static Offset _inside(Offset at) => Offset(
    at.dx.clamp(0.0, citySize.width),
    at.dy.clamp(0.0, citySize.height),
  );

  // Sends the camera somewhere, gliding.
  void _fly({Offset? center, double? scale, Offset? around}) {
    final Camera now = _camera.value;
    _toZoom = math.log(
      (scale ?? math.exp(_toZoom)).clamp(_minScale, _maxScale),
    );
    if (center != null) _to = _inside(center);
    _anchorAt = around;
    if (around != null) _anchor = now.toWorld(around, _size);
    if (Motion.calm(context)) {
      final double s = math.exp(_toZoom);
      if (around != null) {
        _to = _anchor - (around - _size.center(Offset.zero)) / s;
      }
      _camera.value = Camera(_to, s);
      _anchorAt = null;
      return;
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _stop() {
    _ticker.stop();
    _to = _camera.value.center;
    _toZoom = math.log(_camera.value.scale);
    _speed = Offset.zero;
    _zoomSpeed = 0;
    _anchorAt = null;
  }

  void _grab(ScaleStartDetails d) {
    _stop();
    _startScale = _camera.value.scale;
    _startWorld = _camera.value.toWorld(d.localFocalPoint, _size);
    _node.requestFocus();
    if (_searching) _endSearch();
  }

  void _move(ScaleUpdateDetails d) {
    final double scale = (_startScale * d.scale).clamp(_minScale, _maxScale);
    final Offset at = _inside(
      _startWorld - (d.localFocalPoint - _size.center(Offset.zero)) / scale,
    );
    _camera.value = Camera(at, scale);
    _to = at;
    _toZoom = math.log(scale);
  }

  void _fling(ScaleEndDetails d) {
    final Offset v = d.velocity.pixelsPerSecond / _camera.value.scale;
    if (v.distance < 40 || Motion.calm(context)) return;
    _speed = -v;
    _fly(center: _camera.value.center - v * 0.16);
  }

  void _signal(PointerSignalEvent e) {
    final double factor;
    if (e is PointerScrollEvent) {
      factor = math.exp(-e.scrollDelta.dy / 320);
    } else if (e is PointerScaleEvent) {
      factor = e.scale;
    } else {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(e, (_) {
      _fly(scale: math.exp(_toZoom) * factor, around: e.localPosition);
    });
  }

  double get _half => _size.height * 0.46;
  double get _full => _size.height - MediaQuery.paddingOf(context).top - 72;
  double _heightOf(int detent) => <double>[_peek, _half, _full][detent];

  void _rest(int detent, {double velocity = 0}) {
    setState(() => _detent = detent);
    _sheet.springTo(context, _heightOf(detent), velocity: velocity);
  }

  void _choose(Place place) {
    setState(() {
      _place = place;
      _going = false;
    });
    _endSearch();
    final List<Offset> way = routeTo(place);
    Rect box = Rect.fromPoints(way.first, way.last);
    for (final Offset p in way) {
      box = box.expandToInclude(Rect.fromCircle(center: p, radius: 1));
    }
    // All of the route between the search bar and the capsule above the sheet.
    final double top = MediaQuery.paddingOf(context).top + 100;
    final double bottom = _size.height - _half - 100;
    final double scale = math
        .min(
          (_size.width - 140) / math.max(box.width, 1),
          math.max(bottom - top, 100) / math.max(box.height, 1),
        )
        .clamp(_minScale, 1.5);
    _fly(
      center:
          box.center +
          Offset(0, (_size.height / 2 - (top + bottom) / 2) / scale),
      scale: scale,
    );
    _rest(1);
    if (Motion.calm(context)) {
      _drawn.value = 1;
    } else {
      _drawn.value = 0;
      _drawn.springTo(context, 1, spring: const Springy(0.5, 1));
    }
  }

  void _clear() {
    setState(() {
      _place = null;
      _going = false;
    });
    _rest(0);
  }

  void _endSearch() {
    _query.clear();
    _search.unfocus();
    _node.requestFocus();
    if (_searching) setState(() => _searching = false);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (_searching) {
        _endSearch();
      } else if (_place != null) {
        _clear();
      } else {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    // The other keys are for the map itself, not for the search or a button.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final double step = 80 / _camera.value.scale;
    final Offset? by = switch (key) {
      LogicalKeyboardKey.arrowLeft => Offset(-step, 0),
      LogicalKeyboardKey.arrowRight => Offset(step, 0),
      LogicalKeyboardKey.arrowUp => Offset(0, -step),
      LogicalKeyboardKey.arrowDown => Offset(0, step),
      _ => null,
    };
    if (by != null) {
      _fly(center: _to + by);
    } else if (event.character == '+' || event.character == '=') {
      _zoom(1.4);
    } else if (event.character == '-') {
      _zoom(1 / 1.4);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _zoom(double by) =>
      _fly(scale: math.exp(_toZoom) * by, around: _size.center(Offset.zero));

  void _locate() => _fly(center: crossing(home.$1, home.$2), scale: 1.2);

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final MapStyle style = brightness == Brightness.dark
        ? MapStyle.night
        : MapStyle.day;
    return AppSurface(
      brightness: brightness,
      child: Focus(
        focusNode: _node,
        onKeyEvent: _key,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) {
            _size = room.biggest;
            final EdgeInsets pad = MediaQuery.paddingOf(context);
            final bool back = AppHost.backOf(context) != null;
            final double top = pad.top + 8;
            final MediaQueryData media = MediaQuery.of(context);
            return GlassScene(
              background: Semantics(
                container: true,
                image: true,
                label:
                    'Map of an invented city. Arrows move it, plus and minus zoom.',
                onTap: _node.requestFocus,
                child: Listener(
                  onPointerSignal: _signal,
                  // A smaller slop, so that a finger that moves the map is not taken
                  // by a page that scrolls around it.
                  child: MediaQuery(
                    data: media.copyWith(
                      gestureSettings: const DeviceGestureSettings(
                        touchSlop: 8,
                      ),
                    ),
                    child: Builder(
                      builder: (BuildContext context) => GestureDetector(
                        onScaleStart: _grab,
                        onScaleUpdate: _move,
                        onScaleEnd: _fling,
                        onDoubleTapDown: (TapDownDetails d) => _fly(
                          scale: math.exp(_toZoom) * 1.7,
                          around: d.localPosition,
                        ),
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: CityPainter(
                              camera: _camera,
                              style: style,
                              route: _place == null ? null : routeTo(_place!),
                              drawn: _drawn,
                              selected: _place,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(left: 12, top: top, child: const BackGlass()),
                  Positioned(
                    left: back ? 68 : 12,
                    right: 12,
                    top: top,
                    child: GlassSearchBar(
                      controller: _query,
                      focusNode: _search,
                      placeholder: 'Search places',
                      onChanged: (_) => setState(() => _searching = true),
                      onSubmitted: (_) {
                        final List<Place> found = _found();
                        if (found.isNotEmpty) _choose(found.first);
                      },
                    ),
                  ),
                  if (!_searching)
                    Positioned(
                      right: 12,
                      top: top + 60,
                      child: GlassButtonGroup(
                        axis: Axis.vertical,
                        items: <GlassToolbarItem>[
                          GlassToolbarItem(
                            icon: const Icon(Icons.add_rounded),
                            semanticsLabel: 'Zoom in',
                            onPressed: () => _zoom(1.5),
                          ),
                          GlassToolbarItem(
                            icon: const Icon(Icons.remove_rounded),
                            semanticsLabel: 'Zoom out',
                            onPressed: () => _zoom(1 / 1.5),
                          ),
                          GlassToolbarItem(
                            icon: const Icon(Icons.near_me_rounded),
                            semanticsLabel: 'My position',
                            onPressed: _locate,
                          ),
                        ],
                      ),
                    ),
                  if (_searching)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: top + 56,
                      child: TextFieldTapRegion(child: _results()),
                    )
                  else
                    ListenableBuilder(
                      listenable: _sheet,
                      builder: (BuildContext context, _) => _bottom(pad),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Place> _found() {
    final String q = _query.text.trim().toLowerCase();
    return <Place>[
      for (final Place p in places)
        if ('${p.name} ${p.kind}'.toLowerCase().contains(q)) p,
    ];
  }

  Widget _results() {
    final List<Place> found = _found();
    return GlassSheet(
      showGrabber: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(120, _size.height * 0.52),
        ),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: <Widget>[
            if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Nothing by that name. Try “café” or “park”.',
                  style: type(14),
                ),
              ),
            for (final Place p in found)
              _PlaceRow(p, onPressed: () => _choose(p)),
          ],
        ),
      ),
    );
  }

  // The sheet, and the capsule of the route above it. One layer of the stack.
  Widget _bottom(EdgeInsets pad) {
    final double height = _sheet.value;
    final Place? place = _place;
    final double gone = ((height - _half) / (_full - _half)).clamp(0.0, 1.0);
    return Positioned.fill(
      child: Stack(
        children: <Widget>[
          if (place != null && gone < 1)
            Positioned(
              left: 16,
              right: 16,
              bottom: height + 16 + math.max(pad.bottom - 8, 0),
              child: Center(child: _capsule(place, 1 - gone)),
            ),
          Positioned(
            left: 8,
            right: 8,
            bottom: math.max(pad.bottom - 8, 8),
            height: math.max(height, 90),
            child: GestureDetector(
              onVerticalDragUpdate: (DragUpdateDetails d) {
                _sheet.stop();
                _sheet.value = (_sheet.value - d.primaryDelta!).clamp(
                  _peek - 24,
                  _full + 16,
                );
              },
              onVerticalDragEnd: (DragEndDetails d) {
                final double speed = -(d.primaryVelocity ?? 0);
                // Where it would come to, and the nearest height there.
                final double to = _sheet.value + speed * 0.18;
                int best = 0;
                for (int i = 1; i < 3; i++) {
                  if ((_heightOf(i) - to).abs() <
                      (_heightOf(best) - to).abs()) {
                    best = i;
                  }
                }
                _rest(best, velocity: speed);
              },
              child: GlassSheet(showGrabber: false, child: _sheetBody(place)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _capsule(Place place, double presence) {
    final List<Offset> way = routeTo(place);
    final int minutes = math.max(1, (metres(way) / 80).round());
    return GlassSurface(
      borderRadius: Round.pill,
      presence: presence,
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: Opacity(
        opacity: presence,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.directions_walk_rounded, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$minutes min · ${(metres(way) / 1000).toStringAsFixed(1)} km',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type(16, weight: 700),
              ),
            ),
            const SizedBox(width: 16),
            GlassPressable(
              onPressed: () {
                setState(() => _going = !_going);
                if (_going) {
                  _rest(0);
                  _fly(center: crossing(home.$1, home.$2), scale: 1.8);
                }
              },
              fill: Color(_going ? 0xFFB4232F : 0xFF0066D6),
              radius: Round.pill,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _going ? 'End' : 'Go',
                style: type(16, weight: 700, color: const Color(0xFFFFFFFF)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetBody(Place? place) {
    final Color dim = AppleTheme.of(context).colors.secondaryLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: SizedBox(
            width: 120,
            height: 20,
            child: GlassPressable(
              onPressed: () => _rest((_detent + 1) % 3),
              semanticsLabel: 'Change the height of the sheet',
              minSize: 20,
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: dim,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            // Only the tallest sheet scrolls; below it a drag moves the sheet.
            physics: _detent == 2 ? null : const NeverScrollableScrollPhysics(),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            place?.name ?? 'Nearby',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type(20, weight: 700),
                          ),
                        ),
                        Text(
                          place?.kind ?? '${places.length} places',
                          style: type(13, color: dim),
                        ),
                      ],
                    ),
                  ),
                  if (place != null)
                    RoundButton(
                      icon: Icons.close_rounded,
                      label: 'Close the place',
                      onPressed: _clear,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (place != null) ...<Widget>[
                Text(place.note, style: type(15)),
                const SizedBox(height: 16),
                Text('Also nearby', style: type(15, weight: 700)),
                const SizedBox(height: 4),
              ],
              for (final Place p in places)
                if (p != place) _PlaceRow(p, onPressed: () => _choose(p)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow(this.place, {required this.onPressed});

  final Place place;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color dim = AppleTheme.of(context).colors.secondaryLabel;
    return GlassPressable(
      onPressed: onPressed,
      semanticsLabel: '${place.name}, ${place.kind}',
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFF7B38C9),
              shape: BoxShape.circle,
            ),
            child: Icon(place.icon, size: 20, color: const Color(0xFFFFFFFF)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type(15, weight: 600),
                ),
                Text(
                  place.kind,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type(12, color: dim),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
