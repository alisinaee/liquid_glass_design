// The bar at the top: one piece of glass with all buttons, and a light spot
// that slides under them.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'glass_box.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';
import 'site_controller.dart';
import 'widgets.dart';

class Dock extends StatefulWidget {
  const Dock({super.key, this.paper, this.onPaper});

  /// The colours of the simple page, or null on the glass.
  final ({Color back, Color full, Color line})? paper;

  /// In the simple mode the menu is a short list with a light or dark button.
  final VoidCallback? onPaper;

  @override
  State<Dock> createState() => _DockState();
}

class _DockState extends State<Dock> {
  final _keys = List.generate(4, (_) => GlobalKey());
  final _bar = GlobalKey();
  Rect? _spot;
  int? _over;
  Size? _size;

  /// Whether the light drop was seen: without a place to come from it only
  /// fades in.
  bool _lit = false;
  double? _down;
  bool _menu = false;

  void _measure(int? at) {
    if (!mounted) return;
    final bar = _bar.currentContext?.findRenderObject();
    final item = at == null
        ? null
        : _keys[at].currentContext?.findRenderObject();
    if (bar is! RenderBox || item is! RenderBox || !item.hasSize) return;
    final next = item.localToGlobal(Offset.zero, ancestor: bar) & item.size;
    if (next != _spot) setState(() => _spot = next);
  }

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final look = scope.look;
    final c = scope.controller;
    final paper = widget.paper;
    final simple = c.scene == SiteScene.simple;
    final f = simple
        ? clampD(9.3 + .00395 * look.vw, 15, 18) * look.barK
        : look.dockFont;
    final dockFont = look.small ? look.dockFont : f;
    final inset = 5 * look.barK;
    final radius = (look.radius < look.dockH / 2
        ? look.radius
        : look.dockH / 2);
    final ink = paper?.full ?? kInk;
    final icons = look.s('barWords', 'words') == 'icons';
    final current = c.scene == SiteScene.home
        ? 0
        : c.scene == SiteScene.menu
        ? 1
        : null;
    final at = _over ?? current;
    final slides = _lit;
    _lit = at != null && _spot != null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure(at));

    Widget item(
      int i,
      String label, {
      required Widget Function(bool pressed) lead,
      VoidCallback? onTap,
      String? url,
      bool hideWord = false,
      String? words,
      bool? toggled,
      bool? expanded,
    }) {
      final hide = icons || hideWord;
      return Tap(
        key: _keys[i],
        onTap: onTap,
        url: url,
        button: url == null,
        radius: radius - inset,
        ringOffset: -3,
        label: hide ? label : null,
        toggled: toggled,
        expanded: expanded,
        onHover: (v) => setState(() => _over = v ? i : null),
        builder: (context, s) => Container(
          constraints: BoxConstraints(minWidth: 44 * look.barK),
          height: look.dockH - inset * 2,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: dockFont * (look.tiny ? .56 : (look.small ? .8 : .95)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              lead(s.pressed),
              if (!hide) ...[
                SizedBox(width: dockFont * (look.small ? .36 : .5)),
                Text(words ?? label),
              ],
            ],
          ),
        ),
      );
    }

    Widget Function(bool) icon(String name) =>
        (_) => SiteIcon(name, size: dockFont * 1.25, shadow: paper == null);

    final open = simple ? _menu : c.scene == SiteScene.menu;
    final items = [
      item(
        0,
        'Home',
        lead: icon('home'),
        onTap: c.goHome,
        hideWord: look.small,
      ),
      item(
        1,
        open ? 'Close' : 'Menu',
        lead: (pressed) => AnimatedRotation(
          turns: open ? .25 : 0,
          duration: Duration(milliseconds: calmOf(context) ? 0 : 550),
          curve: kSpring,
          child: icon('menu')(pressed),
        ),
        expanded: open,
        onTap: simple ? () => setState(() => _menu = !_menu) : c.toggleMenu,
      ),
      // A finger or the mouse that slides the knob switches it too.
      Listener(
        onPointerDown: (e) => _down = e.position.dx,
        onPointerUp: (e) {
          final way = e.position.dx - (_down ?? e.position.dx);
          _down = null;
          if (way.abs() < 10 || way.abs() > 64 || (way > 0) == simple) return;
          // Below this the release is a click too, which switches it itself.
          if (way.abs() >= 18) c.toggleSimple();
        },
        child: item(
          2,
          'Simple',
          lead: (pressed) => _Switch(
            on: simple,
            pressed: pressed,
            font: dockFont,
            ink: ink,
            flip: paper?.back ?? kBlack,
            angle: look.n('angle', -28),
          ),
          toggled: simple,
          onTap: c.toggleSimple,
        ),
      ),
      item(
        3,
        'PDF',
        lead: icon('save'),
        url: scope.content.profile.resume,
        onTap: () => c.save(scope.content.profile.resume),
      ),
    ];

    final style = look.body(
      dockFont,
      weight: look.wBold,
      height: 1.2,
      spacing: -.01,
      color: ink,
    );
    Widget bar = DefaultTextStyle(
      style: style.copyWith(shadows: paper == null ? kHalo : const []),
      child: MeasureSize(
        onSize: (s) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && s != _size) setState(() => _size = s);
          });
        },
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: Stack(
            key: _bar,
            children: [
              if (_spot != null)
                AnimatedPositioned(
                  duration: Duration(
                    milliseconds: calmOf(context) || !slides ? 0 : 600,
                  ),
                  curve: kSpring,
                  left: _spot!.left,
                  top: _spot!.top,
                  width: _spot!.width,
                  height: _spot!.height,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    curve: kEase,
                    opacity: at == null ? 0 : 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius - inset),
                        color: paper == null
                            ? const Color(0x2BFFFFFF)
                            : ink.withValues(alpha: .09),
                        border: paper == null
                            ? Border.all(color: const Color(0x21FFFFFF))
                            : null,
                      ),
                    ),
                  ),
                ),
              Row(mainAxisSize: MainAxisSize.min, children: items),
            ],
          ),
        ),
      ),
    );

    if (paper == null) {
      bar = GlassBox(
        bar: true,
        radius: radius,
        shift: 0,
        scale: 0,
        glow: .2,
        lens: 0,
        child: bar,
      );
    } else {
      bar = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 10),
              blurRadius: 30,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                color: paper.back.withValues(alpha: .8),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: paper.line),
              ),
              child: bar,
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        if (simple && _menu)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _menu = false),
            ),
          ),
        Positioned(
          top: look.dockGap,
          left: 0,
          right: 0,
          child: Semantics(
            container: true,
            label: 'Site',
            explicitChildNodes: true,
            child: Center(
              child: SizedBox(
                height: look.dockH,
                // Large text makes the whole bar fit the screen.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: _size?.width,
                    height: look.dockH,
                    child: bar,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (simple && _menu)
          Positioned(
            top: look.dockGap + look.dockH + 12,
            left: 0,
            right: 0,
            child: Center(child: _list(scope, paper!, style)),
          ),
      ],
    );
  }

  Widget _list(
    SiteScope scope,
    ({Color back, Color full, Color line}) paper,
    TextStyle style,
  ) {
    final c = scope.controller;
    final dark = paper.back.computeLuminance() < .5;
    Widget row(String icon, String text, VoidCallback onTap) => Tap(
      button: true,
      radius: 16,
      onTap: () {
        setState(() => _menu = false);
        onTap();
      },
      builder: (context, s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: s.hovered ? paper.full.withValues(alpha: .07) : null,
        ),
        child: Row(
          children: [
            SiteIcon(icon, size: style.fontSize! * 1.2, shadow: false),
            SizedBox(width: style.fontSize! * .7),
            Flexible(child: Text(text)),
          ],
        ),
      ),
    );
    return Container(
      width: 220,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: paper.back,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: paper.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            offset: Offset(0, 18),
            blurRadius: 50,
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: style.copyWith(shadows: const []),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in SiteScene.sections)
              row(
                s.name,
                scope.content.menu[s.name] ?? s.name,
                () => c.setSimplePart(s.name),
              ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 3),
              color: paper.line,
            ),
            row(
              dark ? 'sun' : 'moon',
              dark ? 'Light page' : 'Dark page',
              () => widget.onPaper?.call(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The switch of the simple mode: a drop that fills it when it is on. The
/// front of the knob runs ahead and its back follows, so it stretches.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.on,
    required this.pressed,
    required this.font,
    required this.ink,
    required this.flip,
    required this.angle,
  });
  final bool on, pressed;
  final double font, angle;
  final Color ink, flip;

  static const _out = Cubic(0.3, 0.7, 0.2, 1);

  @override
  Widget build(BuildContext context) {
    final w = font * 3, h = font * 1.62, gap = font * .14;
    final knob = font * 1.75, press = pressed ? font * .32 : 0.0;
    final rest = w - gap - knob;
    final calm = calmOf(context);
    Widget edge(double to, bool fast, Widget Function(double value) build) =>
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: to),
          duration: Duration(milliseconds: calm ? 0 : (fast ? 240 : 460)),
          curve: fast ? _out : kSlide,
          builder: (context, v, _) => build(v),
        );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(h / 2),
        child: Container(
          width: w,
          height: h,
          color: ink.withValues(alpha: .24),
          child: Stack(
            children: [
              // Blurred rows show in it, as behind the glass.
              Positioned.fill(
                child: CustomPaint(painter: _Rows(ink, angle, font)),
              ),
              // The drop next to it fills the switch when it is on.
              Positioned.fill(
                child: TweenAnimationBuilder<RelativeRect>(
                  tween: RelativeRectTween(
                    end: on
                        ? RelativeRect.fill
                        : RelativeRect.fromLTRB(gap, gap, rest - press, gap),
                  ),
                  duration: Duration(milliseconds: calm ? 0 : (on ? 280 : 380)),
                  curve: _out,
                  builder: (context, at, _) => Padding(
                    padding: EdgeInsets.fromLTRB(
                      at.left,
                      at.top,
                      at.right,
                      at.bottom,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(h / 2),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: edge(
                  on ? rest - press : gap,
                  !on,
                  (left) => edge(
                    on ? gap : rest - press,
                    on,
                    (right) => Padding(
                      padding: EdgeInsets.fromLTRB(
                        math.max(0, left),
                        gap,
                        math.max(0, right),
                        gap,
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on ? flip : null,
                          borderRadius: BorderRadius.circular(h / 2),
                        ),
                        child: SiteIcon(
                          'simple',
                          size: font * 1.02,
                          color: on ? ink : flip,
                          stroke: 2.4,
                          shadow: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rows extends CustomPainter {
  _Rows(this.color, this.angle, this.font);
  final Color color;
  final double angle, font;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle * 3.14159 / 180);
    final paint = Paint()
      ..color = color.withValues(alpha: .24)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, font * .08);
    for (var y = -2; y <= 2; y++) {
      canvas.drawRect(
        Rect.fromLTWH(-size.width, y * font * .72, size.width * 2, font * .18),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Rows old) => old.color != color || old.angle != angle;
}
