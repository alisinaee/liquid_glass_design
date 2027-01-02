/// The layout of a phone: a month that folds into a week as the day's list scrolls, a day by
/// the hour, an agenda, a tab bar of glass with its search, and sheets of two heights.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../shared.dart';
import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import 'common.dart';
import 'editor.dart';
import 'host.dart';
import 'panels.dart';
import 'style.dart';
import 'timeline.dart';

const double _bar = 56;
const double _weekdays = 22;
const double _strip = 62;
const int _base = 5000;

class PhoneLayout extends StatefulWidget {
  const PhoneLayout({
    super.key,
    required this.host,
    required this.searchField,
    required this.searchFocus,
  });

  final Host host;
  final TextEditingController searchField;
  final FocusNode searchFocus;

  @override
  State<PhoneLayout> createState() => _PhoneLayoutState();
}

class _PhoneLayoutState extends State<PhoneLayout> {
  bool _small = false;
  bool _adding = false;
  PhoneTab? _last;

  Host get _host => widget.host;
  CalendarController get _c => widget.host.controller;

  bool _scrolled(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final bool? small = switch (n.direction) {
      ScrollDirection.reverse => true,
      ScrollDirection.forward => false,
      ScrollDirection.idle => null,
    };
    if (small != null && small != _small) setState(() => _small = small);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final EdgeInsets pad = media.padding;
    final double keyboard = media.viewInsets.bottom;
    final double tabBottom = math.max(pad.bottom, keyboard) + 8;
    final bool sheet = _sheet != null;
    // Another tab starts with its bar whole.
    if (_last != _host.tab) {
      _last = _host.tab;
      _small = false;
    }
    return GlassScene(
      background: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Tint(on: _c.tinted),
          NotificationListener<UserScrollNotification>(
            onNotification: _scrolled,
            child: Zoom(
              id: _host.searching ? 'search' : _host.tab,
              host: _host,
              child: _content(context),
            ),
          ),
        ],
      ),
      child: GlassLayerGroup(
        shareBackdrop: false,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (_adding)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _adding = false),
              ),
            Positioned(
              left: 12,
              right: 12,
              top: pad.top + 6,
              child: _topButtons(context, style),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: tabBottom,
              child: ExcludeSemantics(
                excluding: sheet,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Center(child: _tabs()),
                ),
              ),
            ),
            PhoneSheet(
              label: 'Event sheet',
              fit: _c.draft == null && (_host.quick || _host.detail != null),
              onClose: () {
                _c.cancel();
                _host.dismiss();
              },
              large: _c.draft != null,
              child: _sheet,
            ),
            Layers(host: _host, toastBottom: tabBottom + 70),
          ],
        ),
      ),
    );
  }

  Widget? get _sheet {
    if (_c.draft case final Draft draft) {
      return EventEditor(
        key: ValueKey<String>('edit ${draft.event.id}'),
        initial: draft,
        controller: _c,
        onSave: _host.save,
        onDelete: _host.delete,
      );
    }
    if (_host.quick) {
      return QuickAdd(
        key: const ValueKey<String>('quick'),
        controller: _c,
        onDone: _host.closeQuick,
      );
    }
    final Occurrence? o = _host.detail == null
        ? null
        : _c.book.occurrence(_host.detail!);
    if (o != null) {
      return EventSummary(
        key: ValueKey<String>('facts ${o.key}'),
        controller: _c,
        actions: _host,
        occurrence: o,
        onClose: _host.dismiss,
      );
    }
    if (_host.calendars) {
      return Builder(
        key: const ValueKey<String>('calendars'),
        builder: (BuildContext context) => ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                'Calendars',
                style: Style.of(context).text(19, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            CalendarList(
              controller: _c,
              actions: _host,
              onEdit: _host.editCalendar,
              row: 46,
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (BuildContext context) => GlassButton(
                onPressed: () => _host.showMenu(
                  _host.settings(window: false),
                  globalRect(context).topLeft - const Offset(0, 300),
                ),
                child: const Text('Settings'),
              ),
            ),
          ],
        ),
      );
    }
    return null;
  }

  Widget _topButtons(BuildContext context, Style style) {
    final VoidCallback? back = AppHost.backOf(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GlassButtonGroup(
            items: <GlassToolbarItem>[
              if (back != null)
                GlassToolbarItem(
                  icon: const Icon(Icons.arrow_back_rounded),
                  semanticsLabel: 'Back to the examples',
                  onPressed: back,
                ),
              GlassToolbarItem(
                icon: const Icon(Icons.calendar_month_outlined),
                semanticsLabel: 'Calendars',
                onPressed: () {
                  _c.cancel();
                  _host.dismiss();
                  _host.calendars = true;
                  _host.changed();
                },
              ),
            ],
          ),
          const Spacer(),
          GlassButtonGroup(
            items: <GlassToolbarItem>[
              GlassToolbarItem(label: 'Today', onPressed: _host.goToday),
            ],
          ),
          const SizedBox(width: 8),
          _addButton(style),
        ],
      ),
    );
  }

  // One drop of glass that parts into the two ways to add something.
  Widget _addButton(Style style) {
    Widget drop(
      String id,
      IconData icon,
      String label,
      VoidCallback onPressed, [
      Color? color,
    ]) => GlassSurface(
      key: ValueKey<String>(id),
      glassId: id,
      borderRadius: 25,
      child: IconTap(
        icon: icon,
        label: label,
        size: 50,
        iconSize: 24,
        color: color,
        onPressed: onPressed,
      ),
    );
    return SizedBox(
      width: 50,
      height: _adding ? 170 : 50,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: 190,
        child: GlassMerge(
          spacing: 18,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              drop(
                'add',
                _adding ? Icons.close_rounded : Icons.add_rounded,
                _adding ? 'Close' : 'Add',
                () {
                  HapticFeedback.lightImpact();
                  setState(() => _adding = !_adding);
                },
                _adding ? null : style.accentInk,
              ),
              if (_adding) ...<Widget>[
                const SizedBox(height: 10),
                drop('new', Icons.edit_calendar_outlined, 'New event', () {
                  setState(() => _adding = false);
                  _host.compose();
                }),
                const SizedBox(height: 10),
                drop('quick', Icons.bolt_rounded, 'Quick add', () {
                  setState(() => _adding = false);
                  _host.quickAdd();
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabs() => GlassTabBar(
    items: const <GlassTabItem>[
      GlassTabItem(label: 'Month', icon: Icon(Icons.calendar_view_month)),
      GlassTabItem(label: 'Day', icon: Icon(Icons.view_day_outlined)),
      GlassTabItem(label: 'Agenda', icon: Icon(Icons.view_agenda_outlined)),
    ],
    currentIndex: _host.tab.index,
    minimized: _small && !_host.searching,
    maxWidth: 320,
    onTap: (int i) {
      if (_small) setState(() => _small = false);
      _host.setTab(PhoneTab.values[i]);
    },
    search: GlassTabSearch(
      active: _host.searching,
      onActiveChanged: (bool on) {
        if (!on) widget.searchField.clear();
        _host.search(on);
      },
      controller: widget.searchField,
      focusNode: widget.searchFocus,
      placeholder: 'Search',
      onChanged: _host.type,
    ),
  );

  Widget _content(BuildContext context) {
    final Style style = Style.of(context);
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final Widget content;
    if (_host.searching) {
      content = Stack(
        children: <Widget>[
          Positioned.fill(
            child: SearchResults(
              controller: _c,
              query: _host.query,
              onQuery: (String text) {
                widget.searchField.text = text;
                _host.type(text);
              },
              onChoose: (Occurrence o, Rect from) {
                widget.searchField.clear();
                widget.searchFocus.unfocus();
                _host.reveal(o, from);
              },
              padding: EdgeInsets.fromLTRB(
                8,
                pad.top + _bar + 8,
                8,
                pad.bottom + 90,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Veil(height: pad.top + _bar + 16),
          ),
        ],
      );
    } else {
      content = switch (_host.tab) {
        PhoneTab.month => _MonthTab(host: _host),
        PhoneTab.day => _dayTab(context),
        PhoneTab.agenda => _AgendaTab(host: _host),
      };
    }
    // Opaque enough to hide what leaves while views cross.
    final Color body = style.page.withValues(
      alpha: _c.tinted ? pageOverTint : 1,
    );
    final Color bar = style.page.withValues(alpha: _c.tinted ? barOverTint : 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0, 0.14, 0.86, 1],
          colors: <Color>[bar, body, body, bar],
        ),
      ),
      child: content,
    );
  }

  Widget _dayTab(BuildContext context) {
    final Style style = Style.of(context);
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final double top = pad.top + _bar + 36 + _strip;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Timeline(
          controller: _c,
          actions: _host,
          days: 1,
          headers: false,
          hourHeight: 56,
          topInset: top,
          bottomInset: pad.bottom + 80,
        ),
        // Only the row of the buttons lets the hours glow through.
        Positioned(
          left: 0,
          right: 0,
          top: pad.top + _bar,
          height: 36 + _strip,
          child: ColoredBox(color: style.page),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: pad.top + _bar,
          height: 36,
          child: Semantics(
            header: true,
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                longDate(_c.focus, dateOf(_c.today).year),
                style: style.text(22, weight: FontWeight.w700),
              ),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: pad.top + _bar + 36,
          height: _strip,
          child: _WeekStrip(controller: _c),
        ),
      ],
    );
  }
}

// The week above the day, which swipes to other weeks.
class _WeekStrip extends StatefulWidget {
  const _WeekStrip({required this.controller});

  final CalendarController controller;

  @override
  State<_WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<_WeekStrip> {
  late final int _anchor = weekStart(
    widget.controller.focus,
    widget.controller.firstWeekday,
  );
  late final PageController _pages = PageController(initialPage: _base);
  int _page = _base;

  CalendarController get _c => widget.controller;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_WeekStrip old) {
    super.didUpdateWidget(old);
    final int page =
        _base + ((weekStart(_c.focus, _c.firstWeekday) - _anchor) / 7).round();
    if (page != _page && _pages.hasClients) {
      _page = page;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pages.hasClients) return;
        if (calm(context)) {
          _pages.jumpToPage(page);
        } else {
          _pages.animateToPage(page, duration: motion(context), curve: settle);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return PageView.builder(
      controller: _pages,
      onPageChanged: (int page) {
        if (page == _page) return;
        final int by = page - _page;
        _page = page;
        HapticFeedback.selectionClick();
        _c.goTo(_c.focus + 7 * by);
      },
      itemBuilder: (BuildContext context, int page) {
        final int first = _anchor + (page - _base) * 7;
        return Row(
          children: <Widget>[
            for (int day = first; day < first + 7; day++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: day == _c.focus,
                  label: longDate(day),
                  excludeSemantics: true,
                  onTap: () => _c.goTo(day),
                  child: PressArea(
                    radius: 14,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _c.goTo(day);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          weekdayName(day)[0],
                          textScaler: TextScaler.noScaling,
                          style: style.text(
                            11,
                            weight: FontWeight.w600,
                            color: style.dim,
                          ),
                        ),
                        const SizedBox(height: 4),
                        DayNumber(
                          day: day,
                          today: day == _c.today,
                          chosen: day == _c.focus,
                          size: 34,
                          fontSize: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MonthTab extends StatefulWidget {
  const _MonthTab({required this.host});

  final Host host;

  @override
  State<_MonthTab> createState() => _MonthTabState();
}

class _MonthTabState extends State<_MonthTab> {
  final ScrollController _scroll = ScrollController();
  late final int _anchor = monthIndex(widget.host.controller.focus);
  late final PageController _pages = PageController(initialPage: _base);
  int _page = _base;
  bool _snapping = false;

  Host get _host => widget.host;
  CalendarController get _c => widget.host.controller;

  @override
  void dispose() {
    _scroll.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_MonthTab old) {
    super.didUpdateWidget(old);
    final int page = _base + monthIndex(_c.focus) - _anchor;
    if (page != _page && _pages.hasClients) {
      _page = page;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pages.hasClients) return;
        if (calm(context) || (page - _pages.page!).abs() > 2) {
          _pages.jumpToPage(page);
        } else {
          _pages.animateToPage(
            page,
            duration: motion(context, 380),
            curve: settle,
          );
        }
      });
    }
  }

  // Half folded is no place to rest.
  bool _snap(ScrollEndNotification n, double range) {
    if (_snapping || n.metrics.axis != Axis.vertical) return false;
    final double at = _scroll.offset;
    if (at <= 0 || at >= range - 0.5) return false;
    final double to = at > range / 2 ? range : 0;
    _snapping = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted && _scroll.hasClients) {
        if (calm(context)) {
          _scroll.jumpTo(to);
        } else {
          await _scroll.animateTo(
            to,
            duration: const Duration(milliseconds: 240),
            curve: settle,
          );
        }
      }
      _snapping = false;
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final double scale = MediaQuery.textScalerOf(
      context,
    ).scale(1).clamp(1, 1.4);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final double row = ((room.maxHeight - pad.vertical) * 0.4 / 6).clamp(
          42.0,
          52.0,
        );
        final double title = 44 * scale;
        final double top = pad.top + _bar;
        final double max = top + title + _weekdays + 6 * row + 8;
        final double min = top + _weekdays + row + 8;
        final int day = _c.focus;
        final List<Occurrence> here = _c.shown(day, day + 1);
        final List<Occurrence> later = _c
            .shown(day + 1, day + 22)
            .where((Occurrence o) => o.startDay > day)
            .toList();
        return NotificationListener<ScrollEndNotification>(
          onNotification: (ScrollEndNotification n) => _snap(n, max - min),
          child: CustomScrollView(
            controller: _scroll,
            slivers: <Widget>[
              SliverPersistentHeader(
                pinned: true,
                delegate: _Pinned(
                  min: min,
                  max: max,
                  header: (BuildContext context, double shrink) =>
                      _header(context, shrink / (max - min), row, top, title),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverList.list(
                  children: <Widget>[
                    _sectionTitle(
                      style,
                      day == _c.today
                          ? 'Today'
                          : longDate(day, dateOf(_c.today).year),
                    ),
                    if (here.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Nothing planned',
                                style: style.text(15, color: style.dim),
                              ),
                            ),
                            GlassPressable(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              onPressed: () => _host.compose(
                                start: day * minutesPerDay + 9 * 60,
                              ),
                              child: Text(
                                'Add event',
                                style: style.text(
                                  15,
                                  weight: FontWeight.w600,
                                  color: style.accentInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final Occurrence o in here) _item(o),
                    ..._grouped(style, later),
                  ],
                ),
              ),
              // Enough to fold the month, however little there is.
              SliverToBoxAdapter(
                child: SizedBox(height: math.max(110, room.maxHeight - min)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _item(Occurrence o) => _SwipeRow(host: _host, occurrence: o);

  List<Widget> _grouped(Style style, List<Occurrence> events) {
    final List<Widget> out = <Widget>[];
    int? last;
    for (final Occurrence o in events) {
      if (o.startDay != last) {
        last = o.startDay;
        out.add(
          _sectionTitle(
            style,
            o.startDay == _c.today + 1
                ? 'Tomorrow'
                : longDate(o.startDay, dateOf(_c.today).year),
          ),
        );
      }
      out.add(_item(o));
    }
    return out;
  }

  Widget _sectionTitle(Style style, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: style.text(13, weight: FontWeight.w700, color: style.dim),
      ),
    ),
  );

  Widget _header(
    BuildContext context,
    double t,
    double row,
    double top,
    double titleHeight,
  ) {
    final Style style = Style.of(context);
    final double open = 1 - t.clamp(0.0, 1.0);
    final int first = gridStart(_c.focus, _c.firstWeekday);
    final int week = ((_c.focus - first) / 7).floor();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.page,
        border: Border(bottom: BorderSide(color: style.line)),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: <Widget>[
          // The large title folds away under the buttons.
          Positioned(
            left: 16,
            right: 16,
            top: top - titleHeight * (1 - open),
            height: titleHeight,
            child: Opacity(
              opacity: open,
              child: Semantics(
                header: true,
                label: '${monthName(_c.focus)} ${dateOf(_c.focus).year}',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: monthName(_c.focus),
                          style: style.text(32, weight: FontWeight.w700),
                        ),
                        TextSpan(
                          text: ' ${dateOf(_c.focus).year}',
                          style: style.text(32, color: style.faint),
                        ),
                      ],
                    ),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          ),
          // Folded, its name stands between the buttons.
          if (open < 0.4)
            Positioned(
              left: 110,
              right: 140,
              top: top - _bar + 6,
              height: 50,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 1 - open / 0.4,
                  child: Center(
                    child: Text(
                      shortMonth(_c.focus),
                      textScaler: TextScaler.noScaling,
                      style: style.text(17, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 4,
            right: 4,
            top: top + titleHeight * open,
            height: _weekdays,
            child: ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        weekdayNames[(_c.firstWeekday - 1 + i) % 7][0],
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: style.text(
                          11.5,
                          weight: FontWeight.w600,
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
          Positioned(
            left: 4,
            right: 4,
            top: top + titleHeight * open + _weekdays,
            height: row + 5 * row * open,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 6 * row,
                maxHeight: 6 * row,
                child: Transform.translate(
                  offset: Offset(0, -week * row * (1 - open)),
                  child: PageView.builder(
                    controller: _pages,
                    onPageChanged: (int page) {
                      if (page == _page) return;
                      final int by = page - _page;
                      _page = page;
                      HapticFeedback.selectionClick();
                      _c.goTo(addMonths(_c.focus, by));
                    },
                    itemBuilder: (BuildContext context, int page) {
                      final int index = _anchor + page - _base;
                      return _grid(
                        context,
                        dayOf(index ~/ 12, index % 12 + 1),
                        row,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, int month, double row) {
    final Style style = Style.of(context);
    final int start = gridStart(month, _c.firstWeekday);
    final List<Occurrence> all = _c.shown(start, start + 42);
    return Column(
      children: <Widget>[
        for (int w = 0; w < 6; w++)
          SizedBox(
            height: row,
            child: Row(
              children: <Widget>[
                for (int day = start + 7 * w; day < start + 7 * w + 7; day++)
                  Expanded(child: _cell(context, style, day, month, all)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    Style style,
    int day,
    int month,
    List<Occurrence> all,
  ) {
    final List<int> colors = <int>{
      for (final Occurrence o in all)
        if (o.covers(day)) _c.book.calendar(o.event.calendarId).color,
    }.take(3).toList();
    final int count = all.where((Occurrence o) => o.covers(day)).length;
    final bool outside = dateOf(day).month != dateOf(month).month;
    // A second tap on the chosen day opens it.
    void tap(BuildContext context) {
      HapticFeedback.selectionClick();
      if (day == _c.focus) {
        _host.zoom(day, CalView.day, globalRect(context));
      } else {
        _c.goTo(day);
      }
    }

    return Builder(
      builder: (BuildContext context) => Semantics(
        button: true,
        selected: day == _c.focus,
        label:
            '${longDate(day)}${day == _c.today ? ', today' : ''}, '
            '${count == 0 ? 'no events' : '$count events'}',
        excludeSemantics: true,
        onTap: () => tap(context),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => tap(context),
          onLongPress: () {
            HapticFeedback.mediumImpact();
            _host.compose(start: day * minutesPerDay, allDay: true);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              DayNumber(
                day: day,
                today: day == _c.today,
                chosen: day == _c.focus,
                dimmed: outside,
                size: 32,
                fontSize: 16,
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (final int color in colors)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Dot(
                          style
                              .base(color)
                              .withValues(alpha: outside ? 0.45 : 1),
                          size: 5,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pinned extends SliverPersistentHeaderDelegate {
  _Pinned({required this.min, required this.max, required this.header});

  final double min;
  final double max;
  final Widget Function(BuildContext context, double shrink) header;

  @override
  double get minExtent => min;
  @override
  double get maxExtent => max;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      header(context, math.min(shrinkOffset, max - min));

  @override
  bool shouldRebuild(_Pinned old) => true;
}

// A row of a list: swipe it to delete or to duplicate.
class _SwipeRow extends StatelessWidget {
  const _SwipeRow({required this.host, required this.occurrence});

  final Host host;
  final Occurrence occurrence;

  @override
  Widget build(BuildContext context) {
    final Occurrence o = occurrence;
    return GlassSwipeActions(
      key: ValueKey<String>(o.key),
      leading: <GlassSwipeAction>[
        GlassSwipeAction(
          label: 'Duplicate',
          icon: const Icon(Icons.content_copy_outlined),
          onPressed: () => host.controller.duplicate(o),
        ),
      ],
      trailing: <GlassSwipeAction>[
        GlassSwipeAction(
          label: 'Delete',
          destructive: true,
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () => host.delete(o),
        ),
        GlassSwipeAction(
          label: 'Edit',
          icon: const Icon(Icons.edit_outlined),
          color: const Color(0xFF5E5CE6),
          onPressed: () => host.edit(o),
        ),
      ],
      allowsFullSwipe: o.event.repeat == null,
      actionWidth: 76,
      child: EventRow(
        controller: host.controller,
        occurrence: o,
        onTap: (Rect from) => host.open(o, from),
        onMenu: (Offset at) => host.menu(o, at),
      ),
    );
  }
}

class _AgendaTab extends StatelessWidget {
  const _AgendaTab({required this.host});

  final Host host;

  @override
  Widget build(BuildContext context) {
    final CalendarController c = host.controller;
    final Style style = Style.of(context);
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final int first = c.focus;
    final List<Occurrence> events = c.shown(first, first + 60);
    // An event across days is listed once, on the first day shown.
    final Map<int, List<Occurrence>> days = <int, List<Occurrence>>{};
    for (final Occurrence o in events) {
      days
          .putIfAbsent(math.max(first, o.startDay), () => <Occurrence>[])
          .add(o);
    }
    final List<int> order = days.keys.toList()..sort();
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, pad.top + _bar, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Agenda',
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.4),
                    style: style.text(32, weight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            if (order.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: GlassContentUnavailable(
                  title: 'Nothing coming up',
                  icon: const Icon(Icons.event_available_outlined),
                  description:
                      'No events in the next two months in the calendars '
                      'that are shown.',
                  actions: <Widget>[
                    GlassButton(
                      onPressed: () => host.compose(),
                      child: const Text('New event'),
                    ),
                  ],
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, pad.bottom + 100),
                sliver: SliverList.builder(
                  itemCount: order.length,
                  itemBuilder: (BuildContext context, int i) {
                    final int day = order[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
                          child: Semantics(
                            header: true,
                            child: Text(
                              day == c.today
                                  ? 'Today · ${shortDate(day)}'
                                  : longDate(day, dateOf(c.today).year),
                              style: style.text(
                                13,
                                weight: FontWeight.w700,
                                color: day == c.today
                                    ? style.accentInk
                                    : style.dim,
                              ),
                            ),
                          ),
                        ),
                        for (final Occurrence o in days[day]!)
                          _SwipeRow(host: host, occurrence: o),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Veil(height: pad.top + _bar + 8, strength: 0.82),
        ),
      ],
    );
  }
}

/// A sheet of glass within the app, with two heights: half and all. It is pulled by its top,
/// and pulled down or tapped beside to close it.
class PhoneSheet extends StatefulWidget {
  const PhoneSheet({
    super.key,
    required this.child,
    required this.onClose,
    required this.label,
    this.large = false,
    this.fit = false,
  });

  /// Null closes it.
  final Widget? child;
  final VoidCallback onClose;
  final String label;

  /// Starts at the taller height.
  final bool large;

  /// The lower height is that of the child, which the sheet then scrolls itself.
  final bool fit;

  @override
  State<PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<PhoneSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _height = AnimationController.unbounded(
    vsync: this,
  );
  Widget? _shown;
  bool _tall = false;
  double _room = 0;

  bool _fit = false;
  double? _need;
  double _foot = 16;

  double get _half {
    final double most = _room * 0.56;
    final double? need = _need;
    return !_fit || need == null ? most : math.min(most, need + 28 + _foot);
  }

  void _measured(double height) {
    if (!mounted || height == _need) return;
    setState(() => _need = height);
    if (!_tall && widget.child != null) _settle();
  }

  double get _goal => widget.child == null ? 0 : (_tall ? _room : _half);

  @override
  void initState() {
    super.initState();
    _shown = widget.child;
    _tall = widget.large;
    _fit = widget.fit;
  }

  @override
  void didUpdateWidget(PhoneSheet old) {
    super.didUpdateWidget(old);
    final bool came = widget.child != null;
    // What leaves keeps its height while it goes.
    if (came) {
      _shown = widget.child;
      _fit = widget.fit;
    }
    final bool changed =
        came != (old.child != null) ||
        (came && widget.child!.key != old.child!.key);
    if (changed) {
      _tall = widget.large;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _settle();
      });
    }
  }

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  void _settle([double velocity = 0]) {
    if (calm(context)) {
      _height.value = _goal;
    } else {
      _height
          .animateWith(
            GlassSpring(
              start: _height.value,
              end: _goal,
              velocity: velocity,
              frequency: 2.6,
              dampingRatio: 0.86,
            ),
          )
          .then((_) {
            _height.value = _goal;
            if (widget.child == null && mounted) setState(() => _shown = null);
          });
      return;
    }
    if (widget.child == null) setState(() => _shown = null);
  }

  void _release(DragEndDetails d) {
    final double speed = d.primaryVelocity ?? 0;
    final double end = _height.value - speed * 0.18;
    if (end < _half * 0.65) {
      widget.onClose();
      _settle(-speed);
      return;
    }
    setState(() => _tall = end > (_half + _room) / 2);
    HapticFeedback.selectionClick();
    _settle(-speed);
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double keyboard = media.viewInsets.bottom;
        final double room =
            constraints.maxHeight - media.padding.top - keyboard - 8;
        if (room != _room) {
          _room = room;
          if (!_height.isAnimating) _height.value = _goal;
        }
        // With the keyboard up there is only room for all of it.
        if (keyboard > 0 && !_tall && widget.child != null) {
          _tall = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _settle();
          });
        }
        _foot = math.max(16, keyboard > 0 ? 12 : media.padding.bottom);
        final Widget? content = _shown;
        if (content == null) return const SizedBox.shrink();
        final Widget shown = _fit
            ? SingleChildScrollView(
                key: content.key,
                child: _Measure(onHeight: _measured, child: content),
              )
            : content;
        return AnimatedBuilder(
          animation: _height,
          builder: (BuildContext context, _) {
            final double h = _height.value.clamp(0.0, _room + 20);
            final double presence = (h / math.max(1, _half)).clamp(0.0, 1.0);
            return Stack(
              children: <Widget>[
                if (widget.child != null)
                  Positioned.fill(
                    key: const ValueKey<String>('barrier'),
                    child: Semantics(
                      label: 'Close sheet',
                      onTap: widget.onClose,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: widget.onClose,
                        child: ColoredBox(
                          color: Colors.black.withValues(
                            alpha: 0.22 * presence,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  key: const ValueKey<String>('sheet'),
                  left: 6,
                  right: 6,
                  bottom: keyboard + 6 - (_half - h).clamp(0.0, _room),
                  height: math.max(h, _half),
                  child: IgnorePointer(
                    ignoring: widget.child == null,
                    child: GlassSurface(
                      borderRadius: 34,
                      presence: presence,
                      // More body than a small pane: there is much to read.
                      tint: style.page.withValues(
                        alpha: style.dark ? 0.6 : 0.5,
                      ),
                      child: Opacity(
                        opacity: presence,
                        child: Semantics(
                          scopesRoute: true,
                          explicitChildNodes: true,
                          label: widget.label,
                          child: Column(
                            children: <Widget>[
                              _grabber(style),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    18,
                                    0,
                                    18,
                                    _foot,
                                  ),
                                  child: FocusScope(child: shown),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _grabber(Style style) => Semantics(
    slider: true,
    label: 'Sheet height',
    value: _tall ? 'full' : 'half',
    increasedValue: 'full',
    decreasedValue: 'half',
    onIncrease: () {
      setState(() => _tall = true);
      _settle();
    },
    onDecrease: () {
      setState(() => _tall = false);
      _settle();
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) => _height.stop(),
      onVerticalDragUpdate: (DragUpdateDetails d) =>
          _height.value = (_height.value - d.delta.dy).clamp(0.0, _room),
      onVerticalDragEnd: _release,
      onTap: () {
        setState(() => _tall = !_tall);
        _settle();
      },
      child: SizedBox(
        height: 28,
        width: double.infinity,
        child: Center(
          child: Container(
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: style.ink.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ),
  );
}

// Says how tall its child came out.
class _Measure extends SingleChildRenderObjectWidget {
  const _Measure({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasure(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) =>
      renderObject.onHeight = onHeight;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onHeight);

  ValueChanged<double> onHeight;
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    final double height = size.height;
    if (height == _told) return;
    _told = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}
