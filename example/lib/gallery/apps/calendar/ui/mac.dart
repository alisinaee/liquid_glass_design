/// The layout of a wide window: a sidebar and a toolbar of glass over the calendar, facts
/// beside an event and an inspector to change it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../shared.dart';
import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import 'common.dart';
import 'editor.dart';
import 'host.dart';
import 'month.dart';
import 'panels.dart';
import 'style.dart';
import 'timeline.dart';

const double _sidebarWidth = 228;
const double _inspectorWidth = 304;
const double _bar = 60;

/// Who draws the window.
enum WindowChrome {
  /// We do: a window on a picture of a desktop, as in the gallery.
  drawn,

  /// The system does, with its buttons over the top left of the content.
  system,

  /// The content fills what it gets.
  none,
}

class MacLayout extends StatefulWidget {
  const MacLayout({
    super.key,
    required this.host,
    required this.chrome,
    required this.searchField,
    required this.searchFocus,
  });

  final Host host;
  final WindowChrome chrome;
  final TextEditingController searchField;
  final FocusNode searchFocus;

  @override
  State<MacLayout> createState() => _MacLayoutState();
}

class _MacLayoutState extends State<MacLayout> {
  Host get _host => widget.host;
  CalendarController get _c => widget.host.controller;

  @override
  Widget build(BuildContext context) {
    if (widget.chrome != WindowChrome.drawn) return _window(context);
    // The picture of a desktop, with the window on it.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final double margin = room.maxWidth < 900 || room.maxHeight < 640
            ? 0
            : math.min(28, room.maxWidth * 0.022);
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const RepaintBoundary(
              child: CustomPaint(painter: DesktopPicture()),
            ),
            Padding(
              padding: EdgeInsets.all(margin),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(margin == 0 ? 0 : 18),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 44,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(margin == 0 ? 0 : 18),
                    border: margin == 0
                        ? null
                        : Border.all(color: const Color(0x40FFFFFF)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(margin == 0 ? 0 : 18),
                    child: _window(context),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _window(BuildContext context) {
    final Style style = Style.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final double width = room.maxWidth;
        final bool side = _host.sidebar ?? width >= 900;
        // A narrow window lays the sidebar over the calendar instead of beside it.
        final bool docked = width >= 900;
        final bool editing = _c.draft != null;
        final bool inspectorDocked = editing && width >= 1180;
        final double left = side && docked ? _sidebarWidth + 16 : 0;
        final double right = inspectorDocked ? _inspectorWidth + 16 : 0;
        return GlassScene(
          background: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Tint(on: _c.tinted),
              AnimatedPositioned(
                duration: motion(context, 320),
                curve: settle,
                left: left,
                right: right,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: <double>[
                        0,
                        (_bar * 1.6 / math.max(1, room.maxHeight)).clamp(0, 1),
                      ],
                      colors: <Color>[
                        style.page.withValues(
                          alpha: _c.tinted ? barOverTint : 1,
                        ),
                        style.page.withValues(
                          alpha: _c.tinted ? pageOverTint : 1,
                        ),
                      ],
                    ),
                    border: left > 0
                        ? Border(left: BorderSide(color: style.faintLine))
                        : null,
                  ),
                  child: _content(context, side),
                ),
              ),
            ],
          ),
          child: GlassLayerGroup(
            shareBackdrop: false,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                AnimatedPositioned(
                  duration: motion(context, 320),
                  curve: settle,
                  left: left,
                  right: right,
                  top: 0,
                  height: _bar,
                  // By its own width: it changes while the sidebar or inspector slides.
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints bar) =>
                        _toolbar(context, bar.maxWidth, side),
                  ),
                ),
                if (side && !docked)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _host.sidebar = false;
                        _host.changed();
                      },
                    ),
                  ),
                if (side)
                  Positioned(
                    left: 8,
                    top: 8,
                    bottom: 8,
                    width: _sidebarWidth,
                    child: _sidebar(context),
                  ),
                if (editing)
                  Positioned(
                    right: 8,
                    top: 8,
                    bottom: 8,
                    width: math.min(_inspectorWidth, width - 16),
                    child: Appear(
                      key: ValueKey<String>('edit ${_c.draft!.event.id}'),
                      alignment: Alignment.centerRight,
                      from: 0.94,
                      builder: (double t, Widget child) => GlassSurface(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(14),
                        presence: t,
                        child: child,
                      ),
                      child: Semantics(
                        container: true,
                        label: 'Inspector',
                        child: FocusTraversalGroup(
                          child: EventEditor(
                            initial: _c.draft!,
                            controller: _c,
                            onSave: _host.save,
                            onDelete: _host.delete,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_host.searching)
                  Positioned(
                    right: right + 12,
                    top: _bar,
                    width: math.min(360, width - 24),
                    // As tall as what was found, up to a limit.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: math.min(420, room.maxHeight - _bar - 16),
                      ),
                      child: Appear(
                        alignment: Alignment.topRight,
                        builder: (double t, Widget child) => GlassSurface(
                          borderRadius: 22,
                          padding: const EdgeInsets.all(6),
                          presence: t,
                          child: child,
                        ),
                        child: SearchResults(
                          controller: _c,
                          query: _host.query,
                          onChoose: _host.reveal,
                          onQuery: _query,
                          shrink: true,
                        ),
                      ),
                    ),
                  ),
                if (_host.quick)
                  Positioned(
                    right: 12,
                    top: _bar,
                    width: math.min(320, width - 24),
                    child: Appear(
                      alignment: Alignment.topRight,
                      builder: (double t, Widget child) => GlassSurface(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        presence: t,
                        child: child,
                      ),
                      child: QuickAdd(controller: _c, onDone: _host.closeQuick),
                    ),
                  ),
                if (_popover(context) case final Widget popover) popover,
                Layers(host: _host),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget? _popover(BuildContext context) {
    final String? key = _host.detail;
    final Occurrence? o = key == null ? null : _c.book.occurrence(key);
    if (o == null) return null;
    return Positioned.fill(
      child: Builder(
        builder: (BuildContext context) {
          final RenderObject? box = context
              .findAncestorRenderObjectOfType<RenderStack>();
          Rect at = _host.from;
          if (box is RenderBox && box.attached) {
            at = Rect.fromPoints(
              box.globalToLocal(at.topLeft),
              box.globalToLocal(at.bottomRight),
            );
          }
          final Size size = box is RenderBox && box.hasSize
              ? box.size
              : MediaQuery.sizeOf(context);
          final bool right = at.right + 318 <= size.width;
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: _host.dismiss,
                ),
              ),
              CustomSingleChildLayout(
                delegate: _Beside(at),
                child: Appear(
                  key: ValueKey<String>('facts $key'),
                  alignment: right ? Alignment.topLeft : Alignment.topRight,
                  from: 0.5,
                  builder: (double t, Widget child) => GlassSurface(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    // More body: there is much to read over a full week.
                    tint: Style.of(context).page.withValues(alpha: 0.55),
                    presence: t,
                    child: child,
                  ),
                  child: Semantics(
                    container: true,
                    label: 'Event details',
                    child: SingleChildScrollView(
                      child: EventSummary(
                        controller: _c,
                        actions: _host,
                        occurrence: o,
                        onClose: _host.dismiss,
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

  Widget _content(BuildContext context, bool side) {
    final Widget view = switch (_c.view) {
      CalView.day => Timeline(
        controller: _c,
        actions: _host,
        days: 1,
        topInset: _bar,
      ),
      CalView.week => Timeline(
        controller: _c,
        actions: _host,
        days: 7,
        topInset: _bar,
      ),
      CalView.month => MonthView(
        controller: _c,
        actions: _host,
        topInset: _bar,
      ),
      CalView.year => YearView(controller: _c, actions: _host, topInset: _bar),
    };
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Zoom(
          id: '${_c.view.name} ${_c.firstWeekday}',
          host: _host,
          child: view,
        ),
        // The title stays readable over what scrolls; the buttons have their glass.
        if (_c.view == CalView.year)
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Veil(height: _bar + 14),
          ),
        Positioned(left: 0, top: 0, right: 0, child: _title(context, side)),
      ],
    );
  }

  (String, String) get _heading => switch (_c.view) {
    CalView.day => (
      '${dateOf(_c.focus).day} ${monthName(_c.focus)}',
      '${dateOf(_c.focus).year}',
    ),
    CalView.week => (
      monthName(weekStart(_c.focus, _c.firstWeekday) + 3),
      '${dateOf(weekStart(_c.focus, _c.firstWeekday) + 3).year}',
    ),
    CalView.month => (monthName(_c.focus), '${dateOf(_c.focus).year}'),
    CalView.year => ('${dateOf(_c.focus).year}', ''),
  };

  // The name of what is shown belongs to the page, not to a pane of glass.
  Widget _title(BuildContext context, bool side) {
    final Style style = Style.of(context);
    final (String big, String small) = _heading;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final bool lights = !side && widget.chrome != WindowChrome.none;
        final double start = side ? 18 : (lights ? 128 : 64);
        // What the buttons on the right leave.
        final double free = room.maxWidth - start - _tools(room.maxWidth) - 24;
        if (free < 50) return const SizedBox(height: _bar);
        return SizedBox(
          height: _bar,
          child: Padding(
            padding: EdgeInsets.only(left: start),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: free,
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  label: '$big $small',
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: free < 170 && big.length > 4
                                ? big.substring(0, 3)
                                : big,
                            style: style.text(24, weight: FontWeight.w700),
                          ),
                          if (small.isNotEmpty && free >= 80)
                            TextSpan(
                              text: ' $small',
                              style: style.text(24, color: style.dim),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  bool _compact(double width) => width < 910;

  // The width of the buttons on the right of the toolbar.
  double _tools(double width) {
    if (width < 560) return 300;
    if (_compact(width)) return _host.searching ? 570 : 430;
    return 280 + (_host.searching ? 190 : 50) + 320;
  }

  Widget _toolbar(BuildContext context, double width, bool side) {
    final Style style = Style.of(context);
    final bool compact = _compact(width);
    final bool tiny = width < 560;
    // A word for today where there is room, else its picture.
    final bool short = width < 820;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Row(
          children: <Widget>[
            if (!side) ...<Widget>[
              if (widget.chrome == WindowChrome.drawn)
                const Padding(
                  padding: EdgeInsets.only(right: 10, left: 4),
                  child: TrafficLights(),
                ),
              if (widget.chrome == WindowChrome.system)
                const SizedBox(width: 68),
              GlassButtonGroup(
                items: <GlassToolbarItem>[
                  GlassToolbarItem(
                    icon: const Icon(Icons.view_sidebar_outlined),
                    semanticsLabel: 'Show sidebar',
                    onPressed: () {
                      _host.sidebar = true;
                      _host.changed();
                    },
                  ),
                ],
              ),
            ],
            const Spacer(),
            GlassButtonGroup(
              items: <GlassToolbarItem>[
                GlassToolbarItem(
                  icon: const Icon(Icons.chevron_left_rounded),
                  semanticsLabel: 'Previous',
                  onPressed: () => _c.step(-1),
                ),
                if (!tiny)
                  GlassToolbarItem(
                    icon: short ? const Icon(Icons.today_rounded) : null,
                    label: short ? null : 'Today',
                    semanticsLabel: 'Today',
                    onPressed: _host.goToday,
                  ),
                GlassToolbarItem(
                  icon: const Icon(Icons.chevron_right_rounded),
                  semanticsLabel: 'Next',
                  onPressed: () => _c.step(1),
                ),
              ],
            ),
            const SizedBox(width: 8),
            if (!tiny || !_host.searching) ...<Widget>[
              if (compact)
                KeyedSubtree(
                  key: _viewsAt,
                  child: GlassButtonGroup(
                    items: <GlassToolbarItem>[
                      GlassToolbarItem(
                        label: _viewName(_c.view),
                        semanticsLabel: 'View, ${_viewName(_c.view)}',
                        onPressed: _views,
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  width: 272,
                  child: GlassSegmentedControl<CalView>(
                    groupValue: _c.view,
                    onValueChanged: (CalView v) => _host.zoom(_c.focus, v),
                    children: <CalView, Widget>{
                      for (final CalView v in CalView.values)
                        v: Semantics(
                          label: _viewName(v),
                          excludeSemantics: true,
                          child: Text(
                            _viewName(v),
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                    },
                  ),
                ),
              const SizedBox(width: 8),
            ],
            if (_host.searching)
              SizedBox(
                width: tiny ? 130 : 182,
                child: GlassSearchBar(
                  controller: widget.searchField,
                  focusNode: widget.searchFocus,
                  autofocus: true,
                  placeholder: 'Search',
                  onChanged: _host.type,
                ),
              )
            else
              GlassButtonGroup(
                items: <GlassToolbarItem>[
                  GlassToolbarItem(
                    icon: const Icon(Icons.search_rounded),
                    semanticsLabel: 'Search',
                    onPressed: () => _host.search(true),
                  ),
                ],
              ),
            const SizedBox(width: 8),
            GlassButtonGroup(
              items: <GlassToolbarItem>[
                if (!compact)
                  GlassToolbarItem(
                    icon: const Icon(Icons.bolt_rounded),
                    semanticsLabel: 'Quick add',
                    onPressed: _host.quickAdd,
                  ),
                GlassToolbarItem(
                  icon: Icon(Icons.add_rounded, color: style.accentInk),
                  semanticsLabel: 'New event',
                  onPressed: () => _host.compose(),
                ),
                GlassToolbarItem(
                  icon: const Icon(Icons.more_horiz_rounded),
                  semanticsLabel: 'Settings',
                  menuItems: _host.settings(window: true),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _query(String text) {
    widget.searchField.text = text;
    _host.type(text);
  }

  final GlobalKey _viewsAt = GlobalKey();

  void _views() {
    final Rect at = globalRect(_viewsAt.currentContext!);
    _host.showMenu(<GlassMenuItem>[
      for (final CalView v in CalView.values)
        GlassMenuItem(
          label: _viewName(v),
          selected: v == _c.view,
          onSelected: () => _host.zoom(_c.focus, v),
        ),
    ], at.bottomLeft + const Offset(0, 6));
  }

  String _viewName(CalView v) => switch (v) {
    CalView.day => 'Day',
    CalView.week => 'Week',
    CalView.month => 'Month',
    CalView.year => 'Year',
  };

  Widget _sidebar(BuildContext context) {
    final Style style = Style.of(context);
    final VoidCallback? back = AppHost.backOf(context);
    return GlassSurface(
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      child: Semantics(
        container: true,
        label: 'Sidebar',
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 30,
                child: Row(
                  children: <Widget>[
                    if (widget.chrome == WindowChrome.drawn)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: TrafficLights(),
                      ),
                    const Spacer(),
                    IconTap(
                      icon: Icons.view_sidebar_outlined,
                      label: 'Hide sidebar',
                      size: 30,
                      iconSize: 17,
                      color: style.dim,
                      onPressed: () {
                        _host.sidebar = false;
                        _host.changed();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${monthName(_c.focus)} ${dateOf(_c.focus).year}',
                              style: style.text(13, weight: FontWeight.w700),
                            ),
                          ),
                          IconTap(
                            icon: Icons.chevron_left_rounded,
                            label: 'Previous month',
                            size: 26,
                            iconSize: 17,
                            onPressed: () => _c.goTo(addMonths(_c.focus, -1)),
                          ),
                          IconTap(
                            icon: Icons.chevron_right_rounded,
                            label: 'Next month',
                            size: 26,
                            iconSize: 17,
                            onPressed: () => _c.goTo(addMonths(_c.focus, 1)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    MiniMonth(
                      month: _c.focus,
                      today: _c.today,
                      firstWeekday: _c.firstWeekday,
                      chosen: _c.focus,
                      week: _c.view == CalView.week,
                      cell: 27,
                      onDay: (int d) {
                        _host.dismiss();
                        if (_c.view == CalView.year) {
                          _host.zoom(d, CalView.day);
                        } else {
                          _c.goTo(d);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Calendars',
                          style: style.text(
                            11.5,
                            weight: FontWeight.w700,
                            color: style.dim,
                          ),
                        ),
                      ),
                    ),
                    CalendarList(
                      controller: _c,
                      actions: _host,
                      onEdit: _host.editCalendar,
                    ),
                  ],
                ),
              ),
              if (back != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconTap(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back to the examples',
                    onPressed: back,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Text(
                  _c.store.where,
                  style: style.text(11, color: style.dim),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The three buttons of a window, as a picture: the gallery has no window to close.
class TrafficLights extends StatelessWidget {
  const TrafficLights({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Dot(Color(0xFFFF5F57), size: 12),
        SizedBox(width: 8),
        Dot(Color(0xFFFEBC2E), size: 12),
        SizedBox(width: 8),
        Dot(Color(0xFF28C840), size: 12),
      ],
    ),
  );
}

// Beside an event: right of it, else left, else over it.
class _Beside extends SingleChildLayoutDelegate {
  _Beside(this.anchor);

  final Rect anchor;
  static const double _width = 300;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double width = math.min(_width, constraints.maxWidth - 16);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight - 16,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    double x = anchor.right + 10;
    if (x + child.width > size.width - 8) x = anchor.left - child.width - 10;
    if (x < 8) x = anchor.center.dx - child.width / 2;
    return Offset(
      x.clamp(8.0, math.max(8.0, size.width - child.width - 8)),
      (anchor.top - 12).clamp(
        8.0,
        math.max(8.0, size.height - child.height - 8),
      ),
    );
  }

  @override
  bool shouldRelayout(_Beside old) => old.anchor != anchor;
}

/// A desktop of our own making: dusk over soft hills.
class DesktopPicture extends CustomPainter {
  const DesktopPicture();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF1D2A6B),
            Color(0xFF7B4C9E),
            Color(0xFFF08A6C),
          ],
        ).createShader(all),
    );
    void hill(double from, double lift, double bend, Color color) {
      final Path path = Path()
        ..moveTo(0, size.height * from)
        ..cubicTo(
          size.width * 0.3,
          size.height * (from - lift),
          size.width * bend,
          size.height * (from + lift),
          size.width,
          size.height * (from - lift * 0.6),
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    hill(0.74, 0.22, 0.62, const Color(0xFF4A3170));
    hill(0.86, 0.12, 0.7, const Color(0xFF2A2458));
    hill(0.94, 0.07, 0.55, const Color(0xFF151A3C));
  }

  @override
  bool shouldRepaint(DesktopPicture old) => false;
}
