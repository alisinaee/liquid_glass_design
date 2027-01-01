/// The top of the start page: huge type and a hairline grid, and a loupe of glass that
/// follows the pointer over them.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../controls/code_block.dart';
import '../design/tokens.dart';
import '../stage/stage.dart';

const String installCommand = 'flutter pub add liquid_glass_design';

class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.height});

  final double height;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    return RepaintBoundary(
      child: Container(
        height: widget.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Round.stage),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Round.stage),
          border: Border.all(color: shade.line),
        ),
        child: PointerLean(
          pointer: _pointer,
          child: StageScene(
            wallpaper: wallpaperOf('ribbon'),
            priority: 2,
            pointer: _pointer,
            under: _Type(phone: screen.phone),
            child: _Loupe(phone: screen.phone),
          ),
        ),
      ),
    );
  }
}

// The words and the grid. They lie under the glass, which bends them.
class _Type extends StatelessWidget {
  const _Type({required this.phone});

  final bool phone;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: const _GridPainter(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, phone ? 88 : 96),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Semantics(
              header: true,
              label: 'Liquid Glass Design',
              excludeSemantics: true,
              child: Text(
                phone ? 'Liquid\nGlass\nDesign' : 'Liquid Glass\nDesign',
                textAlign: TextAlign.center,
                style: type(
                  phone ? 76 : 148,
                  weight: 800,
                  color: const Color(0xFFF5F5F7),
                  height: 0.96,
                  spacing: phone ? -3 : -7,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = const Color(0x24FFFFFF)
      ..strokeWidth = 1;
    // The grid has its middle in the middle.
    for (double x = size.width / 2 % 48; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = size.height / 2 % 48; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

// The loupe and two drops, which flow together when they meet. The loupe follows a mouse
// that moves over the hero, and can be dragged and thrown.
class _Loupe extends StatefulWidget {
  const _Loupe({required this.phone});

  final bool phone;

  @override
  State<_Loupe> createState() => _LoupeState();
}

class _LoupeState extends State<_Loupe> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  // Where the middle of the loupe is, from the middle of the hero.
  final ValueNotifier<Offset> _at = ValueNotifier<Offset>(Offset.zero);
  Offset _speed = Offset.zero;
  Offset? _goal;
  Duration _last = Duration.zero;
  Size _room = Size.zero;
  bool _held = false;
  bool _placed = false;

  Size get _size => widget.phone ? const Size(168, 84) : const Size(280, 128);

  Offset _inside(Offset p) {
    final double x = math.max(0, (_room.width - _size.width) / 2 - 12);
    final double y = math.max(0, (_room.height - _size.height) / 2 - 12);
    return Offset(p.dx.clamp(-x, x), p.dy.clamp(-y, y));
  }

  void _tick(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.033);
    _last = now;
    Offset at = _at.value;
    final Offset? goal = _goal;
    if (goal != null) {
      // A spring of about 0.34 s to the pointer.
      const double k = 340, c = 31;
      _speed += ((goal - at) * k - _speed * c) * dt;
    } else {
      // Thrown: it slows down and bounces softly off the sides.
      _speed *= math.exp(-2.4 * dt);
    }
    final Offset next = at + _speed * dt;
    final Offset held = _inside(next);
    if (held.dx != next.dx) _speed = Offset(-_speed.dx * 0.5, _speed.dy);
    if (held.dy != next.dy) _speed = Offset(_speed.dx, -_speed.dy * 0.5);
    at = held;
    _at.value = at;
    final bool there = goal == null || (_inside(goal) - at).distance < 0.5;
    if (_speed.distance < 6 && there && !_held) {
      _speed = Offset.zero;
      _ticker.stop();
    }
  }

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  Offset _local(Offset inHero) => inHero - _room.center(Offset.zero);

  void _follow(Offset inHero) {
    if (Motion.calm(context) || _held) return;
    _goal = _local(inHero);
    _wake();
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool phone = widget.phone;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        _room = room.biggest;
        if (!_placed) {
          _placed = true;
          // Over the end of the first line, where there is something to bend.
          _at.value = _inside(
            Offset(phone ? 24 : _room.width * 0.14, phone ? -112 : -78),
          );
        }
        final Offset mid = _room.center(Offset.zero);
        Widget drop(Offset at, double side) => Positioned(
          left: mid.dx + at.dx - side / 2,
          top: mid.dy + at.dy - side / 2,
          child: GlassSurface(
            borderRadius: side / 2,
            cornerExponent: 2,
            draggable: true,
            interactive: true,
            semanticsLabel: 'Glass drop',
            child: SizedBox.square(dimension: side),
          ),
        );
        return MouseRegion(
          opaque: false,
          onHover: (event) => _follow(event.localPosition),
          onExit: (_) => _goal = null,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: GlassMerge(
                  spacing: 30,
                  // Thick, like one large piece, so that the rim is deep enough to see.
                  thickness: 380,
                  spec: theme.glass.copyWith(
                    blurSigma: 0.6,
                    rimBlurSigma: 0,
                    tint: 0,
                    clearWidth: 200,
                    edgeWidth: 30,
                    edgeBend: 34,
                    zoom: 1.14,
                    bulge: 0.08,
                    prism: 0.16,
                    rimStrength: 1.9,
                    rimWidth: 1.5,
                    gloss: 0.22,
                    innerDark: 0.24,
                    shadowOpacity: 0.5,
                  ),
                  child: ValueListenableBuilder<Offset>(
                    valueListenable: _at,
                    builder: (BuildContext context, Offset at, _) => Stack(
                      children: <Widget>[
                        drop(
                          Offset(
                            -_room.width * (phone ? 0.30 : 0.33),
                            _room.height * (phone ? 0.24 : 0.20),
                          ),
                          phone ? 56 : 72,
                        ),
                        drop(
                          Offset(
                            _room.width * (phone ? 0.28 : 0.34),
                            _room.height * (phone ? -0.34 : -0.28),
                          ),
                          phone ? 44 : 56,
                        ),
                        Positioned(
                          left: mid.dx + at.dx - _size.width / 2,
                          top: mid.dy + at.dy - _size.height / 2,
                          child: GestureDetector(
                            onPanStart: (_) {
                              _held = true;
                              _goal = null;
                              _speed = Offset.zero;
                              _ticker.stop();
                            },
                            onPanUpdate: (DragUpdateDetails d) =>
                                _at.value = _inside(_at.value + d.delta),
                            onPanEnd: (DragEndDetails d) {
                              _held = false;
                              if (!Motion.calm(context)) {
                                _speed = d.velocity.pixelsPerSecond;
                                _wake();
                              }
                            },
                            onPanCancel: () => _held = false,
                            child: MouseRegion(
                              cursor: SystemMouseCursors.grab,
                              child: GlassSurface(
                                borderRadius: _size.height / 2,
                                semanticsLabel: 'Glass loupe, drag it',
                                child: SizedBox.fromSize(size: _size),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: Gap.m,
                right: Gap.m,
                bottom: Gap.m,
                child: const Center(child: InstallPill()),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The command to add the package, with a button that copies it.
class InstallPill extends StatelessWidget {
  const InstallPill({super.key});

  @override
  Widget build(BuildContext context) {
    final Color ink = AppleTheme.of(context).colors.label;
    return GlassSurface(
      borderRadius: Round.pill,
      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.xxs, Gap.xxs, Gap.xxs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(installCommand, style: Type.code(ink)),
            ),
          ),
          const SizedBox(width: Gap.xs),
          GlassPressable(
            onPressed: () => copyText(context, installCommand),
            semanticsLabel: 'Copy the install command',
            minSize: 40,
            child: Icon(Icons.copy_rounded, size: 18, color: ink),
          ),
        ],
      ),
    );
  }
}
