// ignore_for_file: library_private_types_in_public_api
// The small parts that every box is made of: what can be pressed, text that
// comes in, numbers that count, and the few layouts the stylesheet has.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'content.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';
import 'pull.dart';
import 'site_controller.dart';

class SiteScope extends InheritedWidget {
  const SiteScope({
    super.key,
    required this.look,
    required this.content,
    required this.controller,
    required super.child,
  });

  final SiteLook look;
  final SiteContent content;
  final SiteController controller;

  static SiteScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SiteScope>()!;

  /// The shell builds a new scope when the place, the entry, the filter or the
  /// window changes: the sections are const, and this is how they learn it.
  @override
  bool updateShouldNotify(SiteScope old) => true;
}

bool calmOf(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// How large the text is set in the system, as a factor.
double textFactor(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(100) / 100;

// ------------------------------------------------------------------ pressing

class TapState {
  const TapState(this.hovered, this.focused, this.pressed);
  final bool hovered, focused, pressed;
}

/// Everything that can be pressed: a link or a button, with a focus ring.
class Tap extends StatefulWidget {
  const Tap({
    super.key,
    required this.builder,
    this.onTap,
    this.url,
    this.button = false,
    this.label,
    this.radius = 14,
    this.ringOffset = 3,
    this.ringWidth = 2.5,
    this.focusNode,
    this.onFocus,
    this.onHover,
    this.onKey,
    this.selected,
    this.toggled,
    this.expanded,
    this.excludeFocus = false,
  });

  final Widget Function(BuildContext, TapState) builder;
  final VoidCallback? onTap;

  /// Makes it a link; followed when [onTap] is not given.
  final String? url;
  final bool button;
  final String? label;
  final double radius, ringOffset, ringWidth;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocus, onHover;
  final KeyEventResult Function(KeyEvent)? onKey;
  final bool? selected, toggled, expanded;

  /// For a second way to the same place: the keyboard passes it.
  final bool excludeFocus;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _hovered = false, _focused = false, _pressed = false;

  /// The focus came with a click: a browser draws no ring for that.
  bool _clicked = false;
  FocusNode? _own;
  FocusNode get _node =>
      widget.focusNode ??
      (_own ??= FocusNode(skipTraversal: widget.excludeFocus));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _press() {
    if (!Pulled.click) return;
    // A clicked link has the focus, so that the arrows go on from it.
    if (widget.focusNode != null && !_node.hasFocus) {
      _clicked = true;
      _node.requestFocus();
    }
    final tap = widget.onTap;
    if (tap != null) return tap();
    SiteScope.of(context).controller.follow(widget.url ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null || (widget.url?.isNotEmpty ?? false);
    if (!active) {
      return widget.builder(context, const TapState(false, false, false));
    }
    Widget child = widget.builder(
      context,
      TapState(_hovered, _focused, _pressed),
    );
    child = CustomPaint(
      foregroundPainter: _focused && !_clicked
          ? _Ring(
              widget.radius,
              widget.ringOffset,
              widget.ringWidth,
              DefaultTextStyle.of(context).style.color ?? kInk,
            )
          : null,
      child: child,
    );
    child = FocusableActionDetector(
      focusNode: _node,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (v) {
        setState(() => _hovered = v);
        widget.onHover?.call(v);
      },
      onFocusChange: (v) {
        if (!v) _clicked = false;
        widget.onFocus?.call(v);
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _press(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => _press(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _press,
        child: child,
      ),
    );
    if (widget.onKey != null) {
      child = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, e) => widget.onKey!(e),
        child: child,
      );
    }
    final link = !widget.button && (widget.url?.isNotEmpty ?? false);
    return MergeSemantics(
      child: Semantics(
        link: link,
        linkUrl: link ? Uri.tryParse(widget.url!) : null,
        button: !link,
        label: widget.label,
        selected: widget.selected,
        toggled: widget.toggled,
        expanded: widget.expanded,
        onTap: _press,
        child: child,
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.radius, this.offset, this.width, this.color);
  final double radius, offset, width;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grow = offset + width / 2;
    final rect = (Offset.zero & size).inflate(grow);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(math.max(0, radius + grow)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.radius != radius || old.color != color || old.offset != offset;
}

/// A part that leads somewhere lights up under the pointer or the finger.
/// [bleed] is how far the light goes beyond the text, like a negative margin.
class Lit extends StatelessWidget {
  const Lit({
    super.key,
    required this.child,
    this.url,
    this.bleed = EdgeInsets.zero,
    this.radius = 14,
    this.builder,
  });

  final Widget? child;
  final String? url;
  final EdgeInsets bleed;
  final double radius;
  final Widget Function(BuildContext, bool hovered)? builder;

  @override
  Widget build(BuildContext context) => Tap(
    url: url,
    radius: radius,
    builder: (context, s) => TweenAnimationBuilder<double>(
      tween: Tween<double>(end: s.pressed ? .16 : (s.hovered ? .11 : 0)),
      duration: Duration(milliseconds: calmOf(context) ? 0 : 200),
      curve: kEase,
      builder: (context, alpha, child) => CustomPaint(
        painter: _Wash(bleed, radius, Color.fromRGBO(255, 255, 255, alpha)),
        child: child,
      ),
      child: builder?.call(context, s.hovered) ?? child!,
    ),
  );
}

class _Wash extends CustomPainter {
  _Wash(this.bleed, this.radius, this.color);
  final EdgeInsets bleed;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bleed.inflateRect(Offset.zero & size),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Wash old) => old.color != color;
}

/// Goes along to another part, or up and away to another site.
class Arrow extends StatelessWidget {
  const Arrow(
    this.url, {
    super.key,
    required this.size,
    this.hovered = false,
    this.opacity = .6,
  });
  final String url;
  final double size, opacity;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final out = url.startsWith('http');
    return Eased(
      hovered,
      ms: 400,
      curve: kSpring,
      builder: (context, t, child) => Transform.translate(
        offset: out ? Offset(2 * t, -2 * t) : Offset(3 * t, 0),
        child: child,
      ),
      child: Eased(
        hovered,
        builder: (context, t, _) => SiteIcon(
          out ? 'out' : 'go',
          size: size,
          opacity: opacity + (1 - opacity) * t,
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- text coming

/// One box coming in. Its lines follow each other, then its numbers count.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    this.delay = 0,
    this.count = true,
    required this.child,
  });

  /// Seconds before the first line starts.
  final double delay;
  final bool count;
  final Widget child;

  static EntranceState? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Coming>()?.state;

  @override
  State<Entrance> createState() => EntranceState();
}

class EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  static const _line = 0.56, _count = 1.3;

  late final double seconds =
      widget.delay +
      math.max(36 * 0.04 + _line, widget.count ? 0.1 + _count : 0);
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (seconds * 1000).round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calmOf(context)) {
      controller.value = 1;
    } else if (!controller.isAnimating && controller.value == 0) {
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// How far the line number [i] has come, 0 to 1.
  double line(int i, double step) {
    final t = controller.value * seconds - widget.delay - i * step;
    return const Cubic(0.2, 0.8, 0.2, 1).transform(clampD(t / _line, 0, 1));
  }

  /// How far the numbers have counted.
  double get counted {
    if (!widget.count || controller.value == 1) return 1;
    final t = controller.value * seconds - widget.delay - 0.1;
    final p = 1 - clampD(t / _count, 0, 1);
    return 1 - p * p * p * p;
  }

  @override
  Widget build(BuildContext context) => _Coming(this, child: widget.child);
}

class _Coming extends InheritedWidget {
  const _Coming(this.state, {required super.child});
  final EntranceState state;
  @override
  bool updateShouldNotify(_Coming old) => false;
}

/// One line of a box: it grows into its place after the lines before it.
class Line extends StatelessWidget {
  const Line(this.index, {super.key, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final entrance = Entrance.of(context);
    if (entrance == null) return child;
    final look = SiteScope.of(context).look;
    final grow = look.s('textIn', 'grow') == 'grow';
    final step = look.n('textStep', 40) / 1000;
    final i = math.min(index, 35);
    return AnimatedBuilder(
      animation: entrance.controller,
      child: child,
      builder: (context, child) {
        final v = entrance.line(i, step);
        return Opacity(
          opacity: v,
          child: Transform.scale(scale: grow ? 0.8 + 0.2 * v : 1, child: child),
        );
      },
    );
  }
}

/// Numbers the lines of a box from top to bottom.
class Liner {
  int _next = 0;
  Widget call(Widget child) => Line(_next++, child: child);

  /// Keeps [count] numbers for lines that are built later, and gives the first.
  int take(int count) {
    final from = _next;
    _next += count;
    return from;
  }
}

/// "1.4M+" counting up to what it is.
class CountUp extends StatelessWidget {
  const CountUp(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  static String at(String text, double t) {
    final m = RegExp(r'^(\D*)(\d[\d.,]*)(.*)$').firstMatch(text);
    if (m == null || t >= 1) return text;
    final number = m[2]!;
    final digits = number.contains('.') ? number.split('.')[1].length : 0;
    final to = double.tryParse(number.replaceAll(',', ''));
    if (to == null) return text;
    var v = (to * t).toStringAsFixed(digits);
    if (number.contains(',')) {
      v = v.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');
    }
    return '${m[1]}$v${m[3]}';
  }

  @override
  Widget build(BuildContext context) {
    final entrance = Entrance.of(context);
    if (entrance == null ||
        SiteScope.of(context).look.s('countUp', 'on') != 'on') {
      return Text(text, style: style, maxLines: 1, softWrap: false);
    }
    return AnimatedBuilder(
      animation: entrance.controller,
      builder: (context, _) => Text(
        at(text, entrance.counted),
        semanticsLabel: text,
        style: style,
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}

// ------------------------------------------------------------------- layouts

/// Tells how large its child became, after each layout that changed it.
class MeasureSize extends SingleChildRenderObjectWidget {
  const MeasureSize({super.key, required this.onSize, super.child});
  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasure(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) =>
      renderObject.onSize = onSize;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onSize);
  ValueChanged<Size> onSize;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (_last != size) {
      _last = size;
      onSize(size);
    }
  }
}

/// `text-wrap: balance`: as narrow as it can be without one more line.
class Balanced extends SingleChildRenderObjectWidget {
  const Balanced({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();
}

class _RenderBalanced extends RenderProxyBox {
  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final loose = constraints.loosen();
    child.layout(loose, parentUsesSize: true);
    final full = child.size;
    if (loose.hasBoundedWidth && full.height > 0) {
      var low = math.min(
            full.width,
            child.getMinIntrinsicWidth(double.infinity),
          ),
          high = full.width;
      for (var i = 0; i < 8; i++) {
        final mid = (low + high) / 2;
        child.layout(loose.copyWith(maxWidth: mid), parentUsesSize: true);
        // A word that is broken apart makes it higher too.
        child.size.height > full.height + 0.5 ? low = mid : high = mid;
      }
      child.layout(
        loose.copyWith(maxWidth: math.min(full.width, high + 0.5)),
        parentUsesSize: true,
      );
    }
    size = constraints.constrain(child.size);
  }
}

/// Words in a row with a small square between them. A square that would start
/// a line is not drawn.
class Chain extends MultiChildRenderObjectWidget {
  const Chain({
    super.key,
    required this.fontSize,
    required this.color,
    this.step = 1.5,
    this.dot = 0.34,
    this.rowGap = 0,
    required super.children,
  });

  final double fontSize, step, dot, rowGap;
  final Color color;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderChain(fontSize * step, fontSize * dot, rowGap, color);

  @override
  void updateRenderObject(BuildContext context, _RenderChain renderObject) =>
      renderObject
        ..step = fontSize * step
        ..dot = fontSize * dot
        ..rowGap = rowGap
        ..color = color
        ..markNeedsLayout();
}

class _ChainData extends ContainerBoxParentData<RenderBox> {
  bool dotted = false;
}

class _RenderChain extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ChainData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ChainData> {
  _RenderChain(this.step, this.dot, this.rowGap, this.color);
  double step, dot, rowGap;
  Color color;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ChainData) child.parentData = _ChainData();
  }

  @override
  void performLayout() {
    final max = constraints.maxWidth;
    var x = 0.0, y = 0.0, line = 0.0, widest = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ChainData;
      c.layout(BoxConstraints(maxWidth: max), parentUsesSize: true);
      var left = x == 0 ? 0.0 : x + step;
      if (left + c.size.width > max && x > 0) {
        y += line + rowGap;
        line = 0;
        left = 0;
      }
      data
        ..offset = Offset(left, y)
        ..dotted = left > 0;
      x = left + c.size.width;
      widest = math.max(widest, x);
      line = math.max(line, c.size.height);
    }
    size = constraints.constrain(Size(widest, y + line));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ChainData;
      final at = offset + data.offset;
      if (data.dotted) {
        context.canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at + Offset(-step / 2, c.size.height / 2),
              width: dot,
              height: dot,
            ),
            Radius.circular(dot * 0.32),
          ),
          Paint()..color = color,
        );
      }
      context.paintChild(c, at);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// A grid of equally wide cells, as many rows as needed.
class Columns extends StatelessWidget {
  const Columns({
    super.key,
    required this.count,
    this.gapX = 0,
    this.gapY = 0,
    required this.children,
  });

  /// The same, with each of the children as one line.
  Columns lined(Liner line) => Columns(
    count: count,
    gapX: gapX,
    gapY: gapY,
    children: [for (final c in children) line(c)],
  );

  final int count;
  final double gapX, gapY;
  final List<Widget> children;

  /// `repeat(auto-fill, minmax(min(100%, least), 1fr))`
  static int fit(double width, double least, double gap) =>
      math.max(1, ((width + gap) / (least + gap)).floor());

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i += count) ...[
        if (i > 0) SizedBox(height: gapY),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var k = 0; k < count; k++) ...[
              if (k > 0) SizedBox(width: gapX),
              Expanded(
                child: i + k < children.length
                    ? children[i + k]
                    : const SizedBox(),
              ),
            ],
          ],
        ),
      ],
    ],
  );
}

/// A line between two parts of a box.
class Rule extends StatelessWidget {
  const Rule({super.key});
  @override
  Widget build(BuildContext context) => Container(height: 1, color: kLine);
}

/// The text of a box fades out at both of its ends.
class Faded extends StatelessWidget {
  const Faded({
    super.key,
    this.top = 26,
    this.bottom = 34,
    required this.child,
  });
  final double top, bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => ui.Gradient.linear(
      r.topCenter,
      r.bottomCenter,
      const [
        Color(0x00000000),
        Color(0xFF000000),
        Color(0xFF000000),
        Color(0x00000000),
      ],
      [
        0,
        clampD(top / math.max(r.height, 1), 0, .5),
        clampD(1 - bottom / math.max(r.height, 1), .5, 1),
        1,
      ],
    ),
    child: child,
  );
}

// --------------------------------------------------------------------- texts

/// Hyphenated words stay on one line, and no line starts with a dash.
String whole(String text) => text
    .replaceAll(RegExp(r' (?=[-–] )'), '\u00a0')
    // A word with a hyphen in it stays in one piece, as `.whole` does.
    .replaceAll(
      RegExp(r'(?<=[\p{L}\p{N}])-(?=[\p{L}\p{N}])', unicode: true),
      '-\u2060',
    );

/// A text whose names lead to their pages, each page once.
class LinkedText {
  LinkedText(this.names, [String here = '']) : _used = {here};
  final List<({String name, String url})> names;
  final Set<String> _used;

  final _done = <String, List<(String, String)>>{};

  /// The same answer for a text each time it is built.
  List<(String, String)> split(String text) => _done[text] ??= _split(text);

  List<(String, String)> _split(String text) {
    for (final n in names) {
      if (_used.contains(n.url)) continue;
      final at = placeOf(text, n.name);
      if (at < 0) continue;
      _used.add(n.url);
      return [
        ...split(text.substring(0, at)),
        (n.name, n.url),
        ...split(text.substring(at + n.name.length)),
      ];
    }
    return [(text, '')];
  }
}

/// A paragraph with underlined links, which the keyboard can reach one by one.
class LinkText extends StatefulWidget {
  const LinkText(
    this.parts, {
    super.key,
    required this.style,
    this.line,
    this.thickness = 1,
  });
  final double thickness;
  final List<(String, String)> parts;
  final TextStyle style;

  /// The underline of a link that is not pointed at.
  final Color? line;

  @override
  State<LinkText> createState() => _LinkTextState();
}

class _LinkTextState extends State<LinkText> {
  final _key = GlobalKey();
  final _taps = <TapGestureRecognizer>[];
  List<(String, Rect)> _boxes = const [];

  /// The link under the mouse.
  String? _over;

  void _measure() {
    final paragraph = _key.currentContext?.findRenderObject();
    if (!mounted || paragraph is! RenderParagraph) return;
    final boxes = <(String, Rect)>[];
    var at = 0;
    for (final (text, url) in widget.parts) {
      final length = whole(text).length;
      if (url.isNotEmpty) {
        final found = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + length),
        );
        if (found.isNotEmpty) boxes.add((url, found.first.toRect()));
      }
      at += length;
    }
    if (!listEquals(boxes, _boxes)) setState(() => _boxes = boxes);
  }

  @override
  void dispose() {
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final controller = SiteScope.of(context).controller;
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
    final spans = <InlineSpan>[];
    for (final (text, url) in widget.parts) {
      if (url.isEmpty) {
        spans.add(TextSpan(text: whole(text)));
        continue;
      }
      final tap = TapGestureRecognizer()
        ..onTap = () => Pulled.click ? controller.follow(url) : null;
      _taps.add(tap);
      spans.add(
        TextSpan(
          text: whole(text),
          recognizer: tap,
          mouseCursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _over = url),
          onExit: (_) => setState(() => _over = null),
          style: widget.style.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: _over == url
                ? widget.style.color
                : widget.line ?? const Color(0x73FFFFFF),
            decorationThickness: widget.thickness,
          ),
        ),
      );
    }
    return Stack(
      children: [
        RichText(
          key: _key,
          textScaler: MediaQuery.textScalerOf(context),
          text: TextSpan(style: widget.style, children: spans),
        ),
        for (final (url, rect) in _boxes)
          Positioned.fromRect(
            rect: rect,
            child: _LinkFocus(url: url),
          ),
      ],
    );
  }
}

/// The focus ring of a link in a text. The pointer goes to the text itself.
class _LinkFocus extends StatefulWidget {
  const _LinkFocus({required this.url});
  final String url;

  @override
  State<_LinkFocus> createState() => _LinkFocusState();
}

class _LinkFocusState extends State<_LinkFocus> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: FocusableActionDetector(
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => SiteScope.of(context).controller.follow(widget.url),
        ),
      },
      child: CustomPaint(
        foregroundPainter: _focused ? _Ring(2, 2, 2.5, kInk) : null,
      ),
    ),
  );
}

// ---------------------------------------------------------------- the buttons

/// The outlined pill: links to the outside, and the copy buttons.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.url,
    this.onTap,
    this.lead,
    this.out = false,
    this.fontSize,
    this.minHeight,
    this.padding,
    this.center = false,
  });

  final String label;
  final String? url;
  final VoidCallback? onTap;
  final Widget Function(double size, bool hovered)? lead;
  final bool out, center;
  final double? fontSize, minHeight, padding;

  @override
  Widget build(BuildContext context) {
    final look = SiteScope.of(context).look;
    final f =
        fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? look.rem;
    return Tap(
      url: url,
      onTap: onTap,
      button: url == null,
      radius: 999,
      builder: (context, s) => Eased(
        s.hovered,
        builder: (context, t, _) {
          // White fills it, and what is on it turns black on the way.
          final style = look.body(
            f,
            weight: look.wBold,
            height: 1.25,
            color: Color.lerp(kInk, kBlack, t)!,
          );
          return Container(
            constraints: BoxConstraints(
              minHeight: minHeight ?? math.max(44, f * 2.7),
            ),
            padding: EdgeInsets.symmetric(horizontal: padding ?? f * 1.05),
            decoration: BoxDecoration(
              color: kWhite.withValues(alpha: t),
              borderRadius: BorderRadius.circular(999),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xD9FFFFFF), width: 1.5),
            ),
            child: DefaultTextStyle.merge(
              style: style.copyWith(shadows: s.hovered ? const [] : null),
              child: Row(
                mainAxisSize: center ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (lead != null) ...[
                    lead!(f * 1.1, s.hovered),
                    SizedBox(width: f * .4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (out) ...[
                    SizedBox(width: f * .4),
                    SiteIcon('out', size: f * 1.1),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Copies a text and says so for a moment.
class CopyButton extends StatefulWidget {
  const CopyButton({
    super.key,
    required this.value,
    required this.label,
    this.fontSize,
    this.minHeight,
    this.padding,
  });
  final String value, label;
  final double? fontSize, minHeight, padding;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  String? _said;
  Timer? _timer;

  Future<void> _copy() async {
    var said = 'Copied';
    try {
      await Clipboard.setData(ClipboardData(text: widget.value));
    } catch (_) {
      said = 'Press and hold to copy';
    }
    if (!mounted) return;
    setState(() => _said = said);
    _timer?.cancel();
    _timer = Timer(
      const Duration(milliseconds: 1800),
      () => setState(() => _said = null),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: _said != null,
    child: Pill(
      label: _said ?? widget.label,
      onTap: _copy,
      fontSize: widget.fontSize,
      minHeight: widget.minHeight,
      padding: widget.padding,
      lead: (s, _) => SiteIcon('copy', size: s * .9, opacity: .86),
    ),
  );
}

/// A picture of the content, or the first letter of its name.
class Picture extends StatelessWidget {
  const Picture(
    this.src,
    this.name, {
    super.key,
    required this.size,
    this.radius = .27,
    this.letter,
  });
  final String src, name;
  final double size, radius;
  final double? letter;

  @override
  Widget build(BuildContext context) {
    final look = SiteScope.of(context).look;
    final fallback = Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4D4D4E), Color(0xFF313132)],
        ),
      ),
      child: Text(
        name.trim().isEmpty ? '' : name.trim().substring(0, 1),
        textScaler: TextScaler.noScaling,
        style: look.body(
          letter ?? size * .4,
          weight: look.wHeavy,
          height: 1.2,
          color: kWhite,
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * radius),
        child: SizedBox.square(
          dimension: size,
          child: src.isEmpty
              ? fallback
              : Image.asset(
                  src,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, e, s) => fallback,
                ),
        ),
      ),
    );
  }
}

/// A heading that screen readers can jump to.
class Heading extends StatelessWidget {
  const Heading(this.level, {super.key, required this.child});
  final int level;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, headingLevel: level, child: child);
}
