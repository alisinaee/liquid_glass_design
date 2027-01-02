/// The stage of the studio: the glass as it is set, to be taken hold of. Glasses are dragged,
/// thrown and pulled into each other, sized at their corners, lit by a sun that is dragged
/// around, wiped to a plain blur and looked at through a loupe.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../backgrounds/player.dart';
import '../controls/rows.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';
import 'model.dart';
import 'state.dart';
import 'subjects.dart';

/// How the design of a state lies in the free part of the stage.
@immutable
class StageMap {
  factory StageMap(Rect area) => StageMap._(
    area,
    math.min(area.width / 560, area.height / 280).clamp(0.22, 1.3),
  );

  const StageMap._(this.area, this.scale);

  /// The part of the stage that nothing covers.
  final Rect area;
  final double scale;

  /// Where [p] is drawn. It never leaves the free part, whatever an address says.
  Rect rect(Piece p) {
    final double w = math.min(p.width * scale, area.width);
    final double h = math.min(p.height * scale, area.height);
    final Offset at = area.center + Offset(p.x, p.y) * scale;
    return Rect.fromLTWH(
      (at.dx - w / 2).clamp(area.left, area.right - w),
      (at.dy - h / 2).clamp(area.top, area.bottom - h),
      w,
      h,
    );
  }

  /// How far the middle of [p] can go from the middle, in design pixels.
  Offset reach(Piece p) => Offset(
    math.max(0, area.width / scale - p.width) / 2,
    math.max(0, area.height / scale - p.height) / 2,
  );

  /// [p] with its middle kept in the free part.
  Piece keep(Piece p) {
    final Offset r = reach(p);
    return p.copyWith(x: p.x.clamp(-r.dx, r.dx), y: p.y.clamp(-r.dy, r.dy));
  }
}

class StudioStage extends StatefulWidget {
  const StudioStage({
    super.key,
    required this.model,
    required this.handles,
    required this.insets,
    required this.toolbarTop,
  });

  final StudioModel model;

  /// Whether the corners of the chosen glass can be dragged.
  final ValueNotifier<StudioTab> handles;

  /// What covers the stage: bars and the sheet of a phone.
  final ValueNotifier<EdgeInsets> insets;

  /// Where the toolbar is, from the top. Without one it is at the bottom.
  final double? toolbarTop;

  @override
  State<StudioStage> createState() => _StudioStageState();
}

class _StudioStageState extends State<StudioStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final List<FocusNode> _nodes = <FocusNode>[
    for (int i = 0; i < StudioState.spare.length; i++)
      FocusNode(debugLabel: 'Glass ${i + 1}'),
  ];
  final Map<int, Offset> _flying = <int, Offset>{};
  Duration _last = Duration.zero;
  StageMap _map = StageMap(const Rect.fromLTWH(0, 0, 620, 330));

  StudioModel get model => widget.model;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_fly);
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  // A thrown glass slows down and comes back from the edges.
  void _fly(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    StudioState state = model.state;
    for (final int i in _flying.keys.toList()) {
      if (i >= state.pieces.length) {
        _flying.remove(i);
        continue;
      }
      Offset v = _flying[i]!;
      final Piece p = state.pieces[i];
      final Offset r = _map.reach(p);
      double x = p.x + v.dx * dt;
      double y = p.y + v.dy * dt;
      if (x.abs() > r.dx) {
        x = x.clamp(-r.dx, r.dx);
        v = Offset(-v.dx * 0.6, v.dy);
      }
      if (y.abs() > r.dy) {
        y = y.clamp(-r.dy, r.dy);
        v = Offset(v.dx, -v.dy * 0.6);
      }
      v *= math.exp(-4 * dt);
      state = state.withPiece(i, p.copyWith(x: x, y: y));
      v.distance < 24 ? _flying.remove(i) : _flying[i] = v;
    }
    model.change(state);
    if (_flying.isEmpty) _ticker.stop();
  }

  void _throw(int i, Offset velocity) {
    if (Motion.calm(context) || velocity.distance < 120) {
      model.commit();
      return;
    }
    _flying[i] = velocity / _map.scale;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _grab(int i) {
    _flying.remove(i);
    model.selected = i;
    _nodes[i].requestFocus();
  }

  KeyEventResult _key(int i, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final double step = HardwareKeyboard.instance.isShiftPressed ? 40 : 8;
    final Offset? by = <LogicalKeyboardKey, Offset>{
      LogicalKeyboardKey.arrowLeft: Offset(-step, 0),
      LogicalKeyboardKey.arrowRight: Offset(step, 0),
      LogicalKeyboardKey.arrowUp: Offset(0, -step),
      LogicalKeyboardKey.arrowDown: Offset(0, step),
    }[event.logicalKey];
    if (by == null || i >= model.state.pieces.length) {
      return KeyEventResult.ignored;
    }
    final Piece p = model.state.pieces[i];
    model.change(
      model.state.withPiece(
        i,
        _map.keep(p.copyWith(x: p.x + by.dx, y: p.y + by.dy)),
      ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Brightness page = Theme.of(context).brightness;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final Size size = room.biggest;
        final Widget child = ValueListenableBuilder<EdgeInsets>(
          valueListenable: widget.insets,
          builder: (BuildContext context, EdgeInsets insets, _) {
            final Rect area = insets.deflateRect(Offset.zero & size);
            _map = StageMap(
              Rect.fromLTWH(
                area.left,
                area.top,
                math.max(40, area.width),
                math.max(40, area.height),
              ),
            );
            return _layers(context, size);
          },
        );
        return Select<(String, double, bool)>(
          model: model,
          select: () =>
              (model.state.wallpaper, model.state.speed, model.state.playing),
          builder: (BuildContext context, (String, double, bool) scene) {
            final Wallpaper wallpaper = wallpaperOf(scene.$1);
            final AppleThemeData theme = stageTheme(wallpaper, page);
            final MediaQueryData media = MediaQuery.of(context);
            Widget sharp(Widget child) => MediaQuery(data: media, child: child);
            return AppleTheme(
              data: theme,
              child: DefaultTextStyle.merge(
                style: type(13, color: theme.colors.label),
                // The glass reads a picture of the background in every frame of its
                // movement. One of the whole stage is taken at one pixel for each
                // logical one: a quarter of the work on a sharp screen.
                child: MediaQuery(
                  data: media.copyWith(devicePixelRatio: 1),
                  child: GlassScene(
                    background: sharp(
                      MovingWallpaper(
                        wallpaper: wallpaper,
                        speed: scene.$2,
                        playing: scene.$3,
                        priority: 8,
                      ),
                    ),
                    child: sharp(child),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _layers(BuildContext context, Size size) {
    final StageMap map = _map;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: <Widget>[
        // The glass, right of the wipe line if there is one.
        RepaintBoundary(
          child: ListenableBuilder(
            listenable: model,
            builder: (BuildContext context, _) {
              final StudioState state = model.state;
              if (state.subject != StudioSubject.shapes) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    map.area.left,
                    map.area.top,
                    math.max(0, size.width - map.area.right),
                    math.max(0, size.height - map.area.bottom),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      // No bigger than one and a half times as it was drawn.
                      constraints: BoxConstraints.loose(
                        subjectSizes[state.subject]! * 1.5,
                      ),
                      child: FittedBox(child: SubjectView(state: state)),
                    ),
                  ),
                );
              }
              final Widget glass = _Glasses(state: state, map: map);
              final double? wipe = state.wipe;
              if (wipe == null) return glass;
              final double x = map.area.left + map.area.width * wipe;
              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ClipRect(clipper: _Side(x, left: false), child: glass),
                  ClipRect(
                    clipper: _Side(x, left: true),
                    child: _Plain(state: state, map: map),
                  ),
                ],
              );
            },
          ),
        ),
        // The sun and the orbit it is on.
        _Sun(model: model, map: map),
        // What is taken hold of: one for each glass, and its corners.
        ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[model, widget.handles]),
          builder: (BuildContext context, _) {
            final StudioState state = model.state;
            final int chosen = model.selected;
            // A piece of UI is used, not dragged.
            if (state.subject != StudioSubject.shapes) {
              return const SizedBox.shrink();
            }
            return Stack(
              children: <Widget>[
                for (int i = 0; i < state.pieces.length; i++)
                  Positioned.fromRect(
                    key: ValueKey<int>(i),
                    rect: map.rect(state.pieces[i]),
                    child: _Grip(
                      index: i,
                      node: _nodes[i],
                      piece: state.pieces[i],
                      selected: i == chosen && state.pieces.length > 1,
                      onGrab: () => _grab(i),
                      onKey: (KeyEvent e) => _key(i, e),
                      onDrag: (Offset by) {
                        if (i >= model.state.pieces.length) return;
                        final Piece p = map.keep(model.state.pieces[i]);
                        model.change(
                          model.state.withPiece(
                            i,
                            map.keep(
                              p.copyWith(
                                x: p.x + by.dx / map.scale,
                                y: p.y + by.dy / map.scale,
                              ),
                            ),
                          ),
                        );
                      },
                      onRelease: (Offset velocity) => _throw(i, velocity),
                    ),
                  ),
                if (widget.handles.value == StudioTab.adjust)
                  ..._corners(map, state.pieces[chosen]),
              ],
            );
          },
        ),
        _Wipe(model: model, map: map),
        _Loupe(model: model, map: map),
        PositionedDirectional(
          start: Gap.xs,
          end: Gap.xs,
          top: widget.toolbarTop,
          bottom: widget.toolbarTop == null ? Gap.m : null,
          child: Center(
            child: _Toolbar(
              model: model,
              room: size.width - 2 * Gap.xs,
              short: size.height < 420,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _corners(StageMap map, Piece piece) {
    final Rect r = map.rect(piece);
    return <Widget>[
      for (final (String name, Alignment a) in const <(String, Alignment)>[
        ('top left', Alignment.topLeft),
        ('top right', Alignment.topRight),
        ('bottom left', Alignment.bottomLeft),
        ('bottom right', Alignment.bottomRight),
      ])
        Positioned.fromRect(
          key: ValueKey<String>(name),
          rect: Rect.fromCircle(center: a.withinRect(r), radius: 22),
          child: Semantics(
            label: 'Resize at the $name corner',
            child: MouseRegion(
              cursor: a.x == a.y
                  ? SystemMouseCursors.resizeUpLeftDownRight
                  : SystemMouseCursors.resizeUpRightDownLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (DragUpdateDetails d) {
                  // The middle stays, so both sides go with the corner.
                  final RenderBox box =
                      context.findRenderObject()! as RenderBox;
                  final Offset from =
                      box.globalToLocal(d.globalPosition) - r.center;
                  model.setPiece(
                    model.piece.copyWith(
                      width: from.dx.abs() * 2 / map.scale,
                      height: from.dy.abs() * 2 / map.scale,
                    ),
                  );
                },
                onPanEnd: (_) => model.commit(),
                child: const Center(child: _Dot(14)),
              ),
            ),
          ),
        ),
    ];
  }
}

/// The glasses as the code of the studio makes them.
class _Glasses extends StatelessWidget {
  const _Glasses({required this.state, required this.map});

  final StudioState state;
  final StageMap map;

  @override
  Widget build(BuildContext context) {
    final Widget glasses = Stack(
      children: <Widget>[
        for (int i = 0; i < state.pieces.length; i++)
          Positioned.fromRect(
            key: ValueKey<int>(i),
            rect: map.rect(state.pieces[i]),
            child: GlassSurface(
              glassId: i,
              spec: state.spec,
              borderRadius: state.radius * map.scale,
              cornerExponent: state.spec.cornerExponent,
              tint: state.tint == 0 ? null : Color(state.tint),
              child: const SizedBox.expand(),
            ),
          ),
      ],
    );
    if (!state.merges) return glasses;
    return GlassMerge(
      spacing: state.spacing * map.scale,
      spec: state.spec,
      child: glasses,
    );
  }
}

/// The same shapes as a plain blur: what there was before Liquid Glass.
class _Plain extends StatelessWidget {
  const _Plain({required this.state, required this.map});

  final StudioState state;
  final StageMap map;

  @override
  Widget build(BuildContext context) {
    final double sigma = math.max(state.spec.blurSigma, 12);
    final double tint = state.spec.tint;
    final Color veil = (tint < 0 ? Colors.black : Colors.white).withValues(
      alpha: (tint.abs() * 0.6).clamp(0.08, 0.6),
    );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          children: <Widget>[
            for (final Piece p in state.pieces)
              Positioned.fromRect(
                rect: map.rect(p),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: SuperellipseBorder(
                      radius: state.radius * map.scale,
                      cornerExponent: state.spec.cornerExponent,
                    ),
                  ),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: ColoredBox(
                      color: state.tint == 0
                          ? veil
                          : Color.alphaBlend(Color(state.tint), veil),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Side extends CustomClipper<Rect> {
  const _Side(this.at, {required this.left});

  final double at;
  final bool left;

  @override
  Rect getClip(Size size) => left
      ? Rect.fromLTRB(0, 0, at, size.height)
      : Rect.fromLTRB(at, 0, size.width, size.height);

  @override
  bool shouldReclip(_Side old) => old.at != at || old.left != left;
}

class _Dot extends StatelessWidget {
  const _Dot(this.size, {this.child});

  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// The hold on one glass: dragged and thrown with the pointer, moved with the arrow keys.
class _Grip extends StatefulWidget {
  const _Grip({
    required this.index,
    required this.node,
    required this.piece,
    required this.selected,
    required this.onGrab,
    required this.onKey,
    required this.onDrag,
    required this.onRelease,
  });

  final int index;
  final FocusNode node;
  final Piece piece;
  final bool selected;
  final VoidCallback onGrab;
  final KeyEventResult Function(KeyEvent event) onKey;
  final ValueChanged<Offset> onDrag;
  final ValueChanged<Offset> onRelease;

  @override
  State<_Grip> createState() => _GripState();
}

class _GripState extends State<_Grip> {
  // Marked clearly for the keyboard, and quietly under a mouse. Never with an outline: the
  // glasses may have flowed into one shape, and a line around one of them looks like another
  // layer of glass.
  bool _keys = false;
  bool _over = false;
  bool _down = false;
  // The focus that a press gives is not the keyboard's.
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Piece p = widget.piece;
    return Semantics(
      container: true,
      label:
          'Glass ${widget.index + 1}, ${p.width.round()} by ${p.height.round()}. '
          'Arrow keys move it.',
      selected: widget.selected,
      onTap: widget.onGrab,
      child: Focus(
        focusNode: widget.node,
        onFocusChange: (bool focused) {
          if (focused && !_pressed) widget.onGrab();
          setState(() => _keys = focused && !_pressed);
          if (!focused) _pressed = false;
        },
        onKeyEvent: (_, KeyEvent e) {
          if (!_keys) setState(() => _keys = true);
          return widget.onKey(e);
        },
        child: MouseRegion(
          cursor: _down ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
          onEnter: (_) => setState(() => _over = true),
          onExit: (_) => setState(() => _over = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onPanDown: (_) {
              setState(() {
                _down = true;
                _pressed = true;
                _keys = false;
              });
              widget.onGrab();
            },
            onPanUpdate: (DragUpdateDetails d) => widget.onDrag(d.delta),
            onPanEnd: (DragEndDetails d) {
              setState(() => _down = false);
              widget.onRelease(d.velocity.pixelsPerSecond);
            },
            onPanCancel: () => setState(() => _down = false),
            child: AnimatedOpacity(
              key: const ValueKey<String>('marks'),
              opacity: _keys
                  ? 1
                  : _over && !_down && widget.selected
                  ? 0.6
                  : 0,
              duration: Motion.calm(context) ? Duration.zero : Motion.base,
              child: CustomPaint(
                painter: _Marks(strong: _keys),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four short marks in the middle of the sides of a glass.
class _Marks extends CustomPainter {
  const _Marks({required this.strong});

  final bool strong;

  @override
  void paint(Canvas canvas, Size size) {
    final double long = strong ? 22 : 14, thick = strong ? 5 : 3;
    final double w = size.width, h = size.height;
    for (final (Offset at, bool flat) in <(Offset, bool)>[
      (Offset(w / 2, thick), true),
      (Offset(w / 2, h - thick), true),
      (Offset(thick, h / 2), false),
      (Offset(w - thick, h / 2), false),
    ]) {
      final RRect mark = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: at,
          width: flat ? long : thick,
          height: flat ? thick : long,
        ),
        Radius.circular(thick),
      );
      // Dark around light, to show on any wallpaper.
      canvas
        ..drawRRect(
          mark.inflate(strong ? 1.5 : 1),
          Paint()..color = const Color(0x99000000),
        )
        ..drawRRect(mark, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_Marks old) => old.strong != strong;
}

/// The light as a handle on an orbit around the stage.
class _Sun extends StatefulWidget {
  const _Sun({required this.model, required this.map});

  final StudioModel model;
  final StageMap map;

  @override
  State<_Sun> createState() => _SunState();
}

class _SunState extends State<_Sun> {
  bool _over = false;
  bool _dragged = false;
  bool _focused = false;

  StudioModel get model => widget.model;
  StageMap get map => widget.map;

  @override
  Widget build(BuildContext context) {
    // No room for an orbit over the open sheet of a phone.
    if (map.area.height < 150) return const SizedBox.shrink();
    final Offset centre = map.area.center;
    final double radius = math.min(map.area.width, map.area.height) / 2 - 24;
    return Select<double>(
      model: model,
      select: () => model.state.spec.lightAngleDegrees,
      builder: (BuildContext context, double angle) {
        final double a = angle * math.pi / 180;
        final Offset at = centre + Offset(math.sin(a), -math.cos(a)) * radius;
        void turn(double degrees) {
          final SpecParam p = specParam('lightAngleDegrees');
          model.change(
            model.state.copyWith(
              spec: p.put(model.state.spec, p.round(degrees % 360)),
            ),
          );
        }

        return Stack(
          children: <Widget>[
            if (_over || _dragged || _focused)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _Orbit(
                      centre,
                      radius,
                      a,
                      // Read against the wallpaper, whichever side of it shows.
                      wallpaperOf(
                        model.state.wallpaper,
                      ).on(Theme.of(context).brightness),
                    ),
                  ),
                ),
              ),
            Positioned.fromRect(
              rect: Rect.fromCircle(center: at, radius: 22),
              child: Semantics(
                slider: true,
                label: 'Light angle',
                value: '${angle.round()} degrees',
                increasedValue: '${(angle + 5).round() % 360} degrees',
                decreasedValue: '${(angle - 5).round() % 360} degrees',
                onIncrease: () => turn(angle + 5),
                onDecrease: () => turn(angle - 5),
                child: Focus(
                  onFocusChange: (bool v) => setState(() => _focused = v),
                  onKeyEvent: (_, KeyEvent e) {
                    if (e is KeyUpEvent) return KeyEventResult.ignored;
                    final int by = switch (e.logicalKey) {
                      LogicalKeyboardKey.arrowRight ||
                      LogicalKeyboardKey.arrowDown => 5,
                      LogicalKeyboardKey.arrowLeft ||
                      LogicalKeyboardKey.arrowUp => -5,
                      _ => 0,
                    };
                    if (by == 0) return KeyEventResult.ignored;
                    turn(angle + by);
                    return KeyEventResult.handled;
                  },
                  child: Builder(
                    builder: (BuildContext context) => MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      onEnter: (_) => setState(() => _over = true),
                      onExit: (_) => setState(() => _over = false),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onPanDown: (_) {
                          setState(() => _dragged = true);
                          Focus.of(context).requestFocus();
                        },
                        onPanCancel: () => setState(() => _dragged = false),
                        onPanUpdate: (DragUpdateDetails d) {
                          // From the handle's corner to the middle of the orbit.
                          final Offset from =
                              at +
                              d.localPosition -
                              const Offset(22, 22) -
                              centre;
                          turn(math.atan2(from.dx, -from.dy) * 180 / math.pi);
                        },
                        onPanEnd: (_) {
                          setState(() => _dragged = false);
                          model.commit();
                        },
                        child: Center(
                          child: ListenableBuilder(
                            listenable: Focus.of(context),
                            builder: (BuildContext context, _) => _Dot(
                              Focus.of(context).hasFocus ? 30 : 24,
                              child: const Icon(
                                Icons.wb_sunny_rounded,
                                size: 15,
                                color: Color(0xFF8A5200),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Orbit extends CustomPainter {
  const _Orbit(this.centre, this.radius, this.angle, this.ground);

  final Offset centre;
  final double radius;
  final double angle;
  final Brightness ground;

  @override
  void paint(Canvas canvas, Size size) {
    final Color ink = ground == Brightness.dark ? Colors.white : Colors.black;
    final Rect circle = Rect.fromCircle(center: centre, radius: radius);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ink.withValues(alpha: 0.18);
    canvas.drawOval(circle, line);
    // Brighter next to the sun.
    canvas.drawArc(
      circle,
      angle - math.pi / 2 - 0.5,
      1,
      false,
      line
        ..strokeWidth = 2
        ..color = ink.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_Orbit old) =>
      old.centre != centre ||
      old.radius != radius ||
      old.angle != angle ||
      old.ground != ground;
}

/// The line between plain blur and Liquid Glass.
class _Wipe extends StatelessWidget {
  const _Wipe({required this.model, required this.map});

  final StudioModel model;
  final StageMap map;

  @override
  Widget build(BuildContext context) => Select<double?>(
    model: model,
    select: () =>
        model.state.subject == StudioSubject.shapes ? model.state.wipe : null,
    builder: (BuildContext context, double? wipe) {
      if (wipe == null) return const SizedBox.shrink();
      final Rect area = map.area;
      final double x = area.left + area.width * wipe;
      void move(double to) =>
          model.change(model.state.copyWith(wipe: to.clamp(0.0, 1.0)));
      Widget name(String text) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xCC0A0A0C),
          borderRadius: BorderRadius.circular(Round.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(text, style: Type.ui(Colors.white)),
        ),
      );
      return Stack(
        children: <Widget>[
          Positioned(
            left: x - 0.75,
            top: area.top,
            height: area.height,
            width: 1.5,
            child: const ColoredBox(color: Colors.white),
          ),
          if (x - area.left > 100)
            Positioned(
              left: x - 170,
              width: 162,
              top: area.top + Gap.xxs,
              child: Align(
                alignment: Alignment.centerRight,
                child: name('Plain blur'),
              ),
            ),
          if (area.right - x > 110)
            Positioned(
              left: x + Gap.xs,
              top: area.top + Gap.xxs,
              child: name('Liquid Glass'),
            ),
          Positioned(
            left: x - 22,
            top: area.bottom - 60,
            width: 44,
            height: 44,
            child: Semantics(
              slider: true,
              label: 'Wipe between plain blur and Liquid Glass',
              value: '${(wipe * 100).round()} percent',
              increasedValue: '${(wipe * 100).round() + 5} percent',
              decreasedValue: '${(wipe * 100).round() - 5} percent',
              onIncrease: () => move(wipe + 0.05),
              onDecrease: () => move(wipe - 0.05),
              child: Focus(
                onKeyEvent: (_, KeyEvent e) {
                  if (e is KeyUpEvent) return KeyEventResult.ignored;
                  if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    move(wipe - 0.05);
                  } else if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
                    move(wipe + 0.05);
                  } else {
                    return KeyEventResult.ignored;
                  }
                  return KeyEventResult.handled;
                },
                child: Builder(
                  builder: (BuildContext context) => MouseRegion(
                    cursor: SystemMouseCursors.resizeLeftRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onPanDown: (_) => Focus.of(context).requestFocus(),
                      onPanUpdate: (DragUpdateDetails d) =>
                          move(model.state.wipe! + d.delta.dx / area.width),
                      onPanEnd: (_) => model.commit(),
                      child: const Center(
                        child: _Dot(
                          34,
                          child: Icon(
                            Icons.swap_horiz_rounded,
                            size: 20,
                            color: Color(0xFF0A0A0C),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// The rim of the chosen glass, four times as big. It starts where the light falls on it; the
/// ring that marks the place can be dragged around the rim.
class _Loupe extends StatefulWidget {
  const _Loupe({required this.model, required this.map});

  final StudioModel model;
  final StageMap map;

  @override
  State<_Loupe> createState() => _LoupeState();
}

class _LoupeState extends State<_Loupe> {
  // Where on the rim, clockwise from above; with the light until it is moved.
  double? _angle;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (BuildContext context, _) {
      final StudioModel model = widget.model;
      final StudioState state = model.state;
      if (!state.loupe || state.subject != StudioSubject.shapes) {
        return const SizedBox.shrink();
      }
      final Rect area = widget.map.area;
      final double side = math.min(
        area.width < 500 ? 112 : 200,
        area.height - Gap.m,
      );
      if (side < 60) return const SizedBox.shrink();
      final Rect glass = widget.map.rect(model.piece);
      final double angle = _angle ?? state.spec.lightAngleDegrees;
      final Offset focal = _onRim(glass, state, angle);
      final Rect lens = Rect.fromLTWH(
        area.left + Gap.xs,
        area.bottom - side - Gap.xs,
        side,
        side,
      );
      void move(double degrees) => setState(() => _angle = degrees % 360);
      return Stack(
        children: <Widget>[
          Positioned.fromRect(
            rect: Rect.fromCircle(center: focal, radius: side / 8 + 5),
            child: Semantics(
              slider: true,
              label: 'Where on the rim the loupe looks',
              value: '${angle.round()} degrees',
              increasedValue: '${(angle + 15).round() % 360} degrees',
              decreasedValue: '${(angle - 15).round() % 360} degrees',
              onIncrease: () => move(angle + 15),
              onDecrease: () => move(angle - 15),
              child: Focus(
                onKeyEvent: (_, KeyEvent e) {
                  if (e is KeyUpEvent) return KeyEventResult.ignored;
                  if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    move(angle - 15);
                  } else if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
                    move(angle + 15);
                  } else {
                    return KeyEventResult.ignored;
                  }
                  return KeyEventResult.handled;
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onPanUpdate: (DragUpdateDetails d) {
                      final RenderBox box =
                          this.context.findRenderObject()! as RenderBox;
                      final Offset from =
                          box.globalToLocal(d.globalPosition) - glass.center;
                      move(math.atan2(from.dx, -from.dy) * 180 / math.pi);
                    },
                    child: const DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: CircleBorder(
                          side: BorderSide(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: lens,
            child: IgnorePointer(
              child: Semantics(
                label: 'The rim of the glass, four times as big',
                child: RawMagnifier(
                  size: lens.size,
                  magnificationScale: 4,
                  focalPointOffset: focal - lens.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: const MagnifierDecoration(
                    shape: CircleBorder(
                      side: BorderSide(color: Colors.white, width: 2),
                    ),
                    shadows: <BoxShadow>[
                      BoxShadow(color: Color(0x80000000), blurRadius: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  // Where the outline is, seen from the middle.
  Offset _onRim(Rect glass, StudioState state, double degrees) {
    final Path outline = SuperellipsePath.build(
      glass,
      radius: state.radius * widget.map.scale,
      cornerExponent: state.spec.cornerExponent,
    );
    final double a = degrees * math.pi / 180;
    final Offset way = Offset(math.sin(a), -math.cos(a));
    double inside = 0;
    double outside = glass.longestSide;
    for (int i = 0; i < 14; i++) {
      final double mid = (inside + outside) / 2;
      outline.contains(glass.center + way * mid) ? inside = mid : outside = mid;
    }
    return glass.center + way * inside;
  }
}

/// What stands on the stage, the background and its movement, the appearance, the wipe and
/// the loupe: one bar of glass.
class _Toolbar extends StatefulWidget {
  const _Toolbar({
    required this.model,
    required this.room,
    required this.short,
  });

  final StudioModel model;

  /// The width there is for it.
  final double room;

  /// A low stage: the tools take one line with the subjects.
  final bool short;

  @override
  State<_Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<_Toolbar> {
  // Where there is no room for both: the backgrounds instead of the tools.
  bool _swatches = false;

  StudioModel get model => widget.model;

  @override
  Widget build(
    BuildContext context,
  ) => Select<(String, double, bool, bool, bool, StudioSubject)>(
    model: model,
    select: () {
      final StudioState s = model.state;
      return (
        s.wallpaper,
        s.speed,
        s.playing,
        s.wipe != null,
        s.loupe,
        s.subject,
      );
    },
    builder:
        (
          BuildContext context,
          (String, double, bool, bool, bool, StudioSubject) v,
        ) {
          final (
            String wallpaper,
            double speed,
            bool playing,
            bool wipe,
            bool loupe,
            StudioSubject subject,
          ) = v;
          final Color ink = AppleTheme.of(context).colors.label;
          final bool dark = Theme.of(context).brightness == Brightness.dark;
          void set(StudioState next) {
            model
              ..change(next)
              ..commit();
          }

          return Builder(
            builder: (BuildContext context) {
              final bool small = widget.room < 520 || widget.short;
              final double side = small ? 34 : 36;
              Widget button(
                String label,
                Widget child,
                VoidCallback? onPressed, {
                bool? on,
              }) => Hint(
                label,
                above: !small,
                child: GlassPressable(
                  onPressed: onPressed,
                  semanticsLabel: label,
                  selected: on,
                  minSize: side,
                  fill: on == true ? ink.withValues(alpha: 0.22) : null,
                  child: child,
                ),
              );
              Widget dot(Wallpaper w, bool chosen) => Container(
                width: chosen ? 22 : 18,
                height: chosen ? 22 : 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: w.swatch,
                    stops: const <double>[0.45, 0.55],
                  ),
                  border: Border.all(
                    color: ink.withValues(alpha: chosen ? 1 : 0.35),
                    width: chosen ? 2 : 1,
                  ),
                ),
              );
              Widget line() => Container(
                width: 1,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: ink.withValues(alpha: 0.22),
              );
              final List<Widget> backgrounds = <Widget>[
                for (final Wallpaper w in wallpapers)
                  button(
                    'Background: ${w.name}',
                    dot(w, w.id == wallpaper),
                    () => set(model.state.copyWith(wallpaper: w.id)),
                    on: w.id == wallpaper ? true : null,
                  ),
              ];
              final List<Widget> tools = <Widget>[
                button(
                  playing ? 'Pause the background' : 'Play the background',
                  Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 20,
                    color: ink,
                  ),
                  () => set(model.state.copyWith(playing: !playing)),
                ),
                button(
                  'Speed of the background: ${number(speed)} times',
                  Text('${number(speed)}×', style: Type.ui(ink, weight: 600)),
                  () {
                    final List<double> all = StudioState.speeds;
                    final int at = all.indexWhere((double s) => s > speed);
                    set(model.state.copyWith(speed: all[at < 0 ? 0 : at]));
                  },
                ),
                button(
                  dark ? 'Light appearance' : 'Dark appearance',
                  Icon(
                    dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    size: 19,
                    color: ink,
                  ),
                  SiteNav.of(context).toggleTheme,
                ),
                if (subject == StudioSubject.shapes) ...<Widget>[
                  button(
                    'Compare with a plain blur',
                    Icon(Icons.compare_rounded, size: 19, color: ink),
                    () => set(model.state.copyWith(wipe: wipe ? null : 0.5)),
                    on: wipe,
                  ),
                  button(
                    'Loupe on the rim, four times',
                    Icon(Icons.zoom_in_rounded, size: 21, color: ink),
                    () => set(model.state.copyWith(loupe: !loupe)),
                    on: loupe,
                  ),
                ],
              ];
              final Widget subjects = ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.min(340, widget.room - 8),
                ),
                child: GlassSegmentedControl<StudioSubject>(
                  children: <StudioSubject, Widget>{
                    for (final StudioSubject s in StudioSubject.values)
                      s: Text(
                        s.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  },
                  groupValue: subject,
                  onValueChanged: (StudioSubject s) =>
                      set(model.state.copyWith(subject: s)),
                ),
              );
              Widget row(List<Widget> children) => ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(0, widget.room - 8),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              );
              final Widget below = small
                  ? row(<Widget>[
                      button(
                        _swatches ? 'Hide the backgrounds' : 'Backgrounds',
                        _swatches
                            ? Icon(Icons.close_rounded, size: 19, color: ink)
                            : dot(wallpaperOf(wallpaper), true),
                        () => setState(() => _swatches = !_swatches),
                      ),
                      line(),
                      ...(_swatches ? backgrounds : tools),
                    ])
                  : row(<Widget>[...backgrounds, line(), ...tools]);
              return GlassSurface(
                borderRadius: 30,
                padding: const EdgeInsets.all(4),
                child: !widget.short
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          subjects,
                          const SizedBox(height: 2),
                          below,
                        ],
                      )
                    : ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(0, widget.room - 8),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(width: 300, child: subjects),
                              line(),
                              below,
                            ],
                          ),
                        ),
                      ),
              );
            },
          );
        },
  );
}
