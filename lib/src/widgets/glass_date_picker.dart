import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_overlays.dart';
import 'glass_pressable.dart';
import 'glass_wheel.dart';

/// What a [GlassDatePicker] picks.
enum GlassDatePickerMode {
  /// A day.
  date,

  /// A time of day.
  time,

  /// A day and a time.
  dateAndTime,
}

/// How a [GlassDatePicker] is shown.
enum GlassDatePickerStyle {
  /// Buttons with the value that open a popover, SwiftUI's `.compact`.
  compact,

  /// A month calendar and time wheels in place, SwiftUI's `.graphical`.
  graphical,
}

/// The words of a [GlassDatePicker], English unless replaced.
@immutable
class GlassDatePickerLabels {
  /// Creates a [GlassDatePickerLabels].
  const GlassDatePickerLabels({
    this.months = const <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    this.weekdays = const <String>['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    this.am = 'AM',
    this.pm = 'PM',
    this.previousMonth = 'Previous month',
    this.nextMonth = 'Next month',
    this.date = 'Date',
    this.time = 'Time',
    this.hour = 'Hour',
    this.minute = 'Minute',
    this.period = 'AM or PM',
  });

  /// Twelve month names, January first.
  final List<String> months;

  /// Seven short weekday names, Monday first.
  final List<String> weekdays;

  /// Before noon.
  final String am;

  /// After noon.
  final String pm;

  /// Label of the back button.
  final String previousMonth;

  /// Label of the forward button.
  final String nextMonth;

  /// Label of the date button.
  final String date;

  /// Label of the time button.
  final String time;

  /// Label of the hour wheel.
  final String hour;

  /// Label of the minute wheel.
  final String minute;

  /// Label of the AM and PM wheel.
  final String period;
}

/// A picker for a day, a time or both, the counterpart of SwiftUI's `DatePicker`.
///
/// In the calendar, arrow keys move by a day and by a week, Page Up and Page
/// Down by a month, and Enter or Space chooses. The time is turned on wheels.
class GlassDatePicker extends StatelessWidget {
  /// Creates a [GlassDatePicker].
  const GlassDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.mode = GlassDatePickerMode.date,
    this.style = GlassDatePickerStyle.compact,
    this.min,
    this.max,
    this.firstDayOfWeek = DateTime.monday,
    this.minuteInterval = 1,
    this.use24HourFormat,
    this.formatDate,
    this.formatTime,
    this.labels = const GlassDatePickerLabels(),
    this.tierPolicy,
    this.spec,
  }) : assert(firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday),
       assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The chosen moment.
  final DateTime value;

  /// Called with the new moment; `null` disables the picker.
  final ValueChanged<DateTime>? onChanged;

  /// Date, time or both.
  final GlassDatePickerMode mode;

  /// Compact buttons or the full picker.
  final GlassDatePickerStyle style;

  /// Earliest moment that can be chosen.
  final DateTime? min;

  /// Latest moment that can be chosen.
  final DateTime? max;

  /// `DateTime.monday` to `DateTime.sunday`.
  final int firstDayOfWeek;

  /// Step of the minute wheel, a divisor of 60.
  final int minuteInterval;

  /// `true` for 0 to 23 hours. Follows the system setting when `null`.
  final bool? use24HourFormat;

  /// Writes a day, such as `Jan 2, 2027` by default.
  final String Function(DateTime date)? formatDate;

  /// Writes a time, such as `9:05 AM` by default.
  final String Function(DateTime time)? formatTime;

  /// Names and accessibility labels.
  final GlassDatePickerLabels labels;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  bool _uses24(BuildContext context) =>
      use24HourFormat ?? MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;

  String _date(DateTime d) {
    if (formatDate != null) return formatDate!(d);
    final String month = labels.months[d.month - 1];
    return '${month.length > 3 ? month.substring(0, 3) : month} ${d.day}, ${d.year}';
  }

  String _time(DateTime d, bool h24) {
    if (formatTime != null) return formatTime!(d);
    final String minute = d.minute.toString().padLeft(2, '0');
    if (h24) return '${d.hour.toString().padLeft(2, '0')}:$minute';
    final int hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$hour:$minute ${d.hour < 12 ? labels.am : labels.pm}';
  }

  Widget _panel(GlassDatePickerMode part, ValueChanged<DateTime>? changed) =>
      _DatePanel(picker: this, part: part, value: value, onChanged: changed);

  Future<void> _open(BuildContext context, GlassDatePickerMode part) => showGlassPopover<void>(
    context: context,
    maxWidth: 340.0,
    padding: const EdgeInsets.all(12.0),
    tierPolicy: tierPolicy,
    spec: spec,
    builder: (BuildContext popover) => _panel(part, onChanged),
  );

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    if (style == GlassDatePickerStyle.graphical) {
      return GlassPlate(
        radius: theme.radii.row,
        tierPolicy: tierPolicy,
        spec: spec,
        padding: const EdgeInsets.all(12.0),
        // Narrower where there is less room.
        child: SizedBox(width: 316.0, child: _panel(mode, onChanged)),
      );
    }

    Widget button(GlassDatePickerMode part, String label, String text) => GlassPlate(
      radius: theme.radii.pill,
      tierPolicy: tierPolicy,
      spec: spec,
      child: Builder(
        builder: (BuildContext anchor) {
          final VoidCallback? open = onChanged == null
              ? null
              : () => unawaited(_open(anchor, part));
          return MergeSemantics(
            child: Semantics(
              value: text,
              child: GlassPressable(
                onPressed: open,
                semanticsLabel: label,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  text,
                  style: theme.typography.subheadline.copyWith(
                    color: theme.colors.label,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: <Widget>[
        if (mode != GlassDatePickerMode.time)
          button(GlassDatePickerMode.date, labels.date, _date(value)),
        if (mode != GlassDatePickerMode.date)
          button(GlassDatePickerMode.time, labels.time, _time(value, _uses24(context))),
      ],
    );
  }
}

// Keeps its own copy of the value: a popover is not rebuilt with its opener.
class _DatePanel extends StatefulWidget {
  const _DatePanel({
    required this.picker,
    required this.part,
    required this.value,
    required this.onChanged,
  });

  final GlassDatePicker picker;
  final GlassDatePickerMode part;
  final DateTime value;
  final ValueChanged<DateTime>? onChanged;

  @override
  State<_DatePanel> createState() => _DatePanelState();
}

class _DatePanelState extends State<_DatePanel> {
  late DateTime _value = widget.value;

  @override
  void didUpdateWidget(_DatePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _value = widget.value;
  }

  void _set(int year, int month, int day, int hour, int minute) {
    DateTime next = _value.isUtc
        ? DateTime.utc(year, month, day, hour, minute)
        : DateTime(year, month, day, hour, minute);
    final DateTime? min = widget.picker.min;
    final DateTime? max = widget.picker.max;
    if (min != null && next.isBefore(min)) next = min;
    if (max != null && next.isAfter(max)) next = max;
    if (next == _value) return;
    setState(() => _value = next);
    widget.onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onChanged != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.part != GlassDatePickerMode.time)
          _Calendar(
            picker: widget.picker,
            value: _value,
            onChanged: enabled
                ? (DateTime d) => _set(d.year, d.month, d.day, _value.hour, _value.minute)
                : null,
          ),
        if (widget.part == GlassDatePickerMode.dateAndTime) const SizedBox(height: 8.0),
        if (widget.part != GlassDatePickerMode.date)
          _TimeWheels(
            picker: widget.picker,
            value: _value,
            onChanged: enabled
                ? (int h, int m) => _set(_value.year, _value.month, _value.day, h, m)
                : null,
          ),
      ],
    );
  }
}

class _TimeWheels extends StatelessWidget {
  const _TimeWheels({required this.picker, required this.value, required this.onChanged});

  final GlassDatePicker picker;
  final DateTime value;
  final void Function(int hour, int minute)? onChanged;

  @override
  Widget build(BuildContext context) {
    final GlassDatePickerLabels labels = picker.labels;
    final bool h24 = picker._uses24(context);
    final int step = picker.minuteInterval;
    final bool pm = value.hour >= 12;
    final bool on = onChanged != null;
    String two(int n) => n.toString().padLeft(2, '0');

    // Hours stand before minutes in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GlassWheelFrame(
        tierPolicy: picker.tierPolicy,
        spec: picker.spec,
        child: Row(
          children: <Widget>[
            Expanded(
              child: GlassWheel(
                count: h24 ? 24 : 12,
                index: h24 ? value.hour : value.hour % 12,
                labelOf: (int i) => h24 ? two(i) : '${i == 0 ? 12 : i}',
                onChanged: on
                    ? (int i) => onChanged!(h24 ? i : i + (pm ? 12 : 0), value.minute)
                    : null,
                semanticsLabel: labels.hour,
              ),
            ),
            Expanded(
              child: GlassWheel(
                count: 60 ~/ step,
                index: value.minute ~/ step,
                labelOf: (int i) => two(i * step),
                onChanged: on ? (int i) => onChanged!(value.hour, i * step) : null,
                semanticsLabel: labels.minute,
              ),
            ),
            if (!h24)
              Expanded(
                child: GlassWheel(
                  count: 2,
                  index: pm ? 1 : 0,
                  labelOf: (int i) => i == 0 ? labels.am : labels.pm,
                  onChanged: on
                      ? (int i) => onChanged!(value.hour % 12 + i * 12, value.minute)
                      : null,
                  semanticsLabel: labels.period,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A move of the keyboard cursor, by days or by months.
class _DayIntent extends Intent {
  const _DayIntent({this.days = 0, this.months = 0});

  final int days;
  final int months;
}

class _Calendar extends StatefulWidget {
  const _Calendar({required this.picker, required this.value, required this.onChanged});

  final GlassDatePicker picker;
  final DateTime value;
  final ValueChanged<DateTime>? onChanged;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  // The day that Tab goes to; its month is the one on show.
  late DateTime _cursor = _day(widget.value);
  final List<FocusNode> _nodes = List<FocusNode>.generate(31, (_) => FocusNode());

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  bool _allowed(DateTime day) {
    final DateTime? min = widget.picker.min;
    final DateTime? max = widget.picker.max;
    return (min == null || !day.isBefore(_day(min))) && (max == null || !day.isAfter(_day(max)));
  }

  DateTime _clamp(DateTime day) {
    final DateTime? min = widget.picker.min;
    final DateTime? max = widget.picker.max;
    if (min != null && day.isBefore(_day(min))) return _day(min);
    if (max != null && day.isAfter(_day(max))) return _day(max);
    return day;
  }

  DateTime _byMonths(int months) {
    final DateTime first = DateTime(_cursor.year, _cursor.month + months);
    return _clamp(
      DateTime(first.year, first.month, math.min(_cursor.day, _daysIn(first.year, first.month))),
    );
  }

  void _move(_DayIntent intent) {
    final DateTime next = intent.months != 0
        ? _byMonths(intent.months)
        : _clamp(DateTime(_cursor.year, _cursor.month, _cursor.day + intent.days));
    setState(() => _cursor = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[next.day - 1].requestFocus();
    });
  }

  @override
  void didUpdateWidget(_Calendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_day(oldWidget.value) != _day(widget.value)) _cursor = _day(widget.value);
  }

  @override
  void dispose() {
    for (final FocusNode node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  Widget _arrow(AppleThemeData theme, int months, String label) {
    final DateTime target = DateTime(_cursor.year, _cursor.month + months);
    final bool on = _allowed(months < 0 ? DateTime(_cursor.year, _cursor.month, 0) : target);
    final Widget glyph = GlassGlyph(GlassGlyphShape.chevron, size: 16.0, color: theme.colors.label);
    return GlassPressable(
      onPressed: on ? () => setState(() => _cursor = _byMonths(months)) : null,
      semanticsLabel: label,
      child: months < 0 ? Transform.flip(flipX: true, child: glyph) : glyph,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final GlassDatePickerLabels labels = widget.picker.labels;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final int year = _cursor.year;
    final int month = _cursor.month;
    final int count = _daysIn(year, month);
    final int lead = (DateTime(year, month).weekday - widget.picker.firstDayOfWeek) % 7;
    final DateTime selected = _day(widget.value);
    final DateTime today = _day(DateTime.now());
    final String title = '${labels.months[month - 1]} $year';

    for (int i = 0; i < 31; i++) {
      _nodes[i].skipTraversal = i + 1 != _cursor.day;
    }

    Widget cell(int day) {
      if (day < 1 || day > count) return const SizedBox(height: 44.0);
      final DateTime date = DateTime(year, month, day);
      final bool chosen = date == selected;
      final bool now = date == today;
      final Color ink = chosen
          ? const Color(0xFFFFFFFF)
          : now
          ? theme.colors.sky.line
          : theme.colors.label;
      return SizedBox(
        height: 44.0,
        child: GlassPressable(
          focusNode: _nodes[day - 1],
          onPressed: widget.onChanged != null && _allowed(date)
              ? () => widget.onChanged!(date)
              : null,
          semanticsLabel: widget.picker._date(date),
          selected: chosen,
          minSize: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Deep enough for white text.
              color: chosen ? const Color(0xFF0066D6) : null,
              border: contrast && chosen ? Border.all(color: theme.colors.label, width: 2) : null,
            ),
            child: SizedBox.square(
              dimension: 38.0,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$day',
                    style: theme.typography.body.copyWith(
                      color: ink,
                      fontWeight: chosen || now ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Text(
                    title,
                    style: theme.typography.headline.copyWith(color: theme.colors.label),
                  ),
                ),
              ),
            ),
            _arrow(theme, -1, labels.previousMonth),
            _arrow(theme, 1, labels.nextMonth),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        labels.weekdays[(widget.picker.firstDayOfWeek - 1 + i) % 7],
                        style: theme.typography.footnote.copyWith(
                          color: theme.colors.secondaryLabel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Shortcuts(
          shortcuts: <ShortcutActivator, Intent>{
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _DayIntent(days: rtl ? 1 : -1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): _DayIntent(days: rtl ? -1 : 1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): const _DayIntent(days: -7),
            const SingleActivator(LogicalKeyboardKey.arrowDown): const _DayIntent(days: 7),
            const SingleActivator(LogicalKeyboardKey.pageUp): const _DayIntent(months: -1),
            const SingleActivator(LogicalKeyboardKey.pageDown): const _DayIntent(months: 1),
          },
          child: Actions(
            actions: <Type, Action<Intent>>{
              _DayIntent: CallbackAction<_DayIntent>(
                onInvoke: (_DayIntent intent) {
                  _move(intent);
                  return null;
                },
              ),
            },
            // Always six weeks, so that the panel keeps its height.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int week = 0; week < 6; week++)
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < 7; i++) Expanded(child: cell(week * 7 + i - lead + 1)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
