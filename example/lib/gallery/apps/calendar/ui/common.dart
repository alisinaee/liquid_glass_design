/// Small pieces that several views use.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import 'style.dart';

/// What a view asks of the app around it.
abstract class CalendarActions {
  /// Shows what an event is about; [from] is where it is on the screen.
  void open(Occurrence occurrence, Rect from);

  /// The menu of an event at [at], a point on the screen.
  void menu(Occurrence occurrence, Offset at);

  /// A menu of any items at [at].
  void showMenu(List<GlassMenuItem> items, Offset at);

  /// An event was moved or resized to these times.
  void reschedule(Occurrence occurrence, int start, int end);

  void compose({int? start, int? end, bool allDay = false});

  void delete(Occurrence occurrence);

  /// Opens the editor of an event.
  void edit(Occurrence occurrence);

  /// Goes into a day, growing from [from] if it is given.
  void zoom(int day, CalView view, [Rect? from]);
}

Rect globalRect(BuildContext context) {
  final RenderBox box = context.findRenderObject()! as RenderBox;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

/// The colour of a calendar as a dot.
class Dot extends StatelessWidget {
  const Dot(this.color, {super.key, this.size = 9});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: SizedBox.square(dimension: size),
  );
}

/// A place to press that has no look of its own until the pointer or the keys are on it:
/// a wash while hovered or held, a ring for keyboard focus, and Enter or Space to press it.
class PressArea extends StatefulWidget {
  const PressArea({
    super.key,
    required this.onTap,
    required this.child,
    this.onDoubleTap,
    this.onSecondaryTapUp,
    this.onLongPress,
    this.radius = 8,
    this.hover = 0.06,
    this.press = 0.12,
    this.focusable = true,
  });

  /// Null leaves it inert.
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final GestureTapUpCallback? onSecondaryTapUp;
  final VoidCallback? onLongPress;
  final double radius;

  /// How strong the wash is, as a share of the ink.
  final double hover;
  final double press;
  final bool focusable;
  final Widget child;

  @override
  State<PressArea> createState() => _PressAreaState();
}

class _PressAreaState extends State<PressArea> {
  bool _hover = false;
  bool _down = false;
  bool _ring = false;

  void _hold(bool down) {
    if (mounted && _down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final bool enabled = widget.onTap != null;
    final double wash = !enabled
        ? 0
        : _down
        ? widget.press
        : _hover || _ring
        ? widget.hover
        : 0;
    return FocusableActionDetector(
      enabled: enabled && widget.focusable,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowHoverHighlight: (bool v) => setState(() => _hover = v),
      onShowFocusHighlight: (bool v) => setState(() => _ring = v),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _hold(true) : null,
        onTapUp: enabled ? (_) => _hold(false) : null,
        onTapCancel: enabled ? () => _hold(false) : null,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        onSecondaryTapUp: widget.onSecondaryTapUp,
        onLongPress: widget.onLongPress,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            color: style.ink.withValues(alpha: wash),
            border: _ring
                ? Border.all(color: style.theme.colors.sky.line, width: 2)
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// An icon to press that has no glass of its own: it lies on glass or on the page.
class IconTap extends StatelessWidget {
  const IconTap({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 36,
    this.iconSize = 20,
    this.color,
    this.selected,
    this.focusNode,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;
  final bool? selected;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => GlassPressable(
    onPressed: onPressed,
    semanticsLabel: label,
    minSize: size,
    selected: selected,
    focusNode: focusNode,
    child: Icon(icon, size: iconSize, color: color ?? Style.of(context).ink),
  );
}

/// A day number in a circle: filled for today, ringed for the chosen one.
class DayNumber extends StatelessWidget {
  const DayNumber({
    super.key,
    required this.day,
    required this.today,
    this.chosen = false,
    this.dimmed = false,
    this.size = 26,
    this.fontSize = 13,
  });

  final int day;
  final bool today;
  final bool chosen;
  final bool dimmed;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return AnimatedContainer(
      duration: motion(context, 180),
      curve: settle,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: today
            ? style.accent
            : chosen
            ? style.ink.withValues(alpha: 0.13)
            : style.accent.withValues(alpha: 0),
      ),
      child: Text(
        '${dateOf(day).day}',
        textScaler: TextScaler.noScaling,
        style: style.text(
          fontSize,
          weight: today || chosen ? FontWeight.w700 : FontWeight.w400,
          figures: true,
          color: today
              ? style.onAccent
              : dimmed
              ? style.faint.withValues(alpha: 0.75)
              : style.ink,
        ),
      ),
    );
  }
}

/// A small month: the sidebar's and the year's.
class MiniMonth extends StatelessWidget {
  const MiniMonth({
    super.key,
    required this.month,
    required this.today,
    required this.firstWeekday,
    required this.onDay,
    this.chosen,
    this.week = false,
    this.busy = const <int>{},
    this.cell = 28,
  });

  /// Any day of the month.
  final int month;
  final int today;
  final int firstWeekday;
  final ValueChanged<int> onDay;
  final int? chosen;

  /// Shades the week of [chosen].
  final bool week;

  /// Days with something on them get a mark.
  final Set<int> busy;
  final double cell;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final int first = monthStart(month);
    final int start = weekStart(first, firstWeekday);
    final DateTime shownMonth = dateOf(month);
    final int? picked = chosen;
    final int? shaded = week && picked != null
        ? weekStart(picked, firstWeekday)
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayNames[(firstWeekday - 1 + i) % 7][0],
                      textScaler: TextScaler.noScaling,
                      style: style.text(
                        cell * 0.36,
                        weight: FontWeight.w600,
                        color: style.faint,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        for (int w = 0; w < 6; w++)
          DecoratedBox(
            decoration: BoxDecoration(
              color: shaded == start + 7 * w
                  ? style.ink.withValues(alpha: 0.07)
                  : null,
              borderRadius: BorderRadius.circular(cell),
            ),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < 7; i++)
                  Expanded(child: _day(context, start + 7 * w + i, shownMonth)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _day(BuildContext context, int day, DateTime shownMonth) {
    if (dateOf(day).month != shownMonth.month) return SizedBox(height: cell);
    final Style style = Style.of(context);
    return Semantics(
      button: true,
      selected: day == chosen,
      label:
          '${longDate(day)} ${dateOf(day).year}'
          '${day == today ? ', today' : ''}${busy.contains(day) ? ', has events' : ''}',
      excludeSemantics: true,
      onTap: () => onDay(day),
      child: PressArea(
        onTap: () => onDay(day),
        radius: cell,
        child: SizedBox(
          height: cell,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              DayNumber(
                day: day,
                today: day == today,
                chosen: day == chosen && !week,
                size: cell - 4,
                fontSize: cell * 0.42,
              ),
              if (busy.contains(day) && day != today)
                Positioned(bottom: 0, child: Dot(style.faint, size: 3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A veil of the page at the top or bottom of what scrolls, so that what lies above it can be
/// read.
class Veil extends StatelessWidget {
  const Veil({
    super.key,
    required this.height,
    this.top = true,
    this.strength = 0.94,
  });

  final double height;
  final bool top;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final Color page = Style.of(context).page;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: <Color>[
                page.withValues(alpha: strength),
                page.withValues(alpha: strength * 0.75),
                page.withValues(alpha: 0),
              ],
              stops: const <double>[0, 0.55, 1],
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet wallpaper of light in the colours of the calendar, under everything.
/// The glows of the wallpaper tint, each with its share of [tintStrength].
const List<(Color, double)> tintGlows = <(Color, double)>[
  (Color(0xFF5E5CE6), 1),
  (Color(0xFFE5484D), 1),
  // A light colour: it needs less to show, and text on it less to read.
  (Color(0xFF0FA8A0), 0.7),
  (Color(0xFF0A84FF), 0.9),
];

/// How strong a glow is at its heart.
double tintStrength(bool dark) => dark ? 0.30 : 0.24;

/// How much of the page lies over the tint: less under the bars, which then have
/// something to bend.
const double pageOverTint = 0.86;
const double barOverTint = 0.62;

class Tint extends StatelessWidget {
  const Tint({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _TintPainter(style.page, style.dark, on),
        size: Size.infinite,
      ),
    );
  }
}

class _TintPainter extends CustomPainter {
  _TintPainter(this.page, this.dark, this.on);

  final Color page;
  final bool dark;
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = page);
    if (!on) return;
    void glow(Offset at, (Color, double) tint, double radius) {
      final (Color color, double share) = tint;
      final Rect box = Rect.fromCircle(center: at, radius: radius);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              color.withValues(alpha: tintStrength(dark) * share),
              color.withValues(alpha: 0),
            ],
          ).createShader(box),
      );
    }

    final double long = size.longestSide;
    glow(Offset.zero, tintGlows[0], long * 0.55);
    glow(Offset(0, size.height), tintGlows[1], long * 0.5);
    glow(Offset(size.width, 0), tintGlows[2], long * 0.4);
    glow(Offset(size.width, size.height), tintGlows[3], long * 0.45);
  }

  @override
  bool shouldRepaint(_TintPainter old) =>
      old.page != page || old.dark != dark || old.on != on;
}

/// "09:00 – 10:30", or the days of an event across them.
String timeRange(Occurrence o, {required bool use24h}) {
  if (o.allDay) {
    return o.lastDay == o.startDay
        ? 'All day'
        : '${shortDate(o.startDay)} – ${shortDate(o.lastDay)}';
  }
  final String from = clock(o.start, use24h: use24h);
  final String to = clock(o.end, use24h: use24h);
  return o.lastDay == o.startDay
      ? '$from – $to'
      : '${shortDate(o.startDay)} $from – ${shortDate(o.lastDay)} $to';
}

/// What a screen reader says for an event.
String spoken(Occurrence o, CalendarInfo calendar, {required bool use24h}) =>
    <String>[
      o.event.name,
      longDate(o.startDay),
      o.allDay && o.lastDay == o.startDay
          ? 'all day'
          : timeRange(o, use24h: use24h).replaceAll('–', 'to'),
      if (o.event.location.isNotEmpty) o.event.location,
      'calendar ${calendar.name}',
      if (o.event.repeat != null) 'repeats',
    ].join(', ');

/// One line of a list of events: a bar in the calendar's colour, the title and the time.
class EventRow extends StatelessWidget {
  const EventRow({
    super.key,
    required this.controller,
    required this.occurrence,
    required this.onTap,
    this.showDate = false,
    this.onMenu,
  });

  final CalendarController controller;
  final Occurrence occurrence;
  final ValueChanged<Rect> onTap;
  final bool showDate;
  final ValueChanged<Offset>? onMenu;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Occurrence o = occurrence;
    final CalendarInfo c = controller.book.calendar(o.event.calendarId);
    final bool h24 = controller.use24h;
    final bool over = !o.allDay && o.end <= controller.nowMinute;
    void tap() => onTap(globalRect(context));
    return Semantics(
      button: true,
      label: spoken(o, c, use24h: h24),
      excludeSemantics: true,
      onTap: tap,
      child: GestureDetector(
        onSecondaryTapUp: onMenu == null
            ? null
            : (TapUpDetails d) => onMenu!(d.globalPosition),
        child: PressArea(
          onTap: tap,
          radius: 12,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: style.base(c.color),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const SizedBox(width: 4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          o.event.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: style.text(
                            16,
                            weight: FontWeight.w600,
                            color: over ? style.dim : style.ink,
                          ),
                        ),
                        if (showDate || o.event.location.isNotEmpty)
                          Text(
                            <String>[
                              if (showDate)
                                '${shortDate(o.startDay)} ${dateOf(o.startDay).year}',
                              if (o.event.location.isNotEmpty) o.event.location,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style.text(13, color: style.dim),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        o.allDay ? 'All day' : clock(o.start, use24h: h24),
                        style: style.text(
                          13,
                          weight: FontWeight.w600,
                          figures: true,
                          color: over ? style.faint : style.ink,
                        ),
                      ),
                      if (!o.allDay)
                        Text(
                          clock(o.end, use24h: h24),
                          style: style.text(
                            13,
                            figures: true,
                            color: style.faint,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
