import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_marks.dart';
import 'glass_overlays.dart';
import 'glass_pressable.dart';
import 'glass_segmented_control.dart';
import 'glass_slider.dart';

/// How a [GlassColorPicker] is shown.
enum GlassColorPickerStyle {
  /// A colour well that opens a popover.
  compact,

  /// The whole picker in place.
  inline,
}

/// The words of a [GlassColorPicker], English unless replaced.
@immutable
class GlassColorPickerLabels {
  /// Creates a [GlassColorPickerLabels].
  const GlassColorPickerLabels({
    this.swatches = 'Grid',
    this.spectrum = 'Spectrum',
    this.sliders = 'Sliders',
    this.red = 'Red',
    this.green = 'Green',
    this.blue = 'Blue',
    this.opacity = 'Opacity',
  });

  /// Name of the swatch page.
  final String swatches;

  /// Name of the spectrum page.
  final String spectrum;

  /// Name of the slider page.
  final String sliders;

  /// Red slider.
  final String red;

  /// Green slider.
  final String green;

  /// Blue slider.
  final String blue;

  /// Opacity slider.
  final String opacity;
}

/// The colours a [GlassColorPicker] offers by default.
const List<Color> _swatches = <Color>[
  Color(0xFFFF3B30),
  Color(0xFFFF9500),
  Color(0xFFFFCC00),
  Color(0xFF34C759),
  Color(0xFF00C7BE),
  Color(0xFF32ADE6),
  Color(0xFF007AFF),
  Color(0xFF5856D6),
  Color(0xFFAF52DE),
  Color(0xFFFF2D55),
  Color(0xFFA2845E),
  Color(0xFF8E8E93),
  Color(0xFFFFFFFF),
  Color(0xFFD1D1D6),
  Color(0xFF636366),
  Color(0xFF000000),
];

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Picks a colour from swatches, a spectrum or red, green and blue sliders,
/// with opacity: the counterpart of SwiftUI's `ColorPicker`.
///
/// The spectrum takes the arrow keys. The sliders reach every colour with the
/// keyboard and screen readers.
class GlassColorPicker extends StatelessWidget {
  /// Creates a [GlassColorPicker].
  const GlassColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
    required this.semanticsLabel,
    this.style = GlassColorPickerStyle.compact,
    this.supportsOpacity = true,
    this.swatches = _swatches,
    this.colorName,
    this.labels = const GlassColorPickerLabels(),
    this.tierPolicy,
    this.spec,
  });

  /// The chosen colour.
  final Color color;

  /// Called with the new colour; `null` disables the picker.
  final ValueChanged<Color>? onChanged;

  /// Accessibility label: what is coloured.
  final String semanticsLabel;

  /// Colour well or the whole picker.
  final GlassColorPickerStyle style;

  /// Whether the opacity can be changed.
  final bool supportsOpacity;

  /// Colours of the swatch page.
  final List<Color> swatches;

  /// Reads a colour out, `#RRGGBB` by default.
  final String Function(Color color)? colorName;

  /// Names of the pages and sliders.
  final GlassColorPickerLabels labels;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  String _name(Color c) => colorName?.call(c) ?? _hex(c);

  Future<void> _open(BuildContext context) => showGlassPopover<void>(
    context: context,
    tierPolicy: tierPolicy,
    spec: spec,
    builder: (BuildContext popover) =>
        _ColorPanel(picker: this, color: color, onChanged: onChanged),
  );

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    if (style == GlassColorPickerStyle.inline) {
      return GlassPlate(
        radius: theme.radii.row,
        tierPolicy: tierPolicy,
        spec: spec,
        padding: const EdgeInsets.all(16.0),
        // Narrower where there is less room.
        child: SizedBox(
          width: 288.0,
          child: _ColorPanel(picker: this, color: color, onChanged: onChanged),
        ),
      );
    }
    final bool enabled = onChanged != null;
    return Builder(
      builder: (BuildContext anchor) {
        final VoidCallback? open = enabled ? () => unawaited(_open(anchor)) : null;
        return MergeSemantics(
          child: Semantics(
            value: _name(color),
            child: GlassPressable(
              onPressed: open,
              semanticsLabel: semanticsLabel,
              child: SizedBox.square(
                dimension: 30.0,
                child: CustomPaint(painter: _SwatchPainter(color, theme.colors.label)),
              ),
            ),
          ),
        );
      },
    );
  }
}

// A round colour over a chequer board, which shows its opacity.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.color, this.ring);

  final Color color;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(Path()..addOval(rect));
    if (color.a < 1) _chequer(canvas, rect);
    canvas
      ..drawRect(rect, Paint()..color = color)
      ..restore()
      ..drawOval(
        rect.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = ring.withValues(alpha: 0.55),
      );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.color != color || old.ring != ring;
}

void _chequer(Canvas canvas, Rect rect) {
  const double square = 6.0;
  canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
  final Paint dark = Paint()..color = const Color(0xFFBDBDC2);
  for (int y = 0; y * square < rect.height; y++) {
    for (int x = y % 2; x * square < rect.width; x += 2) {
      canvas.drawRect(
        Rect.fromLTWH(
          rect.left + x * square,
          rect.top + y * square,
          square,
          square,
        ).intersect(rect),
        dark,
      );
    }
  }
}

class _ColorPanel extends StatefulWidget {
  const _ColorPanel({required this.picker, required this.color, required this.onChanged});

  final GlassColorPicker picker;
  final Color color;
  final ValueChanged<Color>? onChanged;

  @override
  State<_ColorPanel> createState() => _ColorPanelState();
}

class _ColorPanelState extends State<_ColorPanel> {
  late Color _color = widget.color;
  int _page = 0;

  @override
  void didUpdateWidget(_ColorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color) _color = widget.color;
  }

  void _set(Color next) {
    if (widget.onChanged == null || next == _color) return;
    setState(() => _color = next);
    widget.onChanged!(next);
  }

  // A new hue, which keeps the opacity.
  void _pick(Color next) => _set(next.withValues(alpha: _color.a));

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final GlassColorPicker picker = widget.picker;
    final GlassColorPickerLabels labels = picker.labels;
    final bool enabled = widget.onChanged != null;
    final TextStyle small = theme.typography.footnote.copyWith(color: theme.colors.label);

    Widget slider(String label, double value, double max, Color? active, ValueChanged<double> to) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(label, style: small)),
                  Text('${value.round()}', style: small),
                ],
              ),
            ),
            GlassSlider(
              value: value,
              max: max,
              divisions: max.toInt(),
              activeColor: active,
              semanticsLabel: label,
              onChanged: enabled ? to : null,
            ),
          ],
        );

    final Widget page = switch (_page) {
      0 => Wrap(
        alignment: WrapAlignment.center,
        children: <Widget>[
          for (final Color swatch in picker.swatches)
            GlassPressable(
              onPressed: enabled ? () => _pick(swatch) : null,
              semanticsLabel: picker._name(swatch),
              selected: swatch.toARGB32() & 0xFFFFFF == _color.toARGB32() & 0xFFFFFF,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.square(
                    dimension: 32.0,
                    child: CustomPaint(painter: _SwatchPainter(swatch, theme.colors.label)),
                  ),
                  if (swatch.toARGB32() & 0xFFFFFF == _color.toARGB32() & 0xFFFFFF)
                    GlassMark(
                      GlassMarkShape.check,
                      size: 16.0,
                      color: swatch.computeLuminance() > 0.4
                          ? const Color(0xFF000000)
                          : const Color(0xFFFFFFFF),
                    ),
                ],
              ),
            ),
        ],
      ),
      1 => _Spectrum(
        color: _color,
        label: labels.spectrum,
        name: picker._name,
        onChanged: enabled ? _pick : null,
      ),
      _ => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          slider(
            labels.red,
            _color.r * 255,
            255,
            const Color(0xFFFF453A),
            (double v) => _set(_color.withValues(red: v / 255)),
          ),
          slider(
            labels.green,
            _color.g * 255,
            255,
            const Color(0xFF30D158),
            (double v) => _set(_color.withValues(green: v / 255)),
          ),
          slider(
            labels.blue,
            _color.b * 255,
            255,
            const Color(0xFF0A84FF),
            (double v) => _set(_color.withValues(blue: v / 255)),
          ),
        ],
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GlassSegmentedControl<int>(
          groupValue: _page,
          onValueChanged: (int page) => setState(() => _page = page),
          children: <int, Widget>{
            0: Text(labels.swatches, maxLines: 1, overflow: TextOverflow.ellipsis),
            1: Text(labels.spectrum, maxLines: 1, overflow: TextOverflow.ellipsis),
            2: Text(labels.sliders, maxLines: 1, overflow: TextOverflow.ellipsis),
          },
        ),
        const SizedBox(height: 12.0),
        page,
        const SizedBox(height: 12.0),
        if (picker.supportsOpacity)
          slider(
            labels.opacity,
            _color.a * 100,
            100,
            null,
            (double v) => _set(_color.withValues(alpha: v / 100)),
          ),
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 30.0,
                child: CustomPaint(painter: _SwatchPainter(_color, theme.colors.label)),
              ),
              const SizedBox(width: 10.0),
              Text(
                _hex(_color),
                textDirection: TextDirection.ltr,
                style: small.copyWith(
                  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// A move in the spectrum: hue steps across and lightness steps down.
class _SpectrumIntent extends Intent {
  const _SpectrumIntent(this.across, this.down);

  final int across;
  final int down;
}

// Hue across; from white over the full colour to black going down.
class _Spectrum extends StatefulWidget {
  const _Spectrum({
    required this.color,
    required this.label,
    required this.name,
    required this.onChanged,
  });

  final Color color;
  final String label;
  final String Function(Color color) name;
  final ValueChanged<Color>? onChanged;

  @override
  State<_Spectrum> createState() => _SpectrumState();
}

class _SpectrumState extends State<_Spectrum> {
  static const double _height = 160.0;
  late Offset _at = _place(widget.color);
  // What this spectrum last chose, whose place need not be worked out again.
  Color? _chosen;
  bool _ring = false;

  static Offset _place(Color color) {
    final HSVColor hsv = HSVColor.fromColor(color);
    final double y = hsv.value >= 0.999 ? hsv.saturation / 2 : 1 - hsv.value / 2;
    return Offset(hsv.hue / 360, y.clamp(0.0, 1.0));
  }

  static Color _colorAt(Offset at) => HSVColor.fromAHSV(
    1,
    (at.dx * 360).clamp(0.0, 359.9),
    at.dy < 0.5 ? at.dy * 2 : 1,
    at.dy < 0.5 ? 1 : 2 - at.dy * 2,
  ).toColor();

  void _to(Offset at) {
    final Offset next = Offset(at.dx.clamp(0.0, 1.0), at.dy.clamp(0.0, 1.0));
    final Color color = _colorAt(next);
    setState(() => _at = next);
    _chosen = color;
    widget.onChanged?.call(color);
  }

  @override
  void didUpdateWidget(_Spectrum oldWidget) {
    super.didUpdateWidget(oldWidget);
    final Color now = widget.color.withValues(alpha: 1);
    if (oldWidget.color != widget.color && now.toARGB32() != _chosen?.toARGB32()) {
      _at = _place(widget.color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = widget.onChanged != null;
    const double step = 1 / 36;
    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      label: widget.label,
      value: widget.name(widget.color),
      increasedValue: widget.name(_colorAt(_at + const Offset(step, 0))),
      decreasedValue: widget.name(_colorAt(_at - const Offset(step, 0))),
      onIncrease: enabled ? () => _to(_at + const Offset(step, 0)) : null,
      onDecrease: enabled ? () => _to(_at - const Offset(step, 0)) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        includeFocusSemantics: false,
        onShowFocusHighlight: (bool value) => setState(() => _ring = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowLeft): _SpectrumIntent(-1, 0),
          SingleActivator(LogicalKeyboardKey.arrowRight): _SpectrumIntent(1, 0),
          SingleActivator(LogicalKeyboardKey.arrowUp): _SpectrumIntent(0, -1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _SpectrumIntent(0, 1),
        },
        actions: <Type, Action<Intent>>{
          _SpectrumIntent: CallbackAction<_SpectrumIntent>(
            onInvoke: (_SpectrumIntent i) {
              _to(_at + Offset(i.across * step, i.down * step));
              return null;
            },
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Size size = Size(constraints.maxWidth, _height);
            void touch(Offset p) => _to(Offset(p.dx / size.width, p.dy / size.height));
            return GestureDetector(
              excludeFromSemantics: true,
              onTapDown: enabled ? (TapDownDetails d) => touch(d.localPosition) : null,
              onPanStart: enabled ? (DragStartDetails d) => touch(d.localPosition) : null,
              onPanUpdate: enabled ? (DragUpdateDetails d) => touch(d.localPosition) : null,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  shape: SuperellipseBorder(
                    radius: theme.radii.tap,
                    side: _ring
                        ? BorderSide(color: theme.colors.sky.line, width: 2.0)
                        : BorderSide.none,
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: SuperellipseBorder(radius: theme.radii.tap)),
                  child: CustomPaint(size: size, painter: _SpectrumPainter(_at)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpectrumPainter extends CustomPainter {
  const _SpectrumPainter(this.at);

  final Offset at;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              for (int h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
              Color(0x00000000),
              Color(0xFF000000),
            ],
            stops: <double>[0, 0.5, 0.5, 1],
          ).createShader(rect),
      );
    final Offset mark = Offset(at.dx * size.width, at.dy * size.height);
    final Paint pen = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(
        mark,
        10,
        pen
          ..color = const Color(0x8A000000)
          ..strokeWidth = 5,
      )
      ..drawCircle(
        mark,
        10,
        pen
          ..color = const Color(0xFFFFFFFF)
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_SpectrumPainter old) => old.at != at;
}
