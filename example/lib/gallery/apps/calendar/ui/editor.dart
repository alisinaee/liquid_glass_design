/// The form of an event, in the inspector of a window and in the sheet of a phone.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controller.dart';
import '../model/book.dart';
import '../model/dates.dart';
import '../model/event.dart';
import 'common.dart';
import 'style.dart';

/// Asks whether a change is for one occurrence or all; null is neither.
typedef AskScope = Future<Scope?> Function(String title);

/// Saves the draft, asking about the series when it repeats.
Future<void> saveDraft(CalendarController c, AskScope ask) async {
  final Draft? draft = c.draft;
  if (draft == null) return;
  final Occurrence? of = draft.of;
  if (of == null || of.event.repeat == null) {
    c.save();
    return;
  }
  // A change of the rule is for the series.
  if (draft.event.repeat != of.event.repeat) {
    c.save(Scope.all);
    return;
  }
  final Scope? scope = await ask('Save changes to a repeating event?');
  if (scope != null) c.save(scope);
}

DateTime _date(int minute) {
  final DateTime t = timeOf(minute);
  return DateTime(t.year, t.month, t.day, t.hour, t.minute);
}

class EventEditor extends StatefulWidget {
  const EventEditor({
    super.key,
    required this.controller,
    required this.initial,
    required this.onSave,
    required this.onDelete,
  });

  /// Shown again while its sheet leaves, when the draft is gone already.
  final Draft initial;
  final CalendarController controller;
  final VoidCallback onSave;
  final ValueChanged<Occurrence> onDelete;

  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  late final TextEditingController _title;
  late final TextEditingController _place;
  late final TextEditingController _link;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final CalEvent first = widget.initial.event;
    _title = TextEditingController(text: first.title);
    _place = TextEditingController(text: first.location);
    _link = TextEditingController(text: first.link);
    _notes = TextEditingController(text: first.notes);
  }

  CalendarController get _c => widget.controller;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _link.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _set(CalEvent e) => _c.updateDraft(e);

  // A new start keeps the length; a new end is never before the start.
  void _start(CalEvent e, int start) =>
      _set(e.copyWith(start: start, end: start + e.duration));

  void _end(CalEvent e, int end) => _set(
    e.copyWith(
      end: end > e.start ? end : e.start + (e.allDay ? minutesPerDay : 15),
    ),
  );

  void _allDay(CalEvent e, bool on) {
    if (on) {
      final int first = dayAt(e.start);
      final int last = dayAt(e.end > e.start ? e.end - 1 : e.start);
      _set(
        e.copyWith(
          allDay: true,
          start: first * minutesPerDay,
          end: (last + 1) * minutesPerDay,
        ),
      );
    } else {
      final int start = e.start + 9 * 60;
      _set(e.copyWith(allDay: false, start: start, end: start + 60));
    }
  }

  Widget _label(Style style, String text, Widget control) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: <Widget>[
        SizedBox(
          width: 62,
          child: Text(text, style: style.text(13, color: style.dim)),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: control),
        ),
      ],
    ),
  );

  Widget _moment(Style style, CalEvent e, bool start) {
    final int minute = start
        ? e.start
        : (e.allDay ? e.end - minutesPerDay : e.end);
    void put(DateTime day, int time) {
      final int m = dayOf(day.year, day.month, day.day) * minutesPerDay + time;
      if (start) {
        _start(e, m);
      } else {
        _end(e, e.allDay ? m + minutesPerDay : m);
      }
    }

    return _label(
      style,
      start ? 'Starts' : 'Ends',
      Wrap(
        spacing: 6,
        runSpacing: 4,
        alignment: WrapAlignment.end,
        children: <Widget>[
          GlassDatePicker(
            value: _date(minute),
            firstDayOfWeek: _c.firstWeekday,
            formatDate: (DateTime d) =>
                '${d.day} ${monthNames[d.month - 1].substring(0, 3)} ${d.year}',
            onChanged: (DateTime d) => put(d, minute % minutesPerDay),
          ),
          if (!e.allDay)
            GlassDatePicker(
              value: _date(minute),
              mode: GlassDatePickerMode.time,
              use24HourFormat: _c.use24h,
              minuteInterval: 5,
              formatTime: (DateTime d) =>
                  clock(d.hour * 60 + d.minute, use24h: _c.use24h),
              onChanged: (DateTime d) =>
                  put(_date(minute), d.hour * 60 + d.minute),
            ),
        ],
      ),
    );
  }

  Widget _repeat(Style style, CalEvent e) {
    final Repeat? repeat = e.repeat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _label(
          style,
          'Repeat',
          GlassPicker<String>(
            semanticsLabel: 'Repeat',
            options: const <String, String>{
              'never': 'Never',
              'daily': 'Daily',
              'weekly': 'Weekly',
              'monthly': 'Monthly',
              'yearly': 'Yearly',
            },
            value: repeat?.frequency.name ?? 'never',
            onChanged: (String v) => _set(
              e.copyWith(
                repeat: () => v == 'never'
                    ? null
                    : Repeat(
                        Frequency.values.byName(v),
                        weekdays: v == 'weekly'
                            ? <int>{weekdayOf(dayAt(e.start))}
                            : const <int>{},
                        until: repeat?.until,
                      ),
              ),
            ),
          ),
        ),
        if (repeat?.frequency == Frequency.weekly)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: _weekday(
                      style,
                      e,
                      repeat!,
                      (_c.firstWeekday - 1 + i) % 7 + 1,
                    ),
                  ),
              ],
            ),
          ),
        if (repeat != null)
          _label(
            style,
            'Until',
            Wrap(
              spacing: 4,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (repeat.until == null)
                  GlassPressable(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () => _set(
                      e.copyWith(
                        repeat: () => repeat.copyWith(
                          until: () => addMonths(dayAt(e.start), 3),
                        ),
                      ),
                    ),
                    child: Text(
                      'Forever · set an end',
                      style: style.text(13, color: style.ink),
                    ),
                  )
                else ...<Widget>[
                  GlassDatePicker(
                    value: _date(repeat.until! * minutesPerDay),
                    firstDayOfWeek: _c.firstWeekday,
                    onChanged: (DateTime d) => _set(
                      e.copyWith(
                        repeat: () => repeat.copyWith(
                          until: () => dayOf(d.year, d.month, d.day),
                        ),
                      ),
                    ),
                  ),
                  IconTap(
                    icon: Icons.close_rounded,
                    label: 'Repeat forever',
                    iconSize: 16,
                    size: 32,
                    onPressed: () => _set(
                      e.copyWith(
                        repeat: () => repeat.copyWith(until: () => null),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _weekday(Style style, CalEvent e, Repeat repeat, int weekday) {
    final Set<int> days = repeat.weekdays.isEmpty
        ? <int>{weekdayOf(dayAt(e.start))}
        : repeat.weekdays;
    final bool on = days.contains(weekday);
    return Center(
      child: GlassPressable(
        semanticsLabel: weekdayNames[weekday - 1],
        selected: on,
        minSize: 30,
        fill: on ? style.accent : style.ink.withValues(alpha: 0.08),
        onPressed: () {
          final Set<int> next = <int>{...days};
          on ? next.remove(weekday) : next.add(weekday);
          if (next.isEmpty) return;
          _set(e.copyWith(repeat: () => repeat.copyWith(weekdays: next)));
        },
        child: Text(
          weekdayNames[weekday - 1][0],
          textScaler: TextScaler.noScaling,
          style: style.text(
            12,
            weight: FontWeight.w700,
            color: on ? style.onAccent : style.ink,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Draft draft = _c.draft ?? widget.initial;
    final CalEvent e = draft.event;
    final Widget divider = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(height: 1, child: ColoredBox(color: style.line)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  draft.isNew ? 'New event' : 'Edit event',
                  style: style.text(17, weight: FontWeight.w700),
                ),
              ),
            ),
            IconTap(
              icon: Icons.close_rounded,
              label: 'Cancel',
              size: 32,
              iconSize: 18,
              onPressed: _c.cancel,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              GlassTextField(
                controller: _title,
                placeholder: 'Title',
                semanticsLabel: 'Title',
                autofocus: draft.isNew,
                onChanged: (String v) =>
                    _set((_c.draft ?? widget.initial).event.copyWith(title: v)),
                onSubmitted: (_) => widget.onSave(),
              ),
              const SizedBox(height: 8),
              GlassTextField(
                controller: _place,
                placeholder: 'Location',
                semanticsLabel: 'Location',
                onChanged: (String v) => _set(
                  (_c.draft ?? widget.initial).event.copyWith(location: v),
                ),
              ),
              divider,
              MergeSemantics(
                child: _label(
                  style,
                  'All day',
                  GlassSwitch(
                    value: e.allDay,
                    semanticsLabel: 'All day',
                    onChanged: (bool v) => _allDay(e, v),
                  ),
                ),
              ),
              _moment(style, e, true),
              _moment(style, e, false),
              divider,
              _repeat(style, e),
              divider,
              _label(
                style,
                'Calendar',
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Dot(style.base(_c.book.calendar(e.calendarId).color)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: GlassPicker<String>(
                        semanticsLabel: 'Calendar',
                        options: <String, String>{
                          for (final CalendarInfo c in _c.book.calendars)
                            c.id: c.name,
                        },
                        value: e.calendarId,
                        onChanged: (String v) =>
                            _set(e.copyWith(calendarId: v)),
                      ),
                    ),
                  ],
                ),
              ),
              _label(
                style,
                'Alert',
                GlassPicker<Reminder>(
                  semanticsLabel: 'Alert',
                  options: <Reminder, String>{
                    for (final Reminder r in Reminder.values) r: r.label,
                  },
                  value: e.reminder,
                  onChanged: (Reminder v) => _set(e.copyWith(reminder: v)),
                ),
              ),
              divider,
              GlassTextField(
                controller: _link,
                placeholder: 'Link',
                semanticsLabel: 'Link',
                keyboardType: TextInputType.url,
                onChanged: (String v) =>
                    _set((_c.draft ?? widget.initial).event.copyWith(link: v)),
              ),
              const SizedBox(height: 8),
              GlassTextEditor(
                controller: _notes,
                placeholder: 'Notes',
                semanticsLabel: 'Notes',
                minLines: 3,
                maxLines: 6,
                onChanged: (String v) =>
                    _set((_c.draft ?? widget.initial).event.copyWith(notes: v)),
              ),
              if (draft.of case final Occurrence of) ...<Widget>[
                const SizedBox(height: 8),
                Center(
                  child: GlassPressable(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    onPressed: () => widget.onDelete(of),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: style.accentInk,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Delete event',
                          style: style.text(
                            14,
                            weight: FontWeight.w600,
                            color: style.accentInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: GlassButton(
                onPressed: _c.cancel,
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlassButton(
                variant: GlassButtonVariant.prominent,
                accentColor: style.accent,
                onPressed: widget.onSave,
                child: Text(draft.isNew ? 'Add' : 'Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
