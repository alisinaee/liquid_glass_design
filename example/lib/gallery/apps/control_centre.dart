/// A control centre: tiles that open on a long press while their neighbours give way, two
/// capsules that stretch like rubber, and a focus pill that flows apart into its modes.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart' hide Type;
import 'art.dart';
import 'shared.dart';

const double _gap = 14;
const Color _on = Color(0xFF0066D6);
const Springy _rubber = Springy(0.34, 0.6);

// The places of the tiles in a grid of four: column, row, columns, rows.
const Map<String, (int, int, int, int)> _places =
    <String, (int, int, int, int)>{
      'network': (0, 0, 2, 2),
      'media': (2, 0, 2, 2),
      'rotation': (0, 2, 1, 1),
      'mirror': (1, 2, 1, 1),
      'brightness': (2, 2, 1, 2),
      'volume': (3, 2, 1, 2),
      'focus': (0, 3, 2, 1),
      'torch': (0, 4, 1, 1),
      'timer': (1, 4, 1, 1),
      'calculator': (2, 4, 1, 1),
      'camera': (3, 4, 1, 1),
    };

// The tiles of one button: icon, name and the colour of the glass while on.
const Map<String, (IconData, String, Color)> _single =
    <String, (IconData, String, Color)>{
      'rotation': (
        Icons.screen_lock_rotation_rounded,
        'Rotation lock',
        Color(0xCCB4232F),
      ),
      'mirror': (Icons.cast_rounded, 'Screen mirroring', Color(0xCC0066D6)),
      'torch': (Icons.flashlight_on_rounded, 'Torch', Color(0xCC9A6400)),
      'timer': (Icons.timer_outlined, 'Timer', Color(0xCCA8480A)),
      'calculator': (Icons.calculate_outlined, 'Calculator', Color(0xCC5B4BD6)),
      'camera': (Icons.photo_camera_outlined, 'Camera', Color(0xCC1A7F47)),
    };

const List<(String, IconData, String)> _network = <(String, IconData, String)>[
  ('flight', Icons.airplanemode_active_rounded, 'Flight mode'),
  ('mobile', Icons.signal_cellular_alt_rounded, 'Mobile data'),
  ('wifi', Icons.wifi_rounded, 'Wi-Fi'),
  ('bluetooth', Icons.bluetooth_rounded, 'Bluetooth'),
];

const List<(String, IconData)> _modes = <(String, IconData)>[
  ('Quiet', Icons.nightlight_round),
  ('Work', Icons.work_outline_rounded),
  ('Sleep', Icons.bed_outlined),
];

class ControlCentreApp extends StatefulWidget {
  const ControlCentreApp({super.key});

  @override
  State<ControlCentreApp> createState() => _ControlCentreAppState();
}

class _ControlCentreAppState extends State<ControlCentreApp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController.unbounded(
    vsync: this,
  );
  final ValueNotifier<double> _brightness = ValueNotifier<double>(0.75);
  final ValueNotifier<double> _volume = ValueNotifier<double>(0.5);
  final FocusNode _node = FocusNode(debugLabel: 'control centre');
  final Set<String> _lit = <String>{'wifi', 'bluetooth'};
  String? _open;
  bool _opening = false;
  bool _split = false;
  int? _mode;
  int _song = 0;
  bool _playing = false;

  @override
  void dispose() {
    _grow.dispose();
    _brightness.dispose();
    _volume.dispose();
    _node.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() {
    if (!_lit.remove(id)) _lit.add(id);
  });

  void _expand(String id) {
    if (_open != null && _opening) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _open = id;
      _opening = true;
    });
    _node.requestFocus();
    _grow.springTo(context, 1, spring: Motion.hero);
  }

  void _shut() {
    if (!_opening) return;
    setState(() => _opening = false);
    _grow.springTo(context, 0);
    _node.requestFocus();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (_opening) {
      _shut();
    } else if (_split) {
      setState(() => _split = false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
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
          final double top = pad.top + 60;
          final double height = size.height - top - pad.bottom - 12;
          final double cell = <double>[
            (size.width - 40 - 3 * _gap) / 4,
            (height - 4 * _gap) / 5,
            92,
          ].reduce(math.min);
          final Offset origin = Offset(
            (size.width - 4 * cell - 3 * _gap) / 2,
            top + math.max(0, (height - 5 * cell - 4 * _gap) / 2),
          );
          Rect place(String id) {
            final (int x, int y, int w, int h) = _places[id]!;
            return Rect.fromLTWH(
              origin.dx + x * (cell + _gap),
              origin.dy + y * (cell + _gap),
              w * cell + (w - 1) * _gap,
              h * cell + (h - 1) * _gap,
            );
          }

          return GlassScene(
            background: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: BandsPainter(light: _brightness),
              ),
            ),
            child: ListenableBuilder(
              listenable: _grow,
              builder: (BuildContext context, _) {
                final double t = _grow.value;
                final String? open = _open;
                final List<String> order = <String>[
                  for (final String id in _places.keys)
                    if (id != open) id,
                  ?open,
                ];
                return Stack(
                  children: <Widget>[
                    // A tap beside an open tile closes it.
                    if (_opening)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTap: _shut,
                        ),
                      ),
                    Positioned(
                      left: 12,
                      top: pad.top + 8,
                      child: const BackGlass(),
                    ),
                    for (final String id in order)
                      _tile(id, place, size, pad, t),
                  ],
                );
              },
            ),
          );
        },
      ),
    ),
  );

  // Where a tile is while [open] grows: the open one on its way to the middle, the others
  // pushed away from it and gone.
  Widget _tile(
    String id,
    Rect Function(String) place,
    Size size,
    EdgeInsets pad,
    double t,
  ) {
    final Rect home = place(id);
    final String? open = _open;
    Rect rect = home;
    double presence = 1;
    double own = 0;
    if (open == id) {
      own = t;
      final bool capsule = id == 'brightness' || id == 'volume';
      final double width = math.min(size.width - 48, capsule ? 132 : 340);
      final double height = math.min(
        size.height - pad.top - pad.bottom - 96,
        capsule ? 360 : (id == 'media' ? 380 : 300),
      );
      rect = Rect.lerp(
        home,
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: width,
          height: height,
        ),
        t,
      )!;
    } else if (open != null) {
      final Offset away = home.center - place(open).center;
      rect = home
          .shift(away / math.max(away.distance, 1) * 36 * t)
          .deflate(8 * t.clamp(0.0, 1.0));
      presence = (1 - t * 1.25).clamp(0.0, 1.0);
    }
    return Positioned.fromRect(
      key: ValueKey<String>(id),
      rect: rect,
      child: presence <= 0
          ? const SizedBox()
          : IgnorePointer(
              ignoring: _opening && open != id,
              child: ExcludeFocus(
                excluding: _opening && open != id,
                child: _body(id, rect.size, own, presence),
              ),
            ),
    );
  }

  Widget _body(String id, Size size, double t, double presence) {
    switch (id) {
      case 'brightness':
        return _Capsule(
          value: _brightness,
          icon: Icons.light_mode_rounded,
          label: 'Brightness',
          presence: presence,
          onLongPress: () => _expand(id),
        );
      case 'volume':
        return _Capsule(
          value: _volume,
          icon: Icons.volume_up_rounded,
          label: 'Volume',
          presence: presence,
          onLongPress: () => _expand(id),
        );
      case 'network':
        return _panel(
          id,
          t,
          presence,
          label: 'Connections',
          small: _networkSmall(),
          large: _networkLarge(),
          largeSize: const Size(340, 300),
        );
      case 'media':
        return _panel(
          id,
          t,
          presence,
          label: 'Music',
          small: _mediaSmall(),
          large: _mediaLarge(),
          largeSize: const Size(340, 380),
        );
      case 'focus':
        return _focus(size, presence);
      default:
        final (IconData icon, String name, Color colour) = _single[id]!;
        final bool on = _lit.contains(id);
        return GlassSurface(
          borderRadius: Round.pill,
          presence: presence,
          tint: on ? colour : null,
          interactive: true,
          child: Opacity(
            opacity: presence,
            child: SizedBox.expand(
              child: GlassPressable(
                onPressed: () => _toggle(id),
                semanticsLabel: name,
                selected: on,
                radius: Round.pill,
                child: Icon(icon, size: 28),
              ),
            ),
          ),
        );
    }
  }

  // A tile with a small and a large face: it opens on a long press, or with its button.
  Widget _panel(
    String id,
    double t,
    double presence, {
    required String label,
    required Widget small,
    required Widget large,
    required Size largeSize,
  }) => Semantics(
    container: true,
    label: label,
    onLongPress: () => _expand(id),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onLongPress: () => _expand(id),
      child: GlassSurface(
        borderRadius: 30,
        presence: presence,
        child: Opacity(
          opacity: presence,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (t < 0.5)
                Opacity(
                  opacity: (1 - t * 2.5).clamp(0.0, 1.0),
                  child: FittedBox(
                    child: SizedBox.square(dimension: 168, child: small),
                  ),
                ),
              if (t > 0.4)
                Opacity(
                  opacity: ((t - 0.4) * 2).clamp(0.0, 1.0),
                  child: FittedBox(
                    child: SizedBox.fromSize(size: largeSize, child: large),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _round(String id, IconData icon, String name, {double size = 64}) =>
      RoundButton(
        icon: icon,
        label: name,
        size: size,
        selected: _lit.contains(id),
        fill: _lit.contains(id) ? _on : const Color(0x24FFFFFF),
        onPressed: () => _toggle(id),
      );

  Widget _more(String id, String name) => RoundButton(
    icon: Icons.open_in_full_rounded,
    label: 'Open $name',
    size: 28,
    iconSize: 14,
    onPressed: () => _expand(id),
  );

  Widget _networkSmall() => Stack(
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final (String id, IconData icon, String name) in _network)
              _round(id, icon, name),
          ],
        ),
      ),
      Center(child: _more('network', 'connections')),
    ],
  );

  Widget _networkLarge() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    child: Column(
      children: <Widget>[
        _head('Connections'),
        const SizedBox(height: 4),
        for (final (String id, IconData icon, String name) in _network)
          Expanded(
            child: Row(
              children: <Widget>[
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: type(16, weight: 500))),
                GlassSwitch(
                  value: _lit.contains(id),
                  semanticsLabel: name,
                  onChanged: (_) => _toggle(id),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _head(String title) => Row(
    children: <Widget>[
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: type(20, weight: 700)),
        ),
      ),
      RoundButton(icon: Icons.close_rounded, label: 'Close', onPressed: _shut),
    ],
  );

  Widget _transport(double size) {
    Widget button(IconData icon, String name, VoidCallback onPressed) =>
        RoundButton(
          icon: icon,
          label: name,
          size: size,
          iconSize: size * 0.6,
          onPressed: onPressed,
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        button(
          Icons.skip_previous_rounded,
          'Previous title',
          () => setState(() => _song = (_song - 1) % tracks.length),
        ),
        button(
          _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          _playing ? 'Pause' : 'Play',
          () => setState(() => _playing = !_playing),
        ),
        button(
          Icons.skip_next_rounded,
          'Next title',
          () => setState(() => _song = (_song + 1) % tracks.length),
        ),
      ],
    );
  }

  Widget _mediaSmall() {
    final Track song = tracks[_song];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 52,
                child: Cover(song.album, radius: 10),
              ),
              const Spacer(),
              _more('media', 'music'),
            ],
          ),
          const Spacer(),
          Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type(15, weight: 700),
          ),
          Text(
            song.album.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type(
              12,
              color: AppleTheme.of(context).colors.secondaryLabel,
            ),
          ),
          _transport(44),
        ],
      ),
    );
  }

  Widget _mediaLarge() {
    final Track song = tracks[_song];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: <Widget>[
          _head('Music'),
          const SizedBox(height: 8),
          Expanded(
            child: AspectRatio(aspectRatio: 1, child: Cover(song.album)),
          ),
          const SizedBox(height: 10),
          Text(
            '${song.title} · ${song.album.artist}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type(15, weight: 600),
          ),
          const SizedBox(height: 4),
          _transport(56),
        ],
      ),
    );
  }

  // One pill that flows apart into a way back and three modes.
  Widget _focus(Size size, double presence) {
    final double cell = size.height;
    final int? mode = _mode;
    return GlassMerge(
      spacing: 20,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          if (!_split)
            Positioned.fill(
              child: GlassSurface(
                glassId: 'focus',
                presence: presence,
                borderRadius: Round.pill,
                tint: mode == null ? null : const Color(0xCC5B4BD6),
                interactive: true,
                child: SizedBox.expand(
                  child: GlassPressable(
                    onPressed: () => setState(() => _split = true),
                    semanticsLabel: mode == null
                        ? 'Focus: off'
                        : 'Focus: ${_modes[mode].$1}',
                    radius: Round.pill,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          mode == null
                              ? Icons.do_not_disturb_on_outlined
                              : _modes[mode].$2,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            mode == null ? 'Focus' : _modes[mode].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type(15, weight: 600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            for (int i = 0; i < _modes.length; i++)
              Positioned(
                // Three drops in the room of the pill, close enough to touch.
                left: i * (size.width - cell * 0.72) / 2,
                top: cell * 0.14,
                width: cell * 0.72,
                height: cell * 0.72,
                child: GlassSurface(
                  glassId: i == 0 ? 'focus' : _modes[i].$1,
                  presence: presence,
                  borderRadius: Round.pill,
                  tint: mode == i ? const Color(0xCC5B4BD6) : null,
                  child: SizedBox.expand(
                    child: GlassPressable(
                      onPressed: () => setState(() {
                        _mode = mode == i ? null : i;
                        _split = false;
                      }),
                      semanticsLabel: '${_modes[i].$1} focus',
                      selected: mode == i,
                      radius: Round.pill,
                      minSize: 32,
                      child: Icon(_modes[i].$2),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// A capsule to pull up and down. Past its ends it gets longer and thinner, and swings back.
class _Capsule extends StatefulWidget {
  const _Capsule({
    required this.value,
    required this.icon,
    required this.label,
    required this.presence,
    required this.onLongPress,
  });

  final ValueNotifier<double> value;
  final IconData icon;
  final String label;
  final double presence;
  final VoidCallback onLongPress;

  @override
  State<_Capsule> createState() => _CapsuleState();
}

class _CapsuleState extends State<_Capsule>
    with SingleTickerProviderStateMixin {
  // How far it is pulled past an end, in pixels: above zero past the top.
  late final AnimationController _over = AnimationController.unbounded(
    vsync: this,
  );
  final FocusNode _node = FocusNode();
  double _raw = 0;
  bool _focused = false;

  @override
  void dispose() {
    _over.dispose();
    _node.dispose();
    super.dispose();
  }

  void _by(double step) =>
      widget.value.value = (widget.value.value + step).clamp(0.0, 1.0);

  void _pull(DragUpdateDetails d) {
    final double height = context.size!.height;
    _raw -= d.primaryDelta! / height;
    widget.value.value = _raw.clamp(0.0, 1.0);
    if (Motion.calm(context)) return;
    _over.value = rubberBand((_raw - widget.value.value) * height, 40);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) => ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[_over, widget.value]),
      builder: (BuildContext context, _) {
        final double over = _over.value;
        final double v = widget.value.value;
        final double stretch = over.abs();
        final String percent = '${(v * 100).round()} %';
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              left: stretch * 0.18,
              right: stretch * 0.18,
              top: over > 0 ? -over : 0,
              bottom: over < 0 ? over : 0,
              child: Semantics(
                container: true,
                slider: true,
                label: widget.label,
                value: percent,
                increasedValue: '${(math.min(1, v + 0.1) * 100).round()} %',
                decreasedValue: '${(math.max(0, v - 0.1) * 100).round()} %',
                onIncrease: () => _by(0.1),
                onDecrease: () => _by(-0.1),
                onLongPress: widget.onLongPress,
                child: FocusableActionDetector(
                  focusNode: _node,
                  includeFocusSemantics: false,
                  mouseCursor: SystemMouseCursors.resizeUpDown,
                  onShowFocusHighlight: (bool on) =>
                      setState(() => _focused = on),
                  shortcuts: const <ShortcutActivator, Intent>{
                    SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(
                      0.1,
                    ),
                    SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(
                      -0.1,
                    ),
                    SingleActivator(LogicalKeyboardKey.enter): _OpenIntent(),
                  },
                  actions: <Type, Action<Intent>>{
                    _StepIntent: CallbackAction<_StepIntent>(
                      onInvoke: (_StepIntent i) {
                        _by(i.step);
                        return null;
                      },
                    ),
                    _OpenIntent: CallbackAction<_OpenIntent>(
                      onInvoke: (_) {
                        widget.onLongPress();
                        return null;
                      },
                    ),
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onLongPress: widget.onLongPress,
                    onVerticalDragStart: (_) {
                      _over.stop();
                      _raw = widget.value.value;
                    },
                    onVerticalDragUpdate: _pull,
                    onVerticalDragEnd: (_) =>
                        _over.springTo(this.context, 0, spring: _rubber),
                    child: GlassSurface(
                      borderRadius: lerpDouble(30, 44, 0.3)!,
                      presence: widget.presence,
                      child: Opacity(
                        opacity: widget.presence,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: v,
                                widthFactor: 1,
                                child: const ColoredBox(
                                  color: Color(0xE6F5F5F7),
                                ),
                              ),
                            ),
                            Align(
                              alignment: const Alignment(0, 0.78),
                              child: Icon(
                                widget.icon,
                                size: 28,
                                color: v > 0.2
                                    ? const Color(0xFF101014)
                                    : const Color(0xFFF5F5F7),
                              ),
                            ),
                            if (_focused)
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.fromBorderSide(
                                    BorderSide(
                                      color: Color(0xFF6AB7FF),
                                      width: 3,
                                    ),
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(30),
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
            ),
          ],
        );
      },
    ),
  );
}

class _StepIntent extends Intent {
  const _StepIntent(this.step);

  final double step;
}

class _OpenIntent extends Intent {
  const _OpenIntent();
}

/// Bold bands and discs, for the glass to bend. [light] is the brightness of the screen.
class BandsPainter extends CustomPainter {
  BandsPainter({this.light, this.time})
    : super(repaint: Listenable.merge(<Listenable?>[light, time]));

  final ValueListenable<double>? light;
  final ValueListenable<double>? time;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double t = time?.value ?? 0;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF111433),
    );
    const List<Color> colours = <Color>[
      Color(0xFF3B5BFF),
      Color(0xFF00C2C7),
      Color(0xFFFF4F8B),
      Color(0xFFFFA63D),
      Color(0xFF7C4DFF),
    ];
    for (int i = 0; i < colours.length; i++) {
      final double y = h * (0.08 + i * 0.22) + math.sin(t * 0.8 + i) * 14;
      canvas.drawPath(
        Path()
          ..moveTo(-40, y + h * 0.12)
          ..cubicTo(
            w * 0.3,
            y - h * 0.12,
            w * 0.6,
            y + h * 0.16,
            w + 40,
            y - 20,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(18, h * (i.isEven ? 0.07 : 0.035))
          ..color = colours[i],
      );
    }
    canvas.drawCircle(
      Offset(w * 0.8, h * 0.2 + math.sin(t) * 10),
      w * 0.16,
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawCircle(
      Offset(w * 0.15, h * 0.78),
      w * 0.22,
      Paint()..color = const Color(0xFF00C2C7),
    );
    final double dim = (1 - (light?.value ?? 1)) * 0.75;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, dim),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BandsPainter old) => false;
}
