// The loops: 5 to 8, 10, and the stretch of the comparison page. Each one ends where it began,
// and its time comes from the fixed clock of Stage.record.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit.dart';

final List<Picture> motion = <Picture>[
  const Picture('05-touch', _touch),
  const Picture('06-menu', _menu),
  const Picture('07-merge', _merge),
  const Picture('08-bar-shrinks', _shrink),
  const Picture('10-spring', _spring),
  const Picture('25-stretch', _stretch),
];

/// Where the pointer is at [time]: eased from one stop to the next.
Offset _way(double time, List<(double, Offset)> stops) {
  for (int i = 1; i < stops.length; i++) {
    final (double t, Offset p) = stops[i];
    if (time < t) {
      final (double from, Offset a) = stops[i - 1];
      return Offset.lerp(a, p, ramp(time, from, t))!;
    }
  }
  return stops.last.$2;
}

/// The words that go with the moment, at the top.
Widget _caption(ValueListenable<String> words, {double top = 22}) => Positioned(
  left: 0,
  right: 0,
  top: top,
  child: Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEB0F131B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ValueListenableBuilder<String>(
        valueListenable: words,
        builder: (BuildContext context, String w, _) =>
            Text(w, style: text(19, weight: FontWeight.w600)),
      ),
    ),
  ),
);

Future<void> _touch(Stage stage) async {
  final ValueNotifier<String> says = ValueNotifier<String>('');
  await stage.show(
    450,
    Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned(
          left: 70,
          top: 130,
          width: 360,
          height: 220,
          child: GlassCard(
            tilt: GlassTilt.card,
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GlassDepth(
                  z: 36,
                  child: Text(
                    'Aurora',
                    style: text(34, weight: FontWeight.w700),
                  ),
                ),
                GlassDepth(
                  z: 18,
                  child: Text('Layers float above the face', style: text(16)),
                ),
                const Spacer(),
                const GlassDepth(
                  z: 28,
                  child: Icon(Icons.contactless_rounded, size: 34, color: ink),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 500,
          top: 204,
          width: 220,
          height: 72,
          child: GlassSurface(
            tilt: GlassTilt.button,
            borderRadius: 36,
            interactive: true,
            hoverGlow: 0.5,
            onPressed: () {},
            child: Center(
              child: Text('Press me', style: text(21, weight: FontWeight.w600)),
            ),
          ),
        ),
        _caption(says),
      ],
    ),
    ratio: 1,
  );

  const Offset rest = Offset(440, 410);
  const List<(double, Offset)> stops = <(double, Offset)>[
    (0.0, rest),
    (0.25, rest),
    (0.8, Offset(110, 165)),
    (1.5, Offset(390, 170)),
    (2.2, Offset(370, 315)),
    (2.75, Offset(696, 248)),
    (3.75, Offset(696, 248)),
    (4.2, rest),
    (5.0, rest),
  ];
  final TestGesture mouse = await stage.tester.createGesture(
    kind: PointerDeviceKind.mouse,
  );
  await mouse.addPointer(location: rest);
  addTearDown(mouse.removePointer);
  TestGesture? press;
  bool pressed = false;
  await stage.record(5, (double t) async {
    final Offset at = _way(t, stops);
    if (press == null) await mouse.moveTo(at);
    if (t >= 2.95 && !pressed) {
      pressed = true;
      press = mouse;
      await mouse.down(at);
    }
    if (t >= 3.5 && press != null) {
      await mouse.up();
      press = null;
    }
    stage.finger(at, down: press != null);
    says.value = t < 2.5
        ? 'Hover: it turns to the pointer'
        : t < 3.5
        ? 'Press: it gives way and lights up'
        : t < 4.4
        ? 'Let go: it springs back'
        : 'Hover: it turns to the pointer';
  });
}

Future<void> _menu(Stage stage) async {
  final ValueNotifier<bool> open = ValueNotifier<bool>(false);
  final ValueNotifier<String> says = ValueNotifier<String>('A button…');
  Widget row(IconData icon, String words) => SizedBox(
    height: 54,
    child: Row(
      children: <Widget>[
        const SizedBox(width: 22),
        Icon(icon, size: 23, color: ink),
        const SizedBox(width: 14),
        Text(words, style: text(18, weight: FontWeight.w600)),
      ],
    ),
  );
  await stage.show(
    450,
    Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned.fill(
          child: GlassMerge(
            spacing: 24,
            child: ValueListenableBuilder<bool>(
              valueListenable: open,
              builder: (BuildContext context, bool shown, _) => Stack(
                children: <Widget>[
                  if (shown)
                    Positioned(
                      key: const ValueKey<String>('open'),
                      left: 270,
                      top: 100,
                      width: 270,
                      height: 192,
                      child: GlassSurface(
                        glassId: 'menu',
                        borderRadius: 32,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Column(
                            children: <Widget>[
                              row(Icons.bookmark_rounded, 'Save'),
                              row(Icons.ios_share_rounded, 'Share'),
                              row(Icons.download_rounded, 'Keep offline'),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    const Positioned(
                      key: ValueKey<String>('closed'),
                      left: 472,
                      top: 100,
                      width: 68,
                      height: 68,
                      child: GlassSurface(
                        glassId: 'menu',
                        borderRadius: 34,
                        child: Icon(
                          Icons.more_horiz_rounded,
                          size: 32,
                          color: ink,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        _caption(says),
      ],
    ),
    ratio: 1,
  );

  const Offset rest = Offset(640, 340);
  const List<(double, Offset)> stops = <(double, Offset)>[
    (0.0, rest),
    (0.3, rest),
    (0.8, Offset(506, 134)),
    (1.5, Offset(506, 134)),
    (2.2, Offset(430, 196)),
    (2.6, Offset(430, 196)),
    (3.3, rest),
    (4.4, rest),
  ];
  await stage.record(4.4, (double t) async {
    final bool shown = t >= 1.0 && t < 2.45;
    open.value = shown;
    stage.finger(
      _way(t, stops),
      down: (t >= 0.85 && t < 1.05) || (t >= 2.3 && t < 2.5),
    );
    says.value = t < 1.0 || t >= 3.5
        ? 'A button…'
        : t < 2.45
        ? '…opens into its menu'
        : '…and the menu returns to it';
  });
}

Future<void> _merge(Stage stage) async {
  const double big = 150, small = 104, spacing = 40;
  final ValueNotifier<double> gap = ValueNotifier<double>(100);
  await stage.show(
    450,
    Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned.fill(
          child: ValueListenableBuilder<double>(
            valueListenable: gap,
            builder: (BuildContext context, double g, _) {
              final double left = (width - big - small - g) / 2;
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: GlassMerge(
                      spacing: spacing,
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            left: left,
                            top: 140,
                            width: big,
                            height: big,
                            child: const GlassSurface(
                              borderRadius: big / 2,
                              child: Icon(
                                Icons.map_rounded,
                                size: 40,
                                color: ink,
                              ),
                            ),
                          ),
                          Positioned(
                            left: left + big + g,
                            top: 140 + (big - small) / 2,
                            width: small,
                            height: small,
                            child: const GlassSurface(
                              borderRadius: small / 2,
                              child: Icon(
                                Icons.add_rounded,
                                size: 40,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 338,
                    child: Center(
                      child: Container(
                        width: 400,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xEB0F131B),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              'gap ${g.round()}   ·   spacing ${spacing.round()}',
                              style: text(19, weight: FontWeight.w600),
                            ),
                            Text(
                              g < spacing
                                  ? 'closer than spacing: one shape'
                                  : 'further apart: two pieces',
                              style: text(
                                16,
                                color: g < spacing ? accent : quiet,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        _caption(ValueNotifier<String>('GlassMerge: near things join')),
      ],
    ),
    ratio: 1,
  );
  double at(double t) => 45 + 40 * math.cos(t / 4.4 * 2 * math.pi);
  // Come to the first place before the first picture.
  gap.value = at(0);
  await stage.wait(1500);
  await stage.record(4.4, (double t) async => gap.value = at(t));
}

Future<void> _shrink(Stage stage) async {
  final ValueNotifier<double> scroll = ValueNotifier<double>(0);
  await stage.show(
    520,
    Stack(
      children: <Widget>[
        Positioned(
          left: 40,
          top: 20,
          child: Screen(
            width: 380,
            height: 480,
            radius: 36,
            child: ValueListenableBuilder<double>(
              valueListenable: scroll,
              builder: (BuildContext context, double y, _) => Stack(
                children: <Widget>[
                  Positioned.fill(child: Walks(scroll: y, top: 22)),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: GlassTabBar(
                      minimizeProgress: (y / 140).clamp(0.0, 1.0),
                      currentIndex: 0,
                      onTap: (_) {},
                      searchIcon: const Icon(Icons.search_rounded),
                      onSearchTap: () {},
                      accessory: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(Icons.play_arrow_rounded, color: ink),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Pine ridge',
                              maxLines: 1,
                              style: text(14, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      items: const <GlassTabItem>[
                        GlassTabItem(
                          label: 'Walks',
                          icon: Icon(Icons.map_rounded),
                        ),
                        GlassTabItem(
                          label: 'Saved',
                          icon: Icon(Icons.bookmark_rounded),
                        ),
                        GlassTabItem(
                          label: 'Me',
                          icon: Icon(Icons.person_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 460,
          top: 176,
          width: 320,
          child: ValueListenableBuilder<double>(
            valueListenable: scroll,
            builder: (BuildContext context, double y, _) {
              final double p = (y / 140).clamp(0.0, 1.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Bars make room',
                    style: text(24, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scroll down: the bar shrinks.\nScroll back: it returns.',
                    style: text(17, color: quiet, height: 1.5),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'minimizeProgress  ${p.toStringAsFixed(2)}',
                    style: text(17, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 260,
                    height: 6,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: faint,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Container(
                      width: 260 * p,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
    ratio: 1,
  );
  await stage.record(4.6, (double t) async {
    scroll.value = 220 * (ramp(t, 0.6, 1.7) - ramp(t, 2.7, 3.8));
    // The finger drags the list: up, then down.
    if (t >= 0.4 && t < 1.8) {
      stage.finger(
        Offset(330, 320 - 160 * ramp(t, 0.6, 1.7)),
        down: t >= 0.6 && t < 1.7,
      );
    } else if (t >= 2.5 && t < 3.9) {
      stage.finger(
        Offset(330, 160 + 160 * ramp(t, 2.7, 3.8)),
        down: t >= 2.7 && t < 3.8,
      );
    } else {
      stage.finger(null);
    }
  });
}

// ------------------------------------------------------------------ spring and curve

const double _seconds = 4.8;
const List<(double, double)> _targets = <(double, double)>[
  (0.4, 1),
  (0.62, 0), // Turned around before it arrived.
  (1.9, 1),
  (3.2, 0),
];
const double _curveTakes = 0.5;

(double, double) _springAt(double time) {
  final AppleSpringPreset feel = AppleMotion.standard.morph;
  double from = 0, x = 0, v = 0;
  GlassSpring? s;
  for (final (double t, double to) in _targets) {
    if (t > time) break;
    if (s != null) {
      x = s.x(t - from);
      v = s.dx(t - from);
    }
    from = t;
    s = feel.create(start: x, end: to, velocity: v);
  }
  return s == null ? (0, 0) : (s.x(time - from), s.dx(time - from));
}

double _curveAt(double time) {
  double from = 0, x = 0, to = 0, since = 0;
  double at(double t) =>
      x +
      (to - x) *
          Curves.easeInOut.transform(
            ((t - since) / _curveTakes).clamp(0.0, 1.0),
          );
  for (final (double t, double next) in _targets) {
    if (t > time) break;
    from = at(t);
    x = from;
    to = next;
    since = t;
  }
  return at(time);
}

Future<void> _spring(Stage stage) async {
  final ValueNotifier<double> clock = ValueNotifier<double>(0);
  const double left = 110, run = 550, graphTop = 340, graphHeight = 96;
  const Color other = Color(0xFFFFC247);
  await stage.show(
    486,
    ValueListenableBuilder<double>(
      valueListenable: clock,
      builder: (BuildContext context, double t, _) {
        double target = 0;
        for (final (double at, double to) in _targets) {
          if (at <= t) target = to;
        }
        Widget knob(double x, double y, Color tint) => Positioned(
          left: left + run * x - 32,
          top: y - 32,
          width: 64,
          height: 64,
          child: GlassSurface(
            borderRadius: 32,
            tint: tint,
            child: const SizedBox(),
          ),
        );
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: Paint2((Canvas canvas, Size size) {
                  // The two tracks with stripes, so that the glass has something to bend.
                  for (final double y in <double>[98, 218]) {
                    for (double x = left - 40; x <= left + run + 40; x += 22) {
                      canvas.drawRRect(
                        RRect.fromLTRBR(
                          x,
                          y - 16,
                          x + 8,
                          y + 16,
                          const Radius.circular(4),
                        ),
                        Paint()..color = const Color(0xFF2B3548),
                      );
                    }
                    dashed(
                      canvas,
                      Path()
                        ..moveTo(left + run * target, y - 46)
                        ..lineTo(left + run * target, y + 46),
                      ink,
                      stroke: 2,
                    );
                  }
                  final Paint axis = Paint()
                    ..color = faint
                    ..strokeWidth = 1;
                  canvas
                    ..drawLine(
                      const Offset(left, graphTop),
                      const Offset(left + run, graphTop),
                      axis,
                    )
                    ..drawLine(
                      const Offset(left, graphTop + graphHeight),
                      const Offset(left + run, graphTop + graphHeight),
                      axis,
                    );
                  Offset point(double at, double x) => Offset(
                    left + run * at / _seconds,
                    graphTop + graphHeight * (1 - x),
                  );
                  void line(double Function(double) of, Color colour) {
                    final Path p = Path()
                      ..moveTo(point(0, of(0)).dx, point(0, of(0)).dy);
                    for (double at = 0.01; at <= _seconds; at += 0.01) {
                      final Offset o = point(at, of(at));
                      p.lineTo(o.dx, o.dy);
                    }
                    canvas
                      ..drawPath(
                        p,
                        Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 2.5
                          ..color = colour,
                      )
                      ..drawCircle(point(t, of(t)), 5, Paint()..color = colour);
                  }

                  line(_curveAt, other);
                  line((double at) => _springAt(at).$1, accent);
                  dashed(
                    canvas,
                    Path()
                      ..moveTo(point(0.62, 0).dx, graphTop - 10)
                      ..lineTo(point(0.62, 0).dx, graphTop + graphHeight + 8),
                    ink,
                  );
                }),
              ),
            ),
            knob(_springAt(t).$1, 98, const Color(0x99157BD1)),
            knob(_curveAt(t), 218, const Color(0x99B07708)),
            label(
              'Spring: keeps its speed and turns smoothly',
              78,
              26,
              size: 18,
              weight: FontWeight.w600,
              color: accent,
            ),
            label(
              'Fixed curve: stops dead and starts over',
              78,
              146,
              size: 18,
              weight: FontWeight.w600,
              color: other,
            ),
            label(
              'position over time',
              left,
              graphTop - 34,
              size: 15,
              color: quiet,
            ),
            label(
              'turned around mid-way',
              left + run * 0.62 / _seconds - 4,
              graphTop + graphHeight + 12,
              size: 15,
            ),
            label(
              'target',
              left + run * target,
              274,
              size: 14,
              color: quiet,
              align: TextAlign.center,
            ),
          ],
        );
      },
    ),
    ratio: 1,
  );
  await stage.record(_seconds, (double t) async => clock.value = t);
}

Future<void> _stretch(Stage stage) async {
  await stage.show(
    320,
    Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned(
          left: 250,
          top: 130,
          width: 190,
          height: 100,
          child: GlassSurface(
            borderRadius: 50,
            draggable: true,
            child: Center(
              child: Text('Pull me', style: text(22, weight: FontWeight.w600)),
            ),
          ),
        ),
        _caption(
          ValueNotifier<String>('Stretch: it holds on, then swings back'),
        ),
      ],
    ),
    ratio: 1,
  );
  const Offset rest = Offset(292, 204), far = Offset(588, 238);
  TestGesture? hand;
  bool done = false;
  await stage.record(3.6, (double t) async {
    if (t >= 0.4 && hand == null && !done) {
      hand = await stage.tester.startGesture(rest);
    }
    final Offset at = Offset.lerp(rest, far, ramp(t, 0.5, 1.3))!;
    if (hand != null) {
      await hand!.moveTo(at);
    }
    if (t >= 1.6 && hand != null) {
      await hand!.up();
      hand = null;
      done = true;
    }
    final Offset shown = t < 1.6
        ? at
        : Offset.lerp(far, rest, ramp(t, 2.4, 3.2))!;
    stage.finger(shown, down: hand != null);
  });
}
