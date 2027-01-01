// The boxes of a section: where they stand, how large they are, how large their
// text is, and how they come in.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'glass_box.dart';
import 'look.dart';
import 'pull.dart';
import 'widgets.dart';

/// What a part of a box has to know to lay itself out.
class BoxCtx {
  const BoxCtx(this.look, this.width, this.pad, this.fit);

  final SiteLook look;

  /// The width of the box, which the rules of the stylesheet ask for.
  final double width;
  final double pad;

  /// How much larger the text is than it is set, so it fills the box.
  final double fit;

  double get u => look.rem * fit;

  /// Headings are big enough already.
  double get grow => math.min(fit, 1.16);
  double get inner => math.max(0, width - pad * 2);

  /// `1cqi`
  double get cq => width / 100;
}

typedef BoxBuilder = Widget Function(BuildContext context, BoxCtx box);

/// `fitText` of the site: the value closest to [best] with which all fits, as
/// far as [last]. False when even that is not enough.
Future<bool> closest(
  Future<bool> Function(double) set,
  Future<bool> Function() over,
  double best,
  double last,
) async {
  if (!await set(best) || !await over()) return true;
  if (!await set(last) || await over()) return false;
  var good = last, bad = best;
  for (var i = 0; i < 6; i++) {
    final mid = (good + bad) / 2;
    if (!await set(mid)) return true;
    await over() ? bad = mid : good = mid;
  }
  await set(good);
  return true;
}

/// Seconds before the first box of a place comes: less when it was only the
/// menu that lay over it.
double waitOf(BuildContext context) =>
    SiteScope.of(context).controller.fromMenu ? .16 : .4;

/// A box comes in: it shrinks into its place, as `boxIn: zoom` does.
class BoxArrival extends StatefulWidget {
  const BoxArrival({super.key, this.order = 0, required this.builder});

  /// Which box of the place it is. They come in one after the other.
  final int order;

  /// [presence] is how far the glass has appeared.
  final Widget Function(double presence) builder;

  static double _spring(double t, double hz, double ratio) {
    if (t <= 0) return 0;
    final w = 2 * math.pi * hz;
    if (ratio >= 1) return 1 - (1 + w * t) * math.exp(-w * t);
    final wd = w * math.sqrt(1 - ratio * ratio);
    return 1 -
        math.exp(-ratio * w * t) *
            (math.cos(wd * t) + ratio * w / wd * math.sin(wd * t));
  }

  @override
  State<BoxArrival> createState() => _BoxArrivalState();
}

class _BoxArrivalState extends State<BoxArrival>
    with SingleTickerProviderStateMixin {
  late final _delay =
      waitOf(context) +
      widget.order * SiteScope.of(context).look.n('boxDelay', 140) / 1000;
  late final _seconds = _delay + 1.4;
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_seconds * 1000).round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calmOf(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final done = _c.value == 1;
      final t = _c.value * _seconds - _delay;
      final on = done ? 1.0 : BoxArrival._spring(t, 1.55, 1);
      final s = done ? 0.0 : 1 - BoxArrival._spring(t, 1.15, 0.53);
      // The glass is there a little before its text shows.
      final seen = clampD((on - .05) / .7, 0, 1);
      return Opacity(
        opacity: seen * seen * (3 - 2 * seen),
        child: Transform.scale(
          scale: 1 + 0.5 * s,
          child: widget.builder(clampD(on, 0, 1)),
        ),
      );
    },
  );
}

/// The two boxes of a section on a wide screen, or its one box on a phone.
class Section extends StatefulWidget {
  const Section({
    super.key,
    required this.main,
    required this.detail,
    this.list = false,
    this.need = 76,
    this.showDetail = false,
    this.mainKey = '',
    this.detailKey = '',
    this.back,
  });

  final BoxBuilder main, detail;

  /// A list beside its open entry.
  final bool list;

  /// `--need` in rem: how wide the two boxes want to be together.
  final double need;

  /// On a phone: the entry lies over the list.
  final bool showDetail;

  /// They change when a box shows something else.
  final String mainKey, detailKey;

  /// The button above an entry on a phone.
  final Widget? back;

  @override
  State<Section> createState() => _SectionState();
}

class _SectionState extends State<Section> {
  final _fits = [1.0, 1.0];
  double _room = 1;
  final _heights = <double?>[null, null];
  final _mainScroll = ScrollController();
  final _detailScroll = ScrollController();
  Object? _fitted;
  int _run = 0;

  @override
  void didUpdateWidget(Section old) {
    super.didUpdateWidget(old);
    if (old.detailKey != widget.detailKey && _detailScroll.hasClients) {
      // Another entry starts at its top.
      _detailScroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _run++;
    _mainScroll.dispose();
    _detailScroll.dispose();
    super.dispose();
  }

  void _measured(int i, double h) {
    if (_heights[i] == h) return;
    _heights[i] = h;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _fit(SiteLook look, double maxH) async {
    final run = ++_run;
    final most = clampD(math.min(look.vw / 1440, look.vh / 900), 1, 1.22);
    Future<bool> apply(VoidCallback change) async {
      if (!mounted || run != _run) return false;
      setState(change);
      await WidgetsBinding.instance.endOfFrame;
      return mounted && run == _run;
    }

    bool over(int i) => (_heights[i] ?? 0) > maxH + 1;
    Future<bool> any() async => over(0) || over(1);

    if (!await apply(() {
      _room = most;
      _fits[0] = _fits[1] = most;
    })) {
      return;
    }
    if (widget.list) {
      // A text that is too long for its box is scrolled, and keeps its size.
      for (var i = 0; i < 2; i++) {
        final ok = await closest(
          (k) => apply(() => _fits[i] = k),
          () async => over(i),
          most,
          0.88,
        );
        if (!ok) await apply(() => _fits[i] = 1);
      }
      return;
    }
    // Longer lines only where the screen is too low for them.
    if (await closest((k) => apply(() => _room = k), any, most, most * 1.5)) {
      return;
    }
    final ok = await closest(
      (k) => apply(() => _fits[0] = _fits[1] = k),
      any,
      most,
      0.88,
    );
    if (!ok) await apply(() => _fits[0] = _fits[1] = 0.88);
  }

  Widget _scroller(
    int i,
    BoxBuilder build,
    BoxCtx box, {
    required ScrollController controller,
    EdgeInsets? padding,
    double top = 26,
  }) {
    // `scrollbar-width: thin` of the site, which shows as its system has it:
    // always on Windows and Linux, elsewhere only while it moves.
    final os = defaultTargetPlatform;
    final phone = os == TargetPlatform.android || os == TargetPlatform.iOS;
    return Faded(
      top: top,
      child: RawScrollbar(
        controller: controller,
        thumbVisibility:
            os == TargetPlatform.windows || os == TargetPlatform.linux,
        thickness: phone ? 3 : 6,
        radius: const Radius.circular(3),
        crossAxisMargin: 2,
        mainAxisMargin: 2,
        thumbColor: kLine,
        child: SingleChildScrollView(
          controller: controller,
          child: MeasureSize(
            onSize: (s) => _measured(i, s.height),
            child: Padding(
              padding: padding ?? EdgeInsets.all(box.pad),
              child: Builder(builder: (context) => build(context, box)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glass(
    SiteLook look,
    int order,
    Widget child, {
    double side = 1,
    Object? nudge,
  }) => BoxArrival(
    order: order,
    builder: (presence) => Builder(
      builder: (context) => Entrance(
        // The text follows its glass.
        delay: waitOf(context) + .24 + order * look.n('boxDelay', 140) / 1000,
        child: GlassBox(
          side: side,
          nudge: nudge,
          presence: presence,
          radius: look.radius,
          shift: look.n('hoverShift', 8),
          scale: look.n('hoverScale', 2) / 100,
          glow: look.n('hoverGlow', 30) / 100,
          lens: look.n('hoverLens', 30) / 100,
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final look = SiteScope.of(context).look;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: look.wide ? _wide(context, look) : _phone(context, look),
    );
  }

  Widget _wide(BuildContext context, SiteLook look) {
    final maxH = look.sectionHeight;
    final key = (
      look.window,
      textFactor(context),
      widget.mainKey,
      widget.detailKey,
    );
    if (_fitted != key) {
      _fitted = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_fit(look, maxH));
      });
    }
    final width = math.min(
      look.sectionWidth,
      widget.need * look.rem * _room + look.gap,
    );
    final both = math.max(0.0, width - look.gap);
    final left = widget.list
        ? math.max(math.min(280.0, both), both * look.n('splitList', 34) / 100)
        : both * look.n('splitText', 50) / 100;
    final widths = [left, both - left];
    Widget pane(int i) {
      final box = BoxCtx(look, widths[i], look.pad, _fits[i]);
      return Glide(
        width: widths[i],
        height: math.min(_heights[i] ?? maxH, maxH),
        soft: (widget.mainKey, widget.detailKey, look.window),
        child: _glass(
          look,
          i,
          () {
            final scroll = _scroller(
              i,
              i == 0 ? widget.main : widget.detail,
              box,
              controller: i == 0 ? _mainScroll : _detailScroll,
            );
            return i == 1 && widget.list
                ? DetailIn(of: widget.detailKey, child: scroll)
                : scroll;
          }(),
          side: i == 0 ? -1 : 1,
          nudge: i == 1 && widget.list ? widget.detailKey : null,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: look.top),
      child: Center(
        child: SizedBox(
          width: width,
          height: maxH,
          child: Row(
            children: [
              pane(0),
              SizedBox(width: look.gap),
              pane(1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _phone(BuildContext context, SiteLook look) {
    _run++;
    _fitted = null;
    final width = look.phoneSectionWidth;
    final maxH = look.phoneSectionHeight;
    final box = BoxCtx(look, width, look.sectionPad, 1);
    final pad = box.pad;
    final Widget content;
    final double height;
    if (!widget.list) {
      // About and Contact read as one page.
      height = math.min(_heights[0] ?? maxH, maxH);
      content = _scroller(
        0,
        (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, 8),
              child: widget.main(context, box),
            ),
            Padding(
              padding: EdgeInsets.all(pad),
              child: widget.detail(context, box),
            ),
          ],
        ),
        box,
        controller: _mainScroll,
        padding: EdgeInsets.zero,
      );
    } else {
      final detailH = _heights[1] == null ? null : _heights[1]! + 58;
      final current = widget.showDetail ? detailH : _heights[0];
      height = math.min(current ?? maxH, maxH);
      final calm = calmOf(context);
      Widget slide(bool on, double away, Widget child) => Positioned.fill(
        child: ExcludeFocus(
          excluding: !on,
          child: ExcludeSemantics(
            excluding: !on,
            child: IgnorePointer(
              ignoring: !on,
              child: AnimatedSlide(
                duration: Duration(milliseconds: calm ? 0 : 500),
                curve: const Cubic(0.22, 0.9, 0.24, 1),
                offset: on ? Offset.zero : Offset(away, 0),
                child: AnimatedOpacity(
                  duration: Duration(milliseconds: calm ? 0 : 320),
                  opacity: on ? 1 : 0,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
      content = ClipRect(
        child: Stack(
          children: [
            slide(
              !widget.showDetail,
              -0.22,
              _scroller(0, widget.main, box, controller: _mainScroll),
            ),
            slide(
              widget.showDetail,
              0.6,
              Stack(
                children: [
                  Positioned.fill(
                    top: 58,
                    child: _scroller(
                      1,
                      widget.detail,
                      box,
                      controller: _detailScroll,
                      top: 14,
                      padding: EdgeInsets.fromLTRB(pad, 14, pad, pad),
                    ),
                  ),
                  if (widget.back != null)
                    Positioned(
                      top: 14,
                      left: 14,
                      right: 14,
                      child: widget.back!,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(top: look.top + 12),
        child: Glide(
          width: width,
          height: height,
          soft: (widget.mainKey, widget.detailKey, widget.showDetail),
          child: _glass(look, 0, content),
        ),
      ),
    );
  }
}

/// `measure(soft)`: after another entry or part is chosen, the glass glides to
/// its new height instead of jumping there.
class Glide extends StatefulWidget {
  const Glide({
    super.key,
    required this.width,
    required this.height,
    required this.soft,
    required this.child,
  });
  final double width, height;

  /// What is shown. A new height glides only soon after this has changed.
  final Object soft;
  final Widget child;

  @override
  State<Glide> createState() => _GlideState();
}

class _GlideState extends State<Glide> with SingleTickerProviderStateMixin {
  late final Spring _height = Spring(widget.height, 2.1, .84);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _soft = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didUpdateWidget(Glide old) {
    super.didUpdateWidget(old);
    final window = MediaQuery.sizeOf(context);
    if (old.soft != widget.soft && window == _window) {
      // The new text is measured over the next frames.
      _soft = !calmOf(context);
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 400), () => _soft = false);
    }
    _window = window;
    if (old.height == widget.height) return;
    if (_soft) {
      _height.to(widget.height);
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _ticker.start();
      }
    } else {
      _height.snap(widget.height);
    }
  }

  Size? _window;

  void _tick(Duration now) {
    setState(() {
      _height.step(((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 24));
    });
    _last = now;
    if (_height.settled) _ticker.stop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: math.max(0, _height.value),
    child: widget.child,
  );
}

/// `detail-in`: another entry fades in from 14 px below, in 0.42 seconds.
class DetailIn extends StatefulWidget {
  const DetailIn({super.key, required this.of, required this.child});

  /// The entry that is shown.
  final Object of;
  final Widget child;

  @override
  State<DetailIn> createState() => _DetailInState();
}

class _DetailInState extends State<DetailIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1,
    );
  }

  @override
  void didUpdateWidget(DetailIn old) {
    super.didUpdateWidget(old);
    if (old.of != widget.of && !calmOf(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final v = const Cubic(.2, .8, .2, 1).transform(_c.value);
      return Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - v)),
          child: child,
        ),
      );
    },
  );
}
