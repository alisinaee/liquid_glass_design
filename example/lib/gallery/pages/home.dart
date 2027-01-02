import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../catalog/registry.dart';
import '../design/reveal.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';
import 'examples.dart';
import 'hero.dart';
import 'page.dart';
import 'tile.dart';

/// The parts that the start page shows live, by rows of a grid of twelve.
const List<List<(String, int)>> _bento = <List<(String, int)>>[
  <(String, int)>[('tab-bar', 6), ('slider', 6)],
  <(String, int)>[('switch', 4), ('navigation-bar', 8)],
  <(String, int)>[('merge', 7), ('segmented-control', 5)],
];

/// What each of them says here, and how large it is drawn where its own size is small.
const Map<String, (String, Size?, double)> _looks =
    <String, (String, Size?, double)>{
      'tab-bar': ('Tabs that shrink as you scroll.', null, 1.4),
      'slider': ('A value along a track.', null, 1.4),
      'switch': ('On or off, at once.', Size(190, 64), 2.6),
      'navigation-bar': ('A title between back and actions.', null, 1.4),
      'merge': ('Shapes that flow into one.', Size(250, 170), 2),
      'segmented-control': ('One of a few choices.', null, 1.4),
    };

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    final double heroHeight = screen.phone
        ? screen.height * 0.8 - 76
        : math.max(560, screen.height * 0.92 - 76);
    Widget part(Widget child, {double top = Gap.xxl, int order = 0}) => pageBox(
      context,
      Reveal(page: 'home', order: order, child: child),
      top: top,
    );
    return SitePage(
      title: 'Liquid Glass Design',
      slivers: <Widget>[
        part(HomeHero(height: heroHeight), top: 0),
        part(const _Lead(), top: Gap.xl, order: 1),
        part(
          const SectionHeading(
            'Live parts',
            note:
                'Use them here. Their pages have every property and the code.',
          ),
          top: Gap.huge,
        ),
        part(const _Bento(), top: Gap.l),
        part(
          const SectionHeading(
            'Speed',
            note: 'Measured now, in your browser, while you read.',
          ),
          top: Gap.huge,
        ),
        part(const _Speed(), top: Gap.l),
        part(
          const SectionHeading(
            'Example apps',
            note: 'Complete small apps made of the kit.',
          ),
          top: Gap.huge,
        ),
        part(const ExampleCards(), top: Gap.l),
        part(const _PlaygroundBanner(), top: Gap.huge),
        pageBox(
          context,
          Container(
            padding: const EdgeInsets.only(top: Gap.l),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: shade.line)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: Gap.xs,
              children: <Widget>[
                Text(
                  'liquid_glass_design · MIT licence · made with the kit itself',
                  style: Type.ui(shade.dim),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final (String name, String url)
                        in const <(String, String)>[
                          ('pub.dev', pubPage),
                          ('GitHub', repository),
                        ])
                      GlassPressable(
                        onPressed: () => openLink(url),
                        padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                        child: Text(name, style: Type.ui(shade.ink)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          top: Gap.huge,
        ),
      ],
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead();

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    final SiteRouting routing = SiteNav.of(context);
    return Column(
      children: <Widget>[
        Text(
          'A complete Liquid Glass kit for Flutter.\n'
          '${components.length} components that bend, blur and merge, live on every platform.',
          textAlign: TextAlign.center,
          style: type(
            screen.phone ? 17 : 22,
            weight: 500,
            color: shade.ink,
            height: 1.45,
          ),
        ),
        const SizedBox(height: Gap.l),
        Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          alignment: WrapAlignment.center,
          children: <Widget>[
            GlassButton(
              variant: GlassButtonVariant.prominent,
              accentColor: const Color(0xFF2563EB),
              onPressed: () => routing.go('/components'),
              child: const Text('Browse components'),
            ),
            GlassButton(
              onPressed: () => routing.go('/playground'),
              child: const Text('Open the playground'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Bento extends StatelessWidget {
  const _Bento();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      const double gap = 20;
      final double width = room.maxWidth;
      Widget tile(String slug, {required double height}) {
        final (String caption, Size? size, double maxScale) = _looks[slug]!;
        return ComponentTile(
          componentOf(slug)!,
          height: height,
          caption: caption,
          size: size,
          maxScale: maxScale,
        );
      }

      if (width < 600) {
        return Column(
          children: <Widget>[
            for (final List<(String, int)> row in _bento)
              for (final (String slug, _) in row)
                Padding(
                  padding: const EdgeInsets.only(bottom: gap),
                  child: tile(slug, height: 240),
                ),
          ],
        );
      }
      return Column(
        children: <Widget>[
          for (final List<(String, int)> row in _bento)
            Padding(
              padding: const EdgeInsets.only(bottom: gap),
              child: Row(
                children: <Widget>[
                  for (final (int i, (String slug, int span))
                      in row.indexed) ...<Widget>[
                    if (i > 0) const SizedBox(width: gap),
                    Expanded(
                      // Two columns of one width where twelve are too narrow.
                      flex: width < 900 ? 6 : span,
                      child: tile(slug, height: width < 900 ? 240 : 300),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}

// How long the last frames took to draw on this machine.
class _Speed extends StatefulWidget {
  const _Speed();

  @override
  State<_Speed> createState() => _SpeedState();
}

class _SpeedState extends State<_Speed> {
  final List<double> _ms = <double>[];
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  int _seen = 0;

  void _timings(List<FrameTiming> timings) {
    for (final FrameTiming t in timings) {
      _ms.add(t.totalSpan.inMicroseconds / 1000);
    }
    if (_ms.length > 90) _ms.removeRange(0, _ms.length - 90);
    // A few times a second is enough to read.
    _seen += timings.length;
    if (_seen >= 20) {
      _seen = 0;
      _tick.value++;
    }
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_timings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_timings);
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    Widget fact(String number, String what) => Pane(
      padding: const EdgeInsets.all(Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: type(28, weight: 700, color: shade.ink, height: 1.2),
            ),
          ),
          // Made smaller rather than broken inside a word.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(what, style: Type.ui(shade.dim, weight: 400)),
          ),
        ],
      ),
    );
    return ValueListenableBuilder<int>(
      valueListenable: _tick,
      builder: (BuildContext context, _, _) {
        final List<double> sorted = <double>[..._ms]..sort();
        String at(double part) => sorted.isEmpty
            ? '…'
            : '${sorted[(sorted.length * part).floor()].toStringAsFixed(1)} ms';
        final List<Widget> facts = <Widget>[
          fact(at(0.5), 'median frame'),
          fact(at(0.95), '95 of 100 within'),
          fact('0', 'dependencies'),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < facts.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: Gap.s),
                    Expanded(child: facts[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.s),
            Pane(
              padding: const EdgeInsets.all(Gap.m),
              child: SizedBox(
                height: 40,
                width: double.infinity,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _Bars(List<double>.of(_ms), shade),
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

class _Bars extends CustomPainter {
  const _Bars(this.ms, this.shade);

  final List<double> ms;
  final Shade shade;

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / 90;
    final Paint bar = Paint()..color = shade.accent;
    for (int i = 0; i < ms.length; i++) {
      final double h = (ms[i] / 34).clamp(0.05, 1.0) * size.height;
      canvas.drawRect(
        Rect.fromLTWH(i * step, size.height - h, step * 0.6, h),
        bar,
      );
    }
    // The line of 17 ms.
    canvas.drawRect(
      Rect.fromLTWH(0, size.height / 2, size.width, 1),
      Paint()..color = shade.line,
    );
  }

  @override
  bool shouldRepaint(_Bars old) => true;
}

class _PlaygroundBanner extends StatelessWidget {
  const _PlaygroundBanner();

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final SiteRouting routing = SiteNav.of(context);
    return Container(
      height: screen.phone ? 260 : 280,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Round.stage),
      ),
      child: RepaintBoundary(
        child: StageScene(
          wallpaper: wallpaperOf('arcs'),
          child: Builder(
            builder: (BuildContext context) {
              final Color ink = AppleTheme.of(context).colors.label;
              return Center(
                child: GlassSurface(
                  tilt: MediaQuery.disableAnimationsOf(context)
                      ? null
                      : GlassTilt.subtle,
                  borderRadius: Round.stage,
                  draggable: true,
                  interactive: true,
                  padding: const EdgeInsets.all(Gap.l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Make your own glass',
                        textAlign: TextAlign.center,
                        style: Type.h2(ink),
                      ),
                      const SizedBox(height: Gap.xxs),
                      Text(
                        'Every value of the look, live.',
                        style: Type.body(ink),
                      ),
                      const SizedBox(height: Gap.m),
                      GlassPressable(
                        onPressed: () => routing.go('/playground'),
                        fill: const Color(0xFFF5F5F7),
                        padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                        child: Text(
                          'Open the playground',
                          style: Type.ui(const Color(0xFF0A0A0C), weight: 600),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
