/// What lies on the shapes of the liquid: white, few things, well spaced.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../design/tokens.dart' hide Type;
import '../shared.dart';
import 'scenes.dart';

const Color ink = Color(0xFFFFFFFF);
const Color dim = Color(0xC7FFFFFF);
const Color _on = Color(0xFF0A6FE0);

/// What the contents show and change.
class LiquidModel {
  final ValueNotifier<Scene> scene = ValueNotifier<Scene>(Scene.drops);
  final ValueNotifier<bool> playing = ValueNotifier<bool>(true);

  /// Of the title that plays, in seconds.
  final ValueNotifier<double> position = ValueNotifier<double>(48);
  final ValueNotifier<int> track = ValueNotifier<int>(0);
  final ValueNotifier<double> brightness = ValueNotifier<double>(0.7);
  final ValueNotifier<double> volume = ValueNotifier<double>(0.45);
  final ValueNotifier<Set<String>> lit = ValueNotifier<Set<String>>(<String>{
    'Wi-Fi',
    'Bluetooth',
  });

  void dispose() {
    for (final ChangeNotifier n in <ChangeNotifier>[
      scene,
      playing,
      position,
      track,
      brightness,
      volume,
      lit,
    ]) {
      n.dispose();
    }
  }
}

/// The titles: name, who, seconds and the colours of the cover.
const List<(String, String, double, Color, Color)>
tracks = <(String, String, double, Color, Color)>[
  ('Tidal Drift', 'Soft Currents', 214, Color(0xFFFF6A88), Color(0xFF6A3BFF)),
  ('Glass Harbour', 'Nine Lamps', 187, Color(0xFF2EE6C9), Color(0xFF1456D6)),
  ('Amber Rain', 'Low Meadow', 241, Color(0xFFFFC23D), Color(0xFFE0405A)),
];

/// How far the content of a piece has appeared.
class Reveal extends InheritedWidget {
  const Reveal({super.key, required this.value, required super.child});

  final ValueListenable<double> value;

  static ValueListenable<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Reveal>()!.value;

  @override
  bool updateShouldNotify(Reveal old) => old.value != value;
}

/// Comes in after the parts before it, [order] by [order].
class Rise extends StatelessWidget {
  const Rise(this.order, {super.key, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ValueListenable<double> reveal = Reveal.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: reveal,
      child: child,
      builder: (BuildContext context, double t, Widget? child) {
        final double k = ((t - order * 0.12) / (1 - order * 0.12)).clamp(
          0.0,
          1.0,
        );
        return Opacity(
          opacity: k,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - k)),
            child: child,
          ),
        );
      },
    );
  }
}

TextStyle _style(double size, int weight, [Color color = ink]) =>
    type(size, weight: weight, color: color, height: 1.2);

/// The smallest box each content is laid out in; smaller shapes show it smaller.
Size smallest(Content content) => switch (content) {
  Content.clock => const Size(320, 176),
  Content.music || Content.house => const Size(148, 132),
  Content.dock => const Size(292, 64),
  Content.now => const Size(300, 320),
  Content.toggles => const Size(300, 196),
  Content.brightness || Content.volume => const Size(120, 210),
  Content.tabs => const Size(320, 52),
  _ => const Size(56, 56),
};

/// A drag on a control wins over the drag on the glass around it.
class Grabby extends StatelessWidget {
  const Grabby({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 3)),
    child: child,
  );
}

/// The content [content] of a piece.
Widget buildContent(
  Content content,
  LiquidModel model, {
  required void Function(Scene) go,
  required void Function(String name, BuildContext from) toggle,
  required ValueListenable<double> time,
}) => switch (content) {
  Content.none => const SizedBox(),
  Content.tabs => _Tabs(model.scene, go),
  Content.clock => const _Clock(),
  Content.music => _Music(model, go),
  Content.house => _House(model, go),
  Content.dock => _Dock(go),
  Content.now => _Now(model),
  Content.previous => _Step(model, -1),
  Content.next => _Step(model, 1),
  Content.play => _Play(model),
  Content.toggles => _Toggles(model, toggle),
  Content.brightness => _Level(
    model.brightness,
    time,
    label: 'Brightness',
    icon: Icons.light_mode_rounded,
    colors: const <Color>[Color(0xFFFFE08A), Color(0xFFFF9F2E)],
  ),
  Content.volume => _Level(
    model.volume,
    time,
    label: 'Volume',
    icon: Icons.volume_up_rounded,
    colors: const <Color>[Color(0xFF7FE7FF), Color(0xFF2A6CF0)],
  ),
};

class _Tabs extends StatelessWidget {
  const _Tabs(this.scene, this.go);

  final ValueListenable<Scene> scene;
  final void Function(Scene) go;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: ValueListenableBuilder<Scene>(
      valueListenable: scene,
      builder: (BuildContext context, Scene at, _) => Stack(
        children: <Widget>[
          AnimatedAlign(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Motion.page,
            curve: Curves.easeOutBack,
            alignment: Alignment(
              at.index / (Scene.values.length - 1) * 2 - 1,
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / Scene.values.length,
              heightFactor: 1,
              child: const DecoratedBox(
                decoration: ShapeDecoration(
                  color: Color(0x33FFFFFF),
                  shape: StadiumBorder(),
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final Scene s in Scene.values)
                Expanded(
                  child: GlassPressable(
                    onPressed: () => go(s),
                    semanticsLabel: s.label,
                    selected: s == at,
                    radius: Round.pill,
                    child: Center(
                      child: ExcludeSemantics(
                        child: Text(
                          s.label,
                          maxLines: 1,
                          style: _style(13, 600, s == at ? ink : dim),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Clock extends StatelessWidget {
  const _Clock();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Rise(
          0,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text('Thursday, 14 May', style: _style(15, 500, dim)),
              ),
              const CustomPaint(size: Size.square(34), painter: _Sun()),
            ],
          ),
        ),
        Rise(
          1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '9:41',
              style: type(86, weight: 300, color: ink, height: 1, spacing: -3),
            ),
          ),
        ),
        Rise(
          2,
          child: Text('18°  Clear over the harbour', style: _style(16, 500)),
        ),
      ],
    ),
  );
}

class _Sun extends CustomPainter {
  const _Sun();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final Paint paint = Paint()..color = const Color(0xFFFFD257);
    canvas.drawCircle(c, size.width * 0.24, paint);
    paint
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final Offset d = Offset.fromDirection(i * math.pi / 4);
      canvas.drawLine(
        c + d * size.width * 0.36,
        c + d * size.width * 0.48,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Sun old) => false;
}

/// The cover of a title.
class Cover extends CustomPainter {
  Cover(this.a, this.b);

  final Color a, b;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final double m = size.shortestSide;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(box, Radius.circular(m * 0.14)))
      ..drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[a, b],
          ).createShader(box),
      );
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = m * 0.035
      ..color = const Color(0x66FFFFFF);
    for (int i = 1; i < 6; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.78),
        m * 0.16 * i,
        ring,
      );
    }
    canvas
      ..drawCircle(
        Offset(size.width * 0.3, size.height * 0.3),
        m * 0.12,
        Paint()..color = ink,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(Cover old) => old.a != a || old.b != b;
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.onPressed,
    required this.top,
    required this.title,
    required this.line,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget top;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => GlassPressable(
    onPressed: onPressed,
    semanticsLabel: label,
    radius: 30,
    child: SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Rise(0, child: SizedBox.square(dimension: 46, child: top)),
              Rise(
                1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(15, 700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(13, 500, dim),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Music extends StatelessWidget {
  const _Music(this.model, this.go);

  final LiquidModel model;
  final void Function(Scene) go;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: model.track,
    builder: (BuildContext context, int i, _) => _Tile(
      label: 'Open the player',
      onPressed: () => go(Scene.player),
      top: CustomPaint(painter: Cover(tracks[i].$4, tracks[i].$5)),
      title: tracks[i].$1,
      line: tracks[i].$2,
    ),
  );
}

class _House extends StatelessWidget {
  const _House(this.model, this.go);

  final LiquidModel model;
  final void Function(Scene) go;

  @override
  Widget build(BuildContext context) => _Tile(
    label: 'Open the controls',
    onPressed: () => go(Scene.controls),
    top: const DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFFF9F2E),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.lightbulb_rounded, color: ink, size: 24),
    ),
    title: 'Living room',
    line: '3 lights on',
  );
}

class _Dock extends StatelessWidget {
  const _Dock(this.go);

  final void Function(Scene) go;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: <Widget>[
      for (final (int i, IconData icon, String label, Color color, Scene to)
          in <(int, IconData, String, Color, Scene)>[
            (
              0,
              Icons.water_drop_rounded,
              'Back to the drops',
              const Color(0xFF1B86E8),
              Scene.drops,
            ),
            (
              1,
              Icons.music_note_rounded,
              'Music',
              const Color(0xFFE5446D),
              Scene.player,
            ),
            (
              2,
              Icons.tune_rounded,
              'Settings',
              const Color(0xFF6B4BE0),
              Scene.controls,
            ),
          ])
        Rise(
          i,
          child: RoundButton(
            icon: icon,
            label: label,
            fill: color,
            color: ink,
            size: 48,
            onPressed: () => go(to),
          ),
        ),
    ],
  );
}

class _Now extends StatelessWidget {
  const _Now(this.model);

  final LiquidModel model;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
    child: ValueListenableBuilder<int>(
      valueListenable: model.track,
      builder: (BuildContext context, int i, _) {
        final (String name, String who, double length, Color a, Color b) =
            tracks[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Rise(
                0,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CustomPaint(painter: Cover(a, b)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Rise(
              1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, maxLines: 1, style: _style(22, 700)),
                  const SizedBox(height: 2),
                  Text(who, maxLines: 1, style: _style(15, 500, dim)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Rise(
              2,
              child: ValueListenableBuilder<double>(
                valueListenable: model.position,
                builder: (BuildContext context, double at, _) => Column(
                  children: <Widget>[
                    Grabby(
                      child: GlassSlider(
                        value: at.clamp(0, length),
                        max: length,
                        activeColor: ink,
                        semanticsLabel: 'Position',
                        onChanged: (double v) => model.position.value = v,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(clockText(at), style: _style(12, 500, dim)),
                        Text(
                          '-${clockText(math.max(0, length - at))}',
                          style: _style(12, 500, dim),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Round extends StatelessWidget {
  const _Round({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 30,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: GlassPressable(
      onPressed: onPressed,
      semanticsLabel: label,
      radius: Round.pill,
      child: Center(
        child: Rise(
          0,
          child: Icon(icon, size: size, color: ink),
        ),
      ),
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.model, this.by);

  final LiquidModel model;
  final int by;

  @override
  Widget build(BuildContext context) => _Round(
    icon: by < 0 ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
    label: by < 0 ? 'Previous title' : 'Next title',
    onPressed: () {
      model.position.value = 0;
      model.track.value = (model.track.value + by) % tracks.length;
    },
  );
}

class _Play extends StatelessWidget {
  const _Play(this.model);

  final LiquidModel model;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: model.playing,
    builder: (BuildContext context, bool playing, _) => _Round(
      icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      label: playing ? 'Pause' : 'Play',
      size: 40,
      onPressed: () => model.playing.value = !playing,
    ),
  );
}

const List<(String, IconData)> _switches = <(String, IconData)>[
  ('Wi-Fi', Icons.wifi_rounded),
  ('Bluetooth', Icons.bluetooth_rounded),
  ('Focus', Icons.nightlight_round),
  ('Torch', Icons.flashlight_on_rounded),
];

class _Toggles extends StatelessWidget {
  const _Toggles(this.model, this.toggle);

  final LiquidModel model;
  final void Function(String, BuildContext) toggle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: ValueListenableBuilder<Set<String>>(
      valueListenable: model.lit,
      builder: (BuildContext context, Set<String> lit, _) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          for (int row = 0; row < 2; row++)
            Row(
              children: <Widget>[
                for (int i = row * 2; i < row * 2 + 2; i++)
                  Expanded(
                    child: Rise(
                      i,
                      child: Builder(
                        builder: (BuildContext context) {
                          final (String name, IconData icon) = _switches[i];
                          final bool on = lit.contains(name);
                          return Semantics(
                            toggled: on,
                            child: GlassPressable(
                              onPressed: () => toggle(name, context),
                              semanticsLabel: name,
                              radius: 24,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: ExcludeSemantics(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    AnimatedContainer(
                                      duration: Motion.base,
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: on
                                            ? _on
                                            : const Color(0x2EFFFFFF),
                                      ),
                                      child: Icon(icon, color: ink, size: 24),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      name,
                                      maxLines: 1,
                                      style: _style(12, 600, on ? ink : dim),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}

// A capsule that is a glass of liquid: drag to fill it.
class _Level extends StatefulWidget {
  const _Level(
    this.value,
    this.time, {
    required this.label,
    required this.icon,
    required this.colors,
  });

  final ValueNotifier<double> value;
  final ValueListenable<double> time;
  final String label;
  final IconData icon;
  final List<Color> colors;

  @override
  State<_Level> createState() => _LevelState();
}

class _LevelState extends State<_Level> {
  bool _ring = false;

  void _set(double v) => widget.value.value = v.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        void at(Offset p) => _set(1 - p.dy / room.maxHeight);
        String percent(double v) => '${(v.clamp(0.0, 1.0) * 100).round()} %';
        return FocusableActionDetector(
          onShowFocusHighlight: (bool on) => setState(() => _ring = on),
          mouseCursor: SystemMouseCursors.resizeUpDown,
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.arrowUp): _By(0.1),
            SingleActivator(LogicalKeyboardKey.arrowDown): _By(-0.1),
          },
          actions: <Type, Action<Intent>>{
            _By: CallbackAction<_By>(
              onInvoke: (_By i) {
                _set(widget.value.value + i.by);
                return null;
              },
            ),
          },
          child: Grabby(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: (TapDownDetails d) => at(d.localPosition),
              onVerticalDragStart: (DragStartDetails d) => at(d.localPosition),
              onVerticalDragUpdate: (DragUpdateDetails d) =>
                  at(d.localPosition),
              child: ValueListenableBuilder<double>(
                valueListenable: widget.value,
                builder: (BuildContext context, double v, Widget? child) =>
                    Semantics(
                      container: true,
                      slider: true,
                      label: widget.label,
                      value: percent(v),
                      increasedValue: percent(v + 0.1),
                      decreasedValue: percent(v - 0.1),
                      onIncrease: () => _set(v + 0.1),
                      onDecrease: () => _set(v - 0.1),
                      child: child,
                    ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(44),
                      side: _ring
                          ? const BorderSide(color: ink, width: 2)
                          : BorderSide.none,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(44),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Rise(
                          0,
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _Fill(
                                widget.value,
                                widget.time,
                                widget.colors,
                              ),
                            ),
                          ),
                        ),
                        Rise(
                          1,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Icon(
                                  widget.icon,
                                  color: ink,
                                  size: 28,
                                  shadows: _shade,
                                ),
                                const SizedBox(height: 4),
                                ExcludeSemantics(
                                  child: Text(
                                    widget.label,
                                    style: _style(
                                      12,
                                      700,
                                    ).copyWith(shadows: _shade),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

const List<Shadow> _shade = <Shadow>[
  Shadow(color: Color(0xB3000000), blurRadius: 8),
];

class _By extends Intent {
  const _By(this.by);

  final double by;
}

// The liquid in a capsule, with a surface that sways.
class _Fill extends CustomPainter {
  _Fill(this.value, this.time, this.colors)
    : super(repaint: Listenable.merge(<Listenable>[value, time]));

  final ValueListenable<double> value;
  final ValueListenable<double> time;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    final double level = size.height * (1 - value.value);
    final double swell = 5 * math.sin(value.value * math.pi);
    for (int layer = 0; layer < 2; layer++) {
      final Path path = Path()..moveTo(0, size.height);
      for (int i = 0; i <= 16; i++) {
        final double x = size.width * i / 16;
        path.lineTo(
          x,
          level + swell * math.sin(i * 0.5 + t * (2.2 - layer) + layer * 2),
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              colors[0].withValues(alpha: layer == 0 ? 0.45 : 0.85),
              colors[1].withValues(alpha: layer == 0 ? 0.45 : 0.9),
            ],
          ).createShader(Rect.fromLTRB(0, level, size.width, size.height)),
      );
    }
  }

  @override
  bool shouldRepaint(_Fill old) => old.value != value || old.time != time;
}
