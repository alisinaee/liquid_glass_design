/// What floats in both layouts: what an event is about, the calendars, search results, quick
/// add and the dialogs.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controller.dart';
import '../model/dates.dart';
import '../model/event.dart';
import '../model/parser.dart';
import 'common.dart';
import 'style.dart';

/// The facts of one event and what to do with it.
class EventSummary extends StatelessWidget {
  const EventSummary({
    super.key,
    required this.controller,
    required this.actions,
    required this.occurrence,
    required this.onClose,
  });

  final CalendarController controller;
  final CalendarActions actions;
  final Occurrence occurrence;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Occurrence o = occurrence;
    final CalEvent e = o.event;
    final CalendarInfo c = controller.book.calendar(e.calendarId);
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 16, color: style.dim),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: style.text(13.5))),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 10),
              child: Dot(style.base(c.color), size: 11),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  e.name,
                  style: style.text(19, weight: FontWeight.w700),
                ),
              ),
            ),
            IconTap(
              icon: Icons.close_rounded,
              label: 'Close',
              size: 30,
              iconSize: 17,
              onPressed: onClose,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          o.lastDay == o.startDay
              ? '${longDate(o.startDay, dateOf(controller.today).year)}\n${timeRange(o, use24h: controller.use24h)}'
              : timeRange(o, use24h: controller.use24h),
          style: style.text(14, color: style.dim, figures: true, height: 1.4),
        ),
        if (e.repeat case final Repeat r) line(Icons.repeat_rounded, r.label),
        if (e.location.isNotEmpty) line(Icons.place_outlined, e.location),
        if (e.link.isNotEmpty) line(Icons.link_rounded, e.link),
        if (e.reminder != Reminder.none)
          line(Icons.notifications_none_rounded, e.reminder.label),
        line(Icons.calendar_month_outlined, c.name),
        if (e.notes.isNotEmpty) line(Icons.notes_rounded, e.notes),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            GlassButton(
              variant: GlassButtonVariant.prominent,
              accentColor: style.accent,
              controlSize: GlassControlSize.small,
              onPressed: () => actions.edit(o),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('Edit'),
              ),
            ),
            const Spacer(),
            if (e.link.isNotEmpty) ...<Widget>[
              IconTap(
                icon: Icons.copy_rounded,
                label: 'Copy link',
                iconSize: 18,
                onPressed: () => Clipboard.setData(ClipboardData(text: e.link)),
              ),
            ],
            IconTap(
              icon: Icons.content_copy_outlined,
              label: 'Duplicate',
              iconSize: 18,
              onPressed: () {
                onClose();
                controller.duplicate(o);
              },
            ),
            IconTap(
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              iconSize: 19,
              color: style.accentInk,
              onPressed: () => actions.delete(o),
            ),
          ],
        ),
      ],
    );
  }
}

/// The calendars with their marks: shown or not, and a menu for each.
class CalendarList extends StatelessWidget {
  const CalendarList({
    super.key,
    required this.controller,
    required this.actions,
    required this.onEdit,
    this.row = 32,
  });

  final CalendarController controller;
  final CalendarActions actions;

  /// Opens the dialog of a calendar; null makes a new one.
  final ValueChanged<CalendarInfo?> onEdit;
  final double row;

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final CalendarInfo c in controller.book.calendars)
          _row(context, style, c),
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => onEdit(null),
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              height: row,
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 6),
                  Icon(Icons.add_rounded, size: 17, color: style.dim),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add calendar',
                      style: style.text(13.5, color: style.dim),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, Style style, CalendarInfo c) {
    final Color color = style.base(c.color);
    void menu(Offset at) => actions.showMenu(<GlassMenuItem>[
      GlassMenuItem(
        label: 'Rename or recolour',
        icon: const Icon(Icons.edit_outlined),
        onSelected: () => onEdit(c),
      ),
      GlassMenuItem(
        label: 'Delete calendar',
        icon: const Icon(Icons.delete_outline_rounded),
        destructive: true,
        enabled: controller.book.calendars.length > 1,
        onSelected: () => controller.removeCalendar(c.id),
      ),
    ], at);
    return Builder(
      builder: (BuildContext context) => Semantics(
        checked: c.visible,
        label: '${c.name} calendar',
        excludeSemantics: true,
        onTap: () => controller.toggleCalendar(c.id),
        onLongPress: () => menu(globalRect(context).center),
        child: GestureDetector(
          onSecondaryTapUp: (TapUpDetails d) => menu(d.globalPosition),
          child: InkWell(
            onTap: () => controller.toggleCalendar(c.id),
            onLongPress: () => menu(globalRect(context).center),
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              height: row,
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: motion(context, 160),
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.visible ? color : color.withValues(alpha: 0),
                      border: Border.all(color: color, width: 1.8),
                    ),
                    child: c.visible
                        ? const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.text(
                        13.5,
                        color: c.visible ? style.ink : style.dim,
                      ),
                    ),
                  ),
                  IconTap(
                    icon: Icons.more_horiz_rounded,
                    label: 'Options for ${c.name}',
                    size: row - 2,
                    iconSize: 16,
                    color: style.faint,
                    onPressed: () => menu(globalRect(context).center),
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

/// The name and colour of a calendar, in a dialog.
class CalendarForm extends StatefulWidget {
  const CalendarForm({
    super.key,
    required this.controller,
    required this.onDone,
    this.calendar,
  });

  final CalendarController controller;
  final CalendarInfo? calendar;
  final VoidCallback onDone;

  @override
  State<CalendarForm> createState() => _CalendarFormState();
}

class _CalendarFormState extends State<CalendarForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.calendar?.name ?? '',
  );
  late int _color =
      widget.calendar?.color ?? widget.controller.book.calendars.length;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _name.text.trim();
    if (name.isEmpty) return;
    widget.controller.saveCalendar(
      CalendarInfo(
        id: widget.calendar?.id ?? widget.controller.newId(),
        name: name,
        color: _color % calendarColors.length,
        visible: widget.calendar?.visible ?? true,
      ),
    );
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            widget.calendar == null ? 'New calendar' : 'Calendar',
            style: style.text(17, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        GlassTextField(
          controller: _name,
          autofocus: true,
          placeholder: 'Name',
          semanticsLabel: 'Calendar name',
          onSubmitted: (_) => _save(),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (int i = 0; i < calendarColors.length; i++)
              GlassPressable(
                semanticsLabel: calendarColors[i].$1,
                selected: i == _color % calendarColors.length,
                minSize: 40,
                onPressed: () => setState(() => _color = i),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: calendarColors[i].$2,
                    border: i == _color % calendarColors.length
                        ? Border.all(color: style.ink, width: 2.5)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: GlassButton(
                onPressed: widget.onDone,
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlassButton(
                variant: GlassButtonVariant.prominent,
                accentColor: style.accent,
                onPressed: _name.text.trim().isEmpty ? null : _save,
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Lunch with Sara tomorrow 1pm": read as it is typed, and shown before it is added.
class QuickAdd extends StatefulWidget {
  const QuickAdd({super.key, required this.controller, required this.onDone});

  final CalendarController controller;
  final VoidCallback onDone;

  @override
  State<QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<QuickAdd> {
  final TextEditingController _text = TextEditingController();

  CalendarController get _c => widget.controller;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Quick get _read => parseQuick(
    _text.text,
    today: _c.today,
    nowMinute: _c.nowMinute % minutesPerDay,
  );

  String? _calendar(Quick q) {
    final String? name = q.calendar?.toLowerCase();
    if (name == null) return null;
    return _c.book.calendars
        .where((CalendarInfo c) => c.name.toLowerCase().startsWith(name))
        .firstOrNull
        ?.id;
  }

  void _add() {
    if (_text.text.trim().isEmpty) return;
    final Quick q = _read;
    _c.compose(
      start: q.start,
      end: q.end,
      allDay: q.allDay,
      title: q.title,
      location: q.location,
      repeat: q.repeat,
      calendarId: _calendar(q),
    );
    _c.save();
    _c.goTo(dayAt(q.start));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    final Quick q = _read;
    final bool empty = _text.text.trim().isEmpty;
    final Occurrence preview = Occurrence(
      CalEvent(
        id: '',
        title: q.title,
        calendarId: '',
        start: q.start,
        end: q.end,
        allDay: q.allDay,
      ),
      q.start,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Quick add',
            style: style.text(17, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        GlassTextField(
          controller: _text,
          autofocus: true,
          placeholder: 'Lunch with Sara tomorrow 1pm',
          semanticsLabel: 'Describe the event',
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _add(),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            empty
                ? 'A title, a day and a time. Try “every Monday 9am”, “3-5 March” or “#work”.'
                : <String>[
                    q.title.isEmpty ? 'New Event' : q.title,
                    longDate(preview.startDay, dateOf(_c.today).year),
                    timeRange(preview, use24h: _c.use24h),
                    if (q.repeat != null) q.repeat!.label,
                    if (q.location.isNotEmpty) q.location,
                  ].join('\n'),
            style: style.text(13, color: style.dim, height: 1.45),
          ),
        ),
        const SizedBox(height: 12),
        GlassButton(
          variant: GlassButtonVariant.prominent,
          accentColor: style.accent,
          onPressed: empty ? null : _add,
          child: const Text('Add event'),
        ),
      ],
    );
  }
}

/// What a search found, or why there is nothing.
class SearchResults extends StatelessWidget {
  const SearchResults({
    super.key,
    required this.controller,
    required this.query,
    required this.onChoose,
    required this.onQuery,
    this.padding = EdgeInsets.zero,
    this.shrink = false,
  });

  final CalendarController controller;
  final String query;
  final void Function(Occurrence occurrence, Rect from) onChoose;

  /// A recent search or a suggestion was taken.
  final ValueChanged<String> onQuery;
  final EdgeInsets padding;
  final bool shrink;

  // Places of what comes next, then the calendars.
  List<String> get _suggestions {
    final int today = controller.today;
    final Set<String> places = <String>{
      for (final Occurrence o in controller.book.between(today, today + 14))
        if (o.event.location.isNotEmpty) o.event.location,
    };
    return <String>[
      ...places.take(3),
      for (final CalendarInfo c in controller.book.calendars.take(3)) c.name,
    ];
  }

  Widget _start(Style style) {
    Widget head(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: style.text(12, weight: FontWeight.w700, color: style.dim),
        ),
      ),
    );
    Widget row(IconData icon, String text) => Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onQuery(text),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 17, color: style.dim),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: style.text(15))),
              ],
            ),
          ),
        ),
      ),
    );
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (controller.recent.isNotEmpty) ...<Widget>[
            head('Recent'),
            for (final String text in controller.recent)
              row(Icons.history_rounded, text),
          ],
          head('Suggestions'),
          for (final String text in _suggestions)
            row(Icons.search_rounded, text),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Style style = Style.of(context);
    if (query.trim().isEmpty) return _start(style);
    final List<Occurrence> found = controller.book.search(
      query,
      controller.today,
    );
    if (found.isEmpty) {
      return Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 24),
            Icon(Icons.search_rounded, size: 36, color: style.faint),
            const SizedBox(height: 10),
            Text(
              'No results',
              textAlign: TextAlign.center,
              style: style.text(16, weight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Nothing matches “${query.trim()}”.',
              textAlign: TextAlign.center,
              style: style.text(13, color: style.dim),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: padding,
      shrinkWrap: shrink,
      itemCount: found.length,
      itemBuilder: (BuildContext context, int i) => EventRow(
        controller: controller,
        occurrence: found[i],
        showDate: true,
        onTap: (Rect from) => onChoose(found[i], from),
      ),
    );
  }
}
