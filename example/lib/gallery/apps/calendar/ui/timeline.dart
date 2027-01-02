/// A day or a week by the hour: pages that follow the finger, events side by side where they
/// overlap, a line for now, and events that are drawn, moved and resized by hand.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import '../model/layout.dart';
import 'common.dart';
import 'style.dart';

const double _gutter = 58;
const int _snap = 15;
const int _base = 5000;

/// Pointers that drag at once; a finger holds first, as it also scrolls.
const Set<PointerDeviceKind> _precise = <PointerDeviceKind>{
  PointerDeviceKind.mouse,
  PointerDeviceKind.stylus,
};
const Set<PointerDeviceKind> _touch = <PointerDeviceKind>{
  PointerDeviceKind.touch,
};

/// Whether an event goes across the top rather than into the hours.
bool _isBar(Occurrence o) => o.allDay || o.event.duration >= minutesPerDay;

enum _Mode { create, move, resize }

class _Drag {
  _Drag(this.mode, this.occurrence, this.start, this.end, this.grab);

  final _Mode mode;
  final Occurrence? occurrence;
  int start;
  int end;

  /// Minutes between the start and the pointer, or where a new event began.
  final int grab;
  bool changed = false;
}

class Timeline extends StatefulWidget {
  const Timeline({
    super.key,
    required this.controller,
    required this.actions,
    required this.days,
    this.topInset = 0,
    this.bottomInset = 0,
    this.headers = true,
    this.hourHeight = 52,
  });

  final CalendarController controller;
  final CalendarActions actions;

  /// 1 or 7.
  final int days;

  /// Room for bars that float above and below: what scrolls goes under them.
  final double topInset;
  final double bottomInset;

  /// Whether the days are named above.
  final bool headers;
  final double hourHeight;

  @override
  State<Timeline> createState() => TimelineState();
}

class TimelineState extends State<Timeline> {
  late final int _anchor = _startOf(widget.controller.focus);
  late final PageController _pages = PageController(initialPage: _base);
  ScrollController? _scroll;
  final GlobalKey _canvas = GlobalKey();
  final ValueNotifier<_Drag?> _drag = ValueNotifier<_Drag?>(null);
  Timer? _minute;
  int _page = _base;
  bool _flying = false;
  double _colWidth = 100;

  CalendarController get _c => widget.controller;
  int get _days => widget.days;
  double get _hh => widget.hourHeight;

  int _startOf(int day) =>
      widget.days == 1 ? day : weekStart(day, widget.controller.firstWeekday);

  int _pageOf(int day) => _base + ((_startOf(day) - _anchor) / _days).round();

  int _firstDay(int page) => _anchor + (page - _base) * _days;

  @override
  void initState() {
    super.initState();
    // The line of now moves on.
    _minute = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    _c.addListener(_follow);
  }

  @override
  void dispose() {
    _c.removeListener(_follow);
    _minute?.cancel();
    _pages.dispose();
    _scroll?.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _follow() {
    if (!mounted || !_pages.hasClients) return;
    final int page = _pageOf(_c.focus);
    if (page == _page) return;
    _page = page;
    if (calm(context) || (page - (_pages.page ?? page)).abs() > 3) {
      _pages.jumpToPage(page);
    } else {
      _flying = true;
      _pages
          .animateToPage(
            page,
            duration: const Duration(milliseconds: 380),
            curve: settle,
          )
          .whenComplete(() => _flying = false);
    }
  }

  void _turned(int page) {
    if (_flying || page == _page) return;
    _page = page;
    final int offset = _c.focus - _startOf(_c.focus);
    HapticFeedback.selectionClick();
    _c.goTo(_firstDay(page) + offset);
  }

  // Global position to day column and minute of the day.
  (int, int)? _at(Offset global) {
    final RenderObject? box = _canvas.currentContext?.findRenderObject();
    if (box is! RenderBox) return null;
    final Offset p = box.globalToLocal(global);
    final int column = (p.dx / _colWidth).floor().clamp(0, _days - 1);
    final int minute = (p.dy / _hh * 60).round().clamp(0, minutesPerDay);
    return (_firstDay(_page) + column, minute);
  }

  void _autoScroll(Offset global) {
    final ScrollController? scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final double y = box.globalToLocal(global).dy;
    final double by = y < widget.topInset + 90
        ? -12
        : y > box.size.height - widget.bottomInset - 40
        ? 12
        : 0;
    if (by == 0) return;
    scroll.jumpTo(
      (scroll.offset + by).clamp(0.0, scroll.position.maxScrollExtent),
    );
  }

  void _begin(_Mode mode, Offset global, [Occurrence? o]) {
    final (int, int)? at = _at(global);
    if (at == null) return;
    final (int day, int minute) = at;
    final int moment = day * minutesPerDay + minute;
    _drag.value = switch (mode) {
      _Mode.create => () {
        final int from = moment ~/ _snap * _snap;
        return _Drag(mode, null, from, from + _snap * 2, from);
      }(),
      _Mode.move => _Drag(mode, o, o!.start, o.end, moment - o.start),
      _Mode.resize => _Drag(mode, o, o!.start, o.end, 0),
    };
    HapticFeedback.mediumImpact();
  }

  void _update(Offset global) {
    final _Drag? drag = _drag.value;
    final (int, int)? at = _at(global);
    if (drag == null || at == null) return;
    _autoScroll(global);
    final (int day, int minute) = at;
    int start = drag.start;
    int end = drag.end;
    switch (drag.mode) {
      case _Mode.create:
        final int to = day * minutesPerDay + minute;
        final int anchor = drag.grab;
        // It stays on the day it began.
        final int first = dayAt(anchor) * minutesPerDay;
        final int snapped = ((to / _snap).round() * _snap).clamp(
          first,
          first + minutesPerDay,
        );
        start = math.min(anchor, snapped);
        end = math.max(anchor, snapped);
        if (end - start < _snap) end = start + _snap;
      case _Mode.move:
        final int raw = minute - drag.grab % minutesPerDay;
        final int top = (raw / _snap).round() * _snap;
        final int length = drag.end - drag.start;
        start =
            day * minutesPerDay +
            top.clamp(0, math.max(0, minutesPerDay - _snap));
        end = start + length;
      case _Mode.resize:
        final int to =
            dayAt(drag.occurrence!.end - 1) * minutesPerDay +
            (minute / _snap).round() * _snap;
        end = math.max(to, start + _snap);
    }
    if (start == drag.start && end == drag.end) return;
    HapticFeedback.selectionClick();
    _drag.value = _Drag(drag.mode, drag.occurrence, start, end, drag.grab)
      ..changed = true;
  }

  void _end() {
    final _Drag? drag = _drag.value;
    _drag.value = null;
    if (drag == null) return;
    if (drag.mode == _Mode.create) {
      widget.actions.compose(
        start: drag.start,
        // A mere press makes an hour.
        end: drag.changed ? drag.end : drag.start + 60,
      );
    } else if (drag.start != drag.occurrence!.start ||
        drag.end != drag.occurrence!.end) {
      widget.actions.reschedule(drag.occurrence!, drag.start, drag.end);
    }
  }

  ScrollController _controller(double viewport) => _scroll ??= ScrollController(
    initialScrollOffset: () {
      // Now is in the upper half, and the morning is not cut off without need.
      final int now = _c.nowMinute % minutesPerDay;
      final int hour = (now ~/ 60 - 3).clamp(0, 7);
      final double most = math.max(
        0,
        24 * _hh + widget.topInset + _headHeight(1) - viewport,
      );
      return (hour * _hh).clamp(0.0, most);
    }(),
  );

  double _headHeight(int rows) =>
      (widget.headers ? 52 : 0) + (rows == 0 ? 0 : rows * 24 + 6);

  int _barRows(int first) {
    final List<Bar> bars = layoutWeek(
      _c.shown(first, first + _days).where(_isBar).toList(),
      first,
      _days,
    );
    return bars.isEmpty
        ? 0
        : math.min(3, bars.map((Bar b) => b.row).reduce(math.max) + 1);
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final double width = room.maxWidth - _gutter;
        _colWidth = width / _days;
        final int rows = _barRows(_firstDay(_pageOf(_c.focus)));
        final double head = _headHeight(rows);
        final double top = widget.topInset + head;
        final double height = 24 * _hh;
        final ScrollController scroll = _controller(room.maxHeight);
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: Scrollbar(
                controller: scroll,
                child: SingleChildScrollView(
                  controller: scroll,
                  padding: EdgeInsets.only(
                    top: top + 10,
                    bottom: widget.bottomInset + 16,
                  ),
                  child: SizedBox(
                    height: height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(width: _gutter, child: _hours(style)),
                        Expanded(
                          child: SizedBox(
                            key: _canvas,
                            child: PageView.builder(
                              controller: _pages,
                              clipBehavior: Clip.none,
                              onPageChanged: _turned,
                              itemBuilder: (BuildContext context, int page) =>
                                  ClipRect(
                                    clipper: const _Sides(),
                                    child: _column(context, _firstDay(page)),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top,
              child: _header(style, rows, width),
            ),
          ],
        );
      },
    );
  }

  Widget _hours(Style style) => ExcludeSemantics(
    child: ValueListenableBuilder<_Drag?>(
      valueListenable: _drag,
      builder: (BuildContext context, _Drag? drag, _) {
        final int now = _c.nowMinute % minutesPerDay;
        final int first = _firstDay(_pageOf(_c.focus));
        final bool showNow = _c.today >= first && _c.today < first + _days;
        Widget label(int minute, Color color, FontWeight weight) => Positioned(
          right: 10,
          top: minute / 60 * _hh - 7,
          child: Text(
            clock(minute, use24h: _c.use24h, compact: true),
            textScaler: TextScaler.noScaling,
            style: style.text(
              11,
              color: color,
              weight: weight,
              figures: true,
              height: 1.2,
            ),
          ),
        );
        final int? held = drag == null ? null : drag.start % minutesPerDay;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            for (int h = 1; h < 24; h++)
              if ((!showNow || (h * 60 - now).abs() > 16) &&
                  (held == null || (h * 60 - held).abs() > 16))
                label(h * 60, style.faint, FontWeight.w400),
            if (showNow) label(now, style.accentInk, FontWeight.w700),
            if (held != null) label(held, style.ink, FontWeight.w700),
          ],
        );
      },
    ),
  );

  Widget _header(Style style, int rows, double width) {
    return Stack(
      children: <Widget>[
        // What scrolls under the floating bar glows through; under the days it is gone.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    style.page.withValues(alpha: 0.62),
                    style.page.withValues(alpha: 0.78),
                    style.page,
                    style.page,
                  ],
                  stops: <double>[
                    0,
                    widget.topInset /
                        math.max(1, widget.topInset + _headHeight(rows)) *
                        0.6,
                    widget.topInset /
                        math.max(1, widget.topInset + _headHeight(rows)),
                    1,
                  ],
                ),
                border: widget.headers || rows > 0
                    ? Border(bottom: BorderSide(color: style.line))
                    : null,
              ),
            ),
          ),
        ),
        // Hours do not show through under the name of the month.
        Positioned(
          left: 0,
          width: _gutter - 4,
          top: 0,
          bottom: 1,
          child: ColoredBox(color: style.page),
        ),
        if (rows > 0)
          Positioned(
            left: 0,
            width: _gutter - 8,
            bottom: 7,
            child: Text(
              'all-day',
              textAlign: TextAlign.end,
              textScaler: TextScaler.noScaling,
              style: style.text(10.5, color: style.faint),
            ),
          ),
        if (widget.headers && _days == 7)
          Positioned(
            left: 0,
            width: _gutter - 8,
            top: widget.topInset + 27,
            child: Text(
              'W${isoWeek(_firstDay(_pageOf(_c.focus)) + 3)}',
              textAlign: TextAlign.end,
              textScaler: TextScaler.noScaling,
              style: style.text(10.5, color: style.faint, figures: true),
            ),
          ),
        Positioned(
          left: _gutter,
          right: 0,
          top: widget.topInset,
          bottom: 0,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _pages,
              builder: (BuildContext context, _) {
                final double at =
                    _pages.hasClients && _pages.position.haveDimensions
                    ? _pages.page!
                    : _pageOf(_c.focus).toDouble();
                return Stack(
                  children: <Widget>[
                    for (final int page in <int>{at.floor(), at.ceil()})
                      Positioned(
                        left: (page - at) * width,
                        width: width,
                        top: 0,
                        bottom: 0,
                        child: _headPage(style, _firstDay(page), rows),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _headPage(Style style, int first, int rows) {
    final double col = _colWidth;
    final List<Bar> bars = layoutWeek(
      _c.shown(first, first + _days).where(_isBar).toList(),
      first,
      _days,
    );
    return Stack(
      children: <Widget>[
        if (widget.headers)
          for (int i = 0; i < _days; i++)
            Positioned(
              left: i * col,
              width: col,
              top: 0,
              height: 46,
              child: _dayHead(style, first + i),
            ),
        for (final Bar bar in bars.where((Bar b) => b.row < rows))
          Positioned(
            left: bar.first * col + 2,
            width: (bar.last - bar.first + 1) * col - 4,
            top: (widget.headers ? 52 : 0) + bar.row * 24.0,
            height: 22,
            child: EventChip(
              controller: _c,
              actions: widget.actions,
              occurrence: bar.occurrence,
              cutLeft: bar.occurrence.startDay < first,
              cutRight: bar.occurrence.lastDay >= first + _days,
            ),
          ),
      ],
    );
  }

  Widget _dayHead(Style style, int day) {
    final bool today = day == _c.today;
    final bool weekend = weekdayOf(day) > 5;
    final Widget name = Text(
      (_days == 7 && _colWidth < 74
              ? shortWeekday(day)
              : _days == 1
              ? weekdayName(day)
              : shortWeekday(day))
          .toUpperCase(),
      textScaler: TextScaler.noScaling,
      style: style.text(
        10.5,
        weight: FontWeight.w600,
        spacing: 0.8,
        color: today
            ? style.accentInk
            : weekend
            ? style.faint
            : style.dim,
      ),
    );
    final Widget number = DayNumber(
      day: day,
      today: today,
      size: 28,
      fontSize: 17,
    );
    return Semantics(
      button: _days == 7,
      header: _days == 1,
      label: '${longDate(day)}${today ? ', today' : ''}',
      excludeSemantics: true,
      onTap: _days == 7 ? () => widget.actions.zoom(day, CalView.day) : null,
      child: Builder(
        builder: (BuildContext context) => PressArea(
          onTap: _days == 7
              ? () => widget.actions.zoom(day, CalView.day, globalRect(context))
              : null,
          radius: 12,
          child: _days == 1
              ? Row(
                  children: <Widget>[
                    const SizedBox(width: 10),
                    number,
                    const SizedBox(width: 10),
                    name,
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[name, const SizedBox(height: 2), number],
                ),
        ),
      ),
    );
  }

  Widget _column(BuildContext context, int first) {
    final Style style = Style.of(context);
    return ValueListenableBuilder<_Drag?>(
      valueListenable: _drag,
      builder: (BuildContext context, _Drag? drag, _) {
        final List<Occurrence> shown = _c
            .shown(first, first + _days)
            .where((Occurrence o) => !_isBar(o))
            .toList();
        final double col = _colWidth;
        final List<Widget> cards = <Widget>[];
        for (int i = 0; i < _days; i++) {
          final int day = first + i;
          final int from = day * minutesPerDay;
          final List<Occurrence> here = shown
              .where((Occurrence o) => o.covers(day))
              .map(
                // One that crosses midnight shows the part of this day.
                (Occurrence o) => o.startDay == day && o.lastDay == day
                    ? o
                    : Occurrence(
                        o.event.copyWith(
                          start: math.max(o.start, from),
                          end: math.min(o.end, from + minutesPerDay),
                        ),
                        math.max(o.start, from),
                      ),
              )
              .toList();
          for (final Slot slot in layoutDay(
            here,
            minMinutes: (22 / _hh * 60).ceil(),
          )) {
            final Occurrence part = slot.occurrence;
            final Occurrence o = shown.firstWhere(
              (Occurrence s) => s.event.id == part.event.id && s.covers(day),
            );
            final double top = (part.start - from) / 60 * _hh;
            final double tall = math.max(22, part.event.duration / 60 * _hh);
            cards.add(
              Positioned(
                key: ValueKey<String>('${o.key}/$day'),
                left: i * col + 1 + slot.left * (col - 6),
                width: math.max(8, slot.width * (col - 6) - 2),
                top: top + 1,
                height: tall - 2,
                child: _EventCard(
                  timeline: this,
                  occurrence: o,
                  faded:
                      drag?.occurrence?.key == o.key &&
                      drag?.mode != _Mode.create,
                ),
              ),
            );
          }
        }
        // What is being dragged lifts off and snaps from place to place.
        if (drag != null) {
          final int i = dayAt(drag.start) - first;
          if (i >= 0 && i < _days) {
            final Occurrence? o = drag.occurrence;
            cards.add(
              AnimatedPositioned(
                key: const ValueKey<String>('drag'),
                duration: motion(context, 170),
                curve: spring,
                left: i * col + 1,
                width: col - 8,
                top: (drag.start % minutesPerDay) / 60 * _hh,
                height: math.max(22, (drag.end - drag.start) / 60 * _hh),
                child: IgnorePointer(
                  child: EventBody(
                    title: o?.event.name ?? 'New Event',
                    time:
                        '${clock(drag.start, use24h: _c.use24h)} – ${clock(drag.end, use24h: _c.use24h)}',
                    color: o == null
                        ? null
                        : _c.book.calendar(o.event.calendarId).color,
                    lifted: true,
                  ),
                ),
              ),
            );
          }
        }
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(child: _ground(style, first)),
            ...cards,
            if (_c.today >= first && _c.today < first + _days)
              _nowLine(style, _c.today - first),
          ],
        );
      },
    );
  }

  Widget _nowLine(Style style, int column) {
    final int now = _c.nowMinute % minutesPerDay;
    return Positioned(
      left: column * _colWidth - 4,
      width: _colWidth + 4,
      top: now / 60 * _hh - 4,
      height: 8,
      child: IgnorePointer(
        child: Semantics(
          label: 'Now, ${clock(now, use24h: _c.use24h)}',
          child: Row(
            children: <Widget>[
              Dot(style.accent, size: 8),
              Expanded(child: Container(height: 1.5, color: style.accent)),
            ],
          ),
        ),
      ),
    );
  }

  // The lines, and what an empty place does.
  Widget _ground(Style style, int first) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    supportedDevices: _precise,
    dragStartBehavior: DragStartBehavior.down,
    onTap: () => _c.select(null),
    onPanStart: (DragStartDetails d) => _begin(_Mode.create, d.globalPosition),
    onPanUpdate: (DragUpdateDetails d) => _update(d.globalPosition),
    onPanEnd: (_) => _end(),
    onPanCancel: () => _drag.value = null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      supportedDevices: _touch,
      onTap: () => _c.select(null),
      onLongPressStart: (LongPressStartDetails d) =>
          _begin(_Mode.create, d.globalPosition),
      onLongPressMoveUpdate: (LongPressMoveUpdateDetails d) =>
          _update(d.globalPosition),
      onLongPressEnd: (_) => _end(),
      child: GestureDetector(
        supportedDevices: _precise,
        onDoubleTapDown: (TapDownDetails d) {
          final (int, int)? at = _at(d.globalPosition);
          if (at == null) return;
          final int from = at.$1 * minutesPerDay + at.$2 ~/ 30 * 30;
          widget.actions.compose(start: from, end: from + 60);
        },
        onDoubleTap: () {},
        child: Semantics(
          label:
              'Hours of ${_days == 1 ? longDate(first) : 'the week from ${longDate(first)}'}',
          customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
            const CustomSemanticsAction(label: 'New event'): () =>
                widget.actions.compose(),
          },
          child: CustomPaint(
            painter: _Grid(
              days: _days,
              hourHeight: _hh,
              line: style.line,
              faint: style.faintLine,
              weekend: style.ink.withValues(alpha: 0.018),
              firstWeekday: weekdayOf(first),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

// Cuts at the sides only, so that shadows above and below the page stay.
class _Sides extends CustomClipper<Rect> {
  const _Sides();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -40, size.width, size.height + 40);

  @override
  bool shouldReclip(_Sides old) => false;
}

class _Grid extends CustomPainter {
  _Grid({
    required this.days,
    required this.hourHeight,
    required this.line,
    required this.faint,
    required this.weekend,
    required this.firstWeekday,
  });

  final int days;
  final double hourHeight;
  final Color line;
  final Color faint;
  final Color weekend;
  final int firstWeekday;

  @override
  void paint(Canvas canvas, Size size) {
    final double col = size.width / days;
    final Paint hour = Paint()..color = line;
    final Paint half = Paint()..color = faint;
    if (days > 1) {
      for (int i = 0; i < days; i++) {
        if ((firstWeekday - 1 + i) % 7 >= 5) {
          canvas.drawRect(
            Rect.fromLTWH(i * col, 0, col, size.height),
            Paint()..color = weekend,
          );
        }
      }
      for (int i = 0; i < days; i++) {
        canvas.drawRect(Rect.fromLTWH(i * col, 0, 1, size.height), half);
      }
    }
    for (int h = 0; h <= 24; h++) {
      final double y = h * hourHeight;
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), hour);
      if (h < 24) {
        canvas.drawRect(
          Rect.fromLTWH(0, y + hourHeight / 2, size.width, 1),
          half,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Grid old) =>
      old.days != days ||
      old.line != line ||
      old.hourHeight != hourHeight ||
      old.firstWeekday != firstWeekday;
}

/// The look of an event in the hours.
class EventBody extends StatelessWidget {
  const EventBody({
    super.key,
    required this.title,
    required this.time,
    required this.color,
    this.location = '',
    this.selected = false,
    this.lifted = false,
    this.past = false,
    this.repeats = false,
  });

  final String title;
  final String time;

  /// Of the calendar; null is a new event, in the accent.
  final int? color;
  final String location;
  final bool selected;
  final bool lifted;
  final bool past;
  final bool repeats;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Color base = color == null ? style.accent : style.base(color!);
    final Color fill = selected
        ? Color.alphaBlend(base.withValues(alpha: 0.9), style.page)
        : color == null
        ? Color.alphaBlend(base.withValues(alpha: 0.24), style.page)
        : style.fill(color!);
    final Color ink = selected
        ? (base.computeLuminance() > 0.3 ? Colors.black : Colors.white)
        : color == null
        ? style.ink
        : style.inkOn(color!);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: past && !selected ? Color.lerp(fill, style.page, 0.35) : fill,
        borderRadius: BorderRadius.circular(7),
        boxShadow: <BoxShadow>[
          if (lifted)
            BoxShadow(
              color: Colors.black.withValues(alpha: style.dark ? 0.5 : 0.22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            )
          else if (style.dark && !past)
            BoxShadow(color: base.withValues(alpha: 0.16), blurRadius: 12),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3.5,
              child: ColoredBox(color: base),
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints room) {
                  final bool low = room.maxHeight < 34;
                  // Too narrow for words to wrap well: one line, cut at the end.
                  final bool narrow = room.maxWidth < 100;
                  final int lines = math.max(
                    1,
                    ((room.maxHeight - 8) / 15).floor(),
                  );
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      8,
                      low ? 2 : 4,
                      room.maxWidth < 60 ? 1 : 5,
                      low ? 1 : 3,
                    ),
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      maxHeight: double.infinity,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              low
                                  ? '$title  ${time.split(' – ').first}'
                                  : title,
                              maxLines: low || narrow
                                  ? 1
                                  : math.max(1, math.min(3, lines - 1)),
                              overflow: TextOverflow.ellipsis,
                              softWrap: !low && !narrow,
                              style: style.text(
                                12,
                                weight: FontWeight.w600,
                                color: ink,
                                height: 1.22,
                              ),
                            ),
                            if (!low && lines > 1)
                              Text(
                                narrow ? time.split(' – ').first : time,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                softWrap: false,
                                style: style.text(
                                  11,
                                  color: ink.withValues(alpha: 0.88),
                                  figures: true,
                                  height: 1.3,
                                ),
                              ),
                            if (lines > 3 && location.isNotEmpty)
                              Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style.text(
                                  11,
                                  color: ink.withValues(alpha: 0.88),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// An event in the hours, with all that can be done with it.
class _EventCard extends StatefulWidget {
  const _EventCard({
    required this.timeline,
    required this.occurrence,
    required this.faded,
  });

  final TimelineState timeline;
  final Occurrence occurrence;
  final bool faded;

  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  bool _hover = false;
  bool _ring = false;

  @override
  Widget build(BuildContext context) {
    final TimelineState t = widget.timeline;
    final CalendarController c = t._c;
    final CalendarActions actions = t.widget.actions;
    final Occurrence o = widget.occurrence;
    final CalendarInfo calendar = c.book.calendar(o.event.calendarId);
    final bool isNew =
        c.draft?.isNew == true && c.draft!.event.id == o.event.id;
    final bool selected = c.selected == o.key;
    void open() {
      c.select(o.key);
      actions.open(o, globalRect(context));
    }

    void shift(int start, int end) {
      if (end - start < _snap) return;
      actions.reschedule(o, start, end);
    }

    return Semantics(
      button: true,
      selected: selected,
      label: spoken(o, calendar, use24h: c.use24h),
      excludeSemantics: true,
      onTap: open,
      onLongPress: () => actions.menu(o, globalRect(context).center),
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        const CustomSemanticsAction(label: 'Earlier by 15 minutes'): () =>
            shift(o.start - _snap, o.end - _snap),
        const CustomSemanticsAction(label: 'Later by 15 minutes'): () =>
            shift(o.start + _snap, o.end + _snap),
        const CustomSemanticsAction(label: 'Shorter'): () =>
            shift(o.start, o.end - _snap),
        const CustomSemanticsAction(label: 'Longer'): () =>
            shift(o.start, o.end + _snap),
        const CustomSemanticsAction(label: 'Delete'): () => actions.delete(o),
      },
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool v) => setState(() => _hover = v),
        onShowFocusHighlight: (bool v) => setState(() => _ring = v),
        onFocusChange: (bool v) {
          if (v) c.select(o.key);
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              open();
              return null;
            },
          ),
        },
        child: Opacity(
          opacity: widget.faded ? 0.3 : 1,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: GestureDetector(
                  supportedDevices: _precise,
                  dragStartBehavior: DragStartBehavior.down,
                  onPanStart: isNew
                      ? null
                      : (DragStartDetails d) =>
                            t._begin(_Mode.move, d.globalPosition, o),
                  onPanUpdate: (DragUpdateDetails d) =>
                      t._update(d.globalPosition),
                  onPanEnd: (_) => t._end(),
                  onPanCancel: () => t._drag.value = null,
                  child: GestureDetector(
                    supportedDevices: _touch,
                    onLongPressStart: isNew
                        ? null
                        : (LongPressStartDetails d) =>
                              t._begin(_Mode.move, d.globalPosition, o),
                    onLongPressMoveUpdate: (LongPressMoveUpdateDetails d) =>
                        t._update(d.globalPosition),
                    onLongPressEnd: (_) => t._end(),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: open,
                      onSecondaryTapUp: (TapUpDetails d) {
                        c.select(o.key);
                        actions.menu(o, d.globalPosition);
                      },
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          border: _ring
                              ? Border.all(
                                  color: Style.of(context).ink,
                                  width: 2,
                                )
                              : null,
                          color: _hover && !selected
                              ? Style.of(context).ink.withValues(alpha: 0.06)
                              : null,
                        ),
                        child: EventBody(
                          title: o.event.name,
                          time:
                              '${clock(o.start, use24h: c.use24h)} – ${clock(o.end, use24h: c.use24h)}',
                          color: calendar.color,
                          location: o.event.location,
                          selected: selected || isNew,
                          past: o.end <= c.nowMinute,
                          repeats: o.event.repeat != null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // The lower edge is pulled to change how long it takes.
              if (!isNew)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 8,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeUpDown,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      supportedDevices: _precise,
                      dragStartBehavior: DragStartBehavior.down,
                      onPanStart: (DragStartDetails d) =>
                          t._begin(_Mode.resize, d.globalPosition, o),
                      onPanUpdate: (DragUpdateDetails d) =>
                          t._update(d.globalPosition),
                      onPanEnd: (_) => t._end(),
                      onPanCancel: () => t._drag.value = null,
                    ),
                  ),
                ),
              // A finger gets a knob on the chosen event.
              if (selected &&
                  !isNew &&
                  (Theme.of(context).platform == TargetPlatform.iOS ||
                      Theme.of(context).platform == TargetPlatform.android))
                Positioned(
                  right: 4,
                  bottom: 0,
                  width: 32,
                  height: 20,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    supportedDevices: _touch,
                    onVerticalDragStart: (DragStartDetails d) =>
                        t._begin(_Mode.resize, d.globalPosition, o),
                    onVerticalDragUpdate: (DragUpdateDetails d) =>
                        t._update(d.globalPosition),
                    onVerticalDragEnd: (_) => t._end(),
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(bottom: 2, right: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: Style.of(context).base(calendar.color),
                            width: 2,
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

/// An event on one line: across the top of the hours, and in the month.
class EventChip extends StatelessWidget {
  const EventChip({
    super.key,
    required this.controller,
    required this.actions,
    required this.occurrence,
    this.cutLeft = false,
    this.cutRight = false,
  });

  final CalendarController controller;
  final CalendarActions actions;
  final Occurrence occurrence;

  /// It goes on before or after what is shown.
  final bool cutLeft;
  final bool cutRight;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Occurrence o = occurrence;
    final CalendarInfo c = controller.book.calendar(o.event.calendarId);
    final bool selected = controller.selected == o.key;
    final bool bar = o.spansDays;
    final Color base = style.base(c.color);
    final Color ink = selected
        ? (base.computeLuminance() > 0.3 ? Colors.black : Colors.white)
        : bar
        ? style.inkOn(c.color)
        : style.ink;
    void open() {
      controller.select(o.key);
      actions.open(o, globalRect(context));
    }

    return Semantics(
      button: true,
      selected: selected,
      label: spoken(o, c, use24h: controller.use24h),
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        onSecondaryTapUp: (TapUpDetails d) {
          controller.select(o.key);
          actions.menu(o, d.globalPosition);
        },
        child: Material(
          color: selected
              ? base
              : bar
              ? style.fill(c.color)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(cutLeft ? 0 : 6),
              right: Radius.circular(cutRight ? 0 : 6),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: PressArea(
            radius: 6,
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.15,
                child: Row(
                  children: <Widget>[
                    if (!bar) ...<Widget>[
                      Container(
                        width: 3,
                        height: 11,
                        decoration: BoxDecoration(
                          color: selected ? ink : base,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        o.event.name,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: style.text(
                          11.5,
                          weight: bar ? FontWeight.w600 : FontWeight.w500,
                          color: ink,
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
  }
}
