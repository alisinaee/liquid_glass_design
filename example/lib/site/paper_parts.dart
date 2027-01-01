// What the simple page has besides text: links that show under the pointer,
// parts that open, headings that stay and texts that rise.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'widgets.dart';

/// A link of the simple page. [plain] has no line until the pointer is on it,
/// the others have a faint one that gets full.
/// The underline of the plain page is a thin line: this font's own is heavy.
const double kPaperLine = .3;

class PaperLink extends StatelessWidget {
  const PaperLink(
    this.url, {
    super.key,
    required this.ink,
    required this.child,
    this.faint = false,
  });
  final String url;
  final Color ink;
  final bool faint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tap(
    url: url,
    radius: 6,
    builder: (context, s) => DefaultTextStyle.merge(
      style: TextStyle(
        decoration: s.hovered || faint
            ? TextDecoration.underline
            : TextDecoration.none,
        decorationThickness: kPaperLine,
        decorationColor: s.hovered ? ink : ink.withValues(alpha: .35),
      ),
      child: child,
    ),
  );
}

/// `<details class="more">`.
class More extends StatefulWidget {
  const More(this.label, {super.key, required this.style, required this.child});
  final String label;
  final TextStyle style;
  final Widget child;

  @override
  State<More> createState() => _MoreState();
}

class _MoreState extends State<More> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.style.fontSize ?? 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          expanded: _open,
          child: Tap(
            radius: 6,
            onTap: () => setState(() => _open = !_open),
            builder: (context, _) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(widget.label, style: widget.style)),
                  SizedBox(width: f * .45),
                  CustomPaint(
                    size: Size.square(f * .6),
                    painter: _Chevron(widget.style.color!, _open),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          Padding(padding: const EdgeInsets.only(top: 6), child: widget.child),
      ],
    );
  }
}

class _Chevron extends CustomPainter {
  _Chevron(this.color, this.up);
  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final (from, to) = up ? (h * .65, h * .3) : (h * .3, h * .65);
    canvas.drawPath(
      Path()
        ..moveTo(w * .1, from)
        ..lineTo(w * .5, to)
        ..lineTo(w * .9, from),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Chevron old) => old.color != color || old.up != up;
}

/// `position: sticky; top: 104px`: the child stays [top] below the top of the
/// screen for as long as [within] has room for it.
class Sticky extends SingleChildRenderObjectWidget {
  const Sticky({
    super.key,
    required this.within,
    required this.top,
    required this.space,
    required super.child,
  });
  final GlobalKey within;
  final double top;

  /// The padding of [within] above and below the child.
  final EdgeInsets space;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSticky(within, top, space);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSticky)
      ..within = within
      ..top = top
      ..space = space
      ..markNeedsPaint();
  }
}

class _RenderSticky extends RenderProxyBox {
  _RenderSticky(this.within, this.top, this.space);
  GlobalKey within;
  double top;
  EdgeInsets space;

  @override
  void paint(PaintingContext context, Offset offset) {
    var down = 0.0;
    final box = within.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      final room = box.size.height - space.vertical - size.height;
      final past = top - box.localToGlobal(Offset.zero).dy - space.top;
      down = past.clamp(0, room > 0 ? room : 0).toDouble();
    }
    if (child != null) context.paintChild(child!, offset + Offset(0, down));
  }
}

/// `come`: what is seen when the page opens rises into place, one part after
/// another.
class Rise extends StatefulWidget {
  const Rise(this.order, {super.key, this.wait = 0, required this.child});
  final int order;

  /// Milliseconds before the first one comes: the page waits for the rows to
  /// turn to paper, and its parts rise only once it is there.
  final int wait;
  final Widget child;

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends State<Rise> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _calm = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.wait + 480 + 60 * widget.order),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = calmOf(context);
    if (calm) {
      _c.value = 1;
    } else if (!_calm && _c.value == 0) {
      _c.forward();
    }
    _calm = calm;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ms = widget.wait + 480.0 + 60 * widget.order;
    final curve = Interval(
      (widget.wait + 60 * widget.order) / ms,
      1,
      curve: const Cubic(.2, .8, .2, 1),
    );
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final v = curve.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - v)),
            child: child,
          ),
        );
      },
    );
  }
}
