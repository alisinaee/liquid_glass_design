/// The month of a wide window: six weeks, bars across days, events that are dragged to
/// another day, and pages that follow the finger. And the year.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import '../model/layout.dart';
import 'common.dart';
import 'style.dart';
import 'timeline.dart' show EventChip;

const int _base = 5000;
const double _row = 20;

class MonthView extends StatefulWidget {
  const MonthView({
    super.key,
    required this.controller,
    required this.actions,
    this.topInset = 0,
  });

  final CalendarController controller;
  final CalendarActions actions;
  final double topInset;

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late final int _anchor = monthIndex(widget.controller.focus);
  late final PageController _pages = PageController(initialPage: _base);
  int _page = _base;
  bool _flying = false;

  CalendarController get _c => widget.controller;

  int _pageOf(int day) => _base + monthIndex(day) - _anchor;

  int _monthOf(int page) {
    final int index = _anchor + page - _base;
    return dayOf(index ~/ 12, index % 12 + 1);
  }

  @override
  void initState() {
    super.initState();
    _c.addListener(_follow);
  }

  @override
  void dispose() {
    _c.removeListener(_follow);
    _pages.dispose();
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
            duration: const Duration(milliseconds: 420),
            curve: settle,
          )
          .whenComplete(() => _flying = false);
    }
  }

  void _turned(int page) {
    if (_flying || page == _page) return;
    final int by = page - _page;
    _page = page;
    HapticFeedback.selectionClick();
    _c.goTo(addMonths(_c.focus, by));
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return Padding(
      padding: EdgeInsets.only(top: widget.topInset),
      child: Column(
        children: <Widget>[
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        weekdayNames[(_c.firstWeekday - 1 + i) % 7]
                            .substring(0, 3)
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: style.text(
                          10.5,
                          weight: FontWeight.w600,
                          spacing: 0.8,
                          color: (_c.firstWeekday - 1 + i) % 7 >= 5
                              ? style.faint
                              : style.dim,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              onPageChanged: _turned,
              itemBuilder: (BuildContext context, int page) =>
                  _month(context, _monthOf(page)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _month(BuildContext context, int month) {
    final int start = gridStart(month, _c.firstWeekday);
    final List<Occurrence> all = _c.shown(start, start + 42);
    return Column(
      children: <Widget>[
        for (int w = 0; w < 6; w++)
          Expanded(child: _week(context, start + 7 * w, month, all)),
      ],
    );
  }

  Widget _week(
    BuildContext context,
    int first,
    int month,
    List<Occurrence> all,
  ) {
    final Style style = Style.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: style.line)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final double col = room.maxWidth / 7;
          final int rows = math.max(0, ((room.maxHeight - 30) / _row).floor());
          final List<Bar> bars = layoutWeek(all, first);
          final List<int> total = List<int>.filled(7, 0);
          for (final Bar b in bars) {
            for (int i = b.first; i <= b.last; i++) {
              total[i] = math.max(total[i], b.row + 1);
            }
          }
          // A day with more than fits gives its last row to the count of the rest.
          final List<int> limit = <int>[
            for (int i = 0; i < 7; i++)
              total[i] > rows ? math.max(0, rows - 1) : rows,
          ];
          bool fits(Bar b) {
            for (int i = b.first; i <= b.last; i++) {
              if (b.row >= limit[i]) return false;
            }
            return true;
          }

          final List<int> more = List<int>.filled(7, 0);
          for (final Bar b in bars.where((Bar b) => !fits(b))) {
            for (int i = b.first; i <= b.last; i++) {
              more[i]++;
            }
          }
          return Stack(
            children: <Widget>[
              for (int i = 0; i < 7; i++)
                Positioned(
                  left: i * col,
                  width: col,
                  top: 0,
                  bottom: 0,
                  child: _cell(context, first + i, month, i),
                ),
              for (final Bar b in bars.where(fits))
                Positioned(
                  key: ValueKey<String>('${b.occurrence.key}/$first'),
                  left: b.first * col + 3,
                  width: (b.last - b.first + 1) * col - 6,
                  top: 30 + b.row * _row,
                  height: _row - 2,
                  child: _draggable(context, b, first, col),
                ),
              for (int i = 0; i < 7; i++)
                if (more[i] > 0 && rows > 0)
                  Positioned(
                    left: i * col + 8,
                    width: col - 10,
                    top: 30 + limit[i] * _row + 2,
                    height: _row - 2,
                    child: Semantics(
                      button: true,
                      label: '${more[i]} more on ${longDate(first + i)}',
                      excludeSemantics: true,
                      onTap: () => widget.actions.zoom(first + i, CalView.day),
                      child: Builder(
                        builder: (BuildContext context) => PressArea(
                          radius: 5,
                          onTap: () => widget.actions.zoom(
                            first + i,
                            CalView.day,
                            globalRect(context),
                          ),
                          child: Text(
                            '${more[i]} more',
                            textScaler: TextScaler.noScaling,
                            maxLines: 1,
                            style: style.text(
                              11,
                              weight: FontWeight.w600,
                              color: style.dim,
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

  Widget _draggable(BuildContext context, Bar bar, int first, double col) {
    final Occurrence o = bar.occurrence;
    final Widget chip = EventChip(
      controller: _c,
      actions: widget.actions,
      occurrence: o,
      cutLeft: o.startDay < first,
      cutRight: o.lastDay > first + 6,
    );
    if (_c.draft?.event.id == o.event.id && _c.draft!.isNew) return chip;
    return Draggable<Occurrence>(
      data: o,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        type: MaterialType.transparency,
        child: Transform.translate(
          offset: const Offset(-24, -11),
          child: Container(
            width: math.max(110, col - 6),
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Style.of(
                context,
              ).fill(_c.book.calendar(o.event.calendarId).color, strong: true),
              borderRadius: BorderRadius.circular(7),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              o.event.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Style.of(context).text(12, weight: FontWeight.w600),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      onDragStarted: HapticFeedback.mediumImpact,
      child: chip,
    );
  }

  Widget _cell(BuildContext context, int day, int month, int column) {
    final Style style = Style.of(context);
    final bool outside = dateOf(day).month != dateOf(month).month;
    final bool weekend = weekdayOf(day) > 5;
    final bool chosen = day == _c.focus;
    final bool today = day == _c.today;
    final DateTime date = dateOf(day);
    return DragTarget<Occurrence>(
      onWillAcceptWithDetails: (DragTargetDetails<Occurrence> d) =>
          d.data.startDay != day,
      onAcceptWithDetails: (DragTargetDetails<Occurrence> d) {
        final int by = (day - d.data.startDay) * minutesPerDay;
        widget.actions.reschedule(d.data, d.data.start + by, d.data.end + by);
      },
      builder: (BuildContext context, List<Occurrence?> over, _) => Semantics(
        button: true,
        selected: chosen,
        label: '${longDate(day)} ${date.year}${today ? ', today' : ''}',
        excludeSemantics: true,
        onTap: () => _c.goTo(day),
        onLongPress: () =>
            widget.actions.compose(start: day * minutesPerDay, allDay: true),
        child: PressArea(
          focusable: !outside,
          radius: 0,
          hover: 0.03,
          press: 0.03,
          onTap: () {
            _c.select(null);
            _c.goTo(day);
          },
          onDoubleTap: () =>
              widget.actions.compose(start: day * minutesPerDay, allDay: true),
          onSecondaryTapUp: (TapUpDetails d) =>
              widget.actions.showMenu(<GlassMenuItem>[
                GlassMenuItem(
                  label: 'New event',
                  icon: const Icon(Icons.add_rounded),
                  onSelected: () => widget.actions.compose(
                    start: day * minutesPerDay + 9 * 60,
                  ),
                ),
                GlassMenuItem(
                  label: 'Open day',
                  icon: const Icon(Icons.view_day_outlined),
                  onSelected: () => widget.actions.zoom(day, CalView.day),
                ),
              ], d.globalPosition),
          child: AnimatedContainer(
            duration: motion(context, 120),
            color: over.isNotEmpty
                ? style.accent.withValues(alpha: 0.13)
                : weekend
                ? style.ink.withValues(alpha: 0.018)
                : style.ink.withValues(alpha: 0),
            alignment: Alignment.topRight,
            padding: const EdgeInsets.fromLTRB(4, 3, 4, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                if (date.day == 1)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      shortMonth(day),
                      textScaler: TextScaler.noScaling,
                      style: style.text(
                        12,
                        weight: FontWeight.w700,
                        color: outside ? style.faint : style.ink,
                      ),
                    ),
                  ),
                Builder(
                  builder: (BuildContext context) => PressArea(
                    focusable: false,
                    radius: 16,
                    onTap: () => widget.actions.zoom(
                      day,
                      CalView.day,
                      globalRect(context),
                    ),
                    child: DayNumber(
                      day: day,
                      today: today,
                      chosen: chosen,
                      dimmed: outside,
                      size: 24,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class YearView extends StatefulWidget {
  const YearView({
    super.key,
    required this.controller,
    required this.actions,
    this.topInset = 0,
    this.bottomInset = 0,
  });

  final CalendarController controller;
  final CalendarActions actions;
  final double topInset;
  final double bottomInset;

  @override
  State<YearView> createState() => _YearViewState();
}

class _YearViewState extends State<YearView> {
  final ScrollController _scroll = ScrollController();

  CalendarController get controller => widget.controller;
  CalendarActions get actions => widget.actions;
  double get topInset => widget.topInset;
  double get bottomInset => widget.bottomInset;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final int year = dateOf(controller.focus).year;
    final Set<int> busy = <int>{
      for (final Occurrence o in controller.shown(dayOf(year), dayOf(year + 1)))
        if (o.event.repeat == null)
          for (int d = o.startDay; d <= o.lastDay; d++) d,
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final int columns = room.maxWidth >= 640
            ? 4
            : room.maxWidth >= 480
            ? 3
            : 2;
        final double width = (room.maxWidth - 24) / columns;
        final double across = math.min(30, (width - 20) / 7);
        // The cell that lets all twelve months stand in the window, if it is not too small
        // to read; else the months scroll.
        final int rows = 12 ~/ columns;
        final double title =
            MediaQuery.textScalerOf(context).scale(17) * 1.25 + 14;
        final double high =
            room.maxHeight - topInset - bottomInset - 16 - (rows - 1) * 8;
        final double down = (high / rows - title) / 6.5;
        final bool fits = rows <= 3 && down >= 19;
        final double cell = fits ? math.min(across, down) : across;
        return GestureDetector(
          onHorizontalDragEnd: (DragEndDetails d) {
            final double v = d.primaryVelocity ?? 0;
            if (v.abs() > 300) controller.step(v < 0 ? 1 : -1);
          },
          child: MediaQuery(
            // The bar of the scroll starts below the toolbar.
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
            ),
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: !fits,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  12,
                  topInset + 8,
                  12,
                  fits ? bottomInset + 8 : bottomInset + 16,
                ),
                child: Wrap(
                  runSpacing: fits ? 8 : 18,
                  children: <Widget>[
                    for (int m = 1; m <= 12; m++)
                      SizedBox(
                        width: width,
                        child: Center(
                          child: SizedBox(
                            width: cell * 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Semantics(
                                  button: true,
                                  label: '${monthNames[m - 1]} $year',
                                  excludeSemantics: true,
                                  onTap: () => actions.zoom(
                                    dayOf(year, m),
                                    CalView.month,
                                  ),
                                  child: Builder(
                                    builder: (BuildContext context) =>
                                        PressArea(
                                          onTap: () => actions.zoom(
                                            dayOf(year, m),
                                            CalView.month,
                                            globalRect(context),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4,
                                            ),
                                            child: Text(
                                              monthNames[m - 1],
                                              style: style.text(
                                                17,
                                                weight: FontWeight.w700,
                                                color:
                                                    monthIndex(
                                                          controller.today,
                                                        ) ==
                                                        year * 12 + m - 1
                                                    ? style.accentInk
                                                    : style.ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                MiniMonth(
                                  month: dayOf(year, m),
                                  today: controller.today,
                                  firstWeekday: controller.firstWeekday,
                                  cell: cell,
                                  busy: busy,
                                  onDay: (int d) =>
                                      actions.zoom(d, CalView.day),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
