/// What the two layouts share: the data with undo, what is shown, and the settings.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'model/book.dart';
import 'model/dates.dart';
import 'model/event.dart';
import 'model/seed.dart';
import 'store/store.dart';

enum CalView { day, week, month, year }

/// An event that is being written or changed, not yet saved.
class Draft {
  const Draft(this.event, [this.of]);

  final CalEvent event;

  /// The occurrence it changes; null for a new event.
  final Occurrence? of;

  bool get isNew => of == null;
}

class CalendarController extends ChangeNotifier {
  CalendarController({CalendarStore? store, DateTime Function()? now})
    : store = store ?? platformStore(),
      _now = now ?? DateTime.now {
    focus = today;
    _book = demoBook(today);
    _load();
  }

  final CalendarStore store;
  final DateTime Function() _now;

  late Book _book;
  Book get book => _book;

  final List<(Book, String)> _undo = <(Book, String)>[];
  final List<(Book, String)> _redo = <(Book, String)>[];

  CalView view = CalView.week;

  /// The day that is looked at.
  late int focus;

  /// [Occurrence.key] of the chosen event.
  String? selected;

  /// The event in the inspector or sheet.
  Draft? draft;

  /// What was searched for and found, newest first.
  List<String> recent = <String>[];

  void remember(String query) {
    final String text = query.trim();
    if (text.isEmpty) return;
    recent = <String>[
      text,
      ...recent.where((String r) => r.toLowerCase() != text.toLowerCase()),
    ].take(4).toList();
    _changed();
  }

  int firstWeekday = DateTime.monday;
  bool use24h = true;
  bool tinted = true;

  int _ids = 0;
  String newId() {
    String id;
    do {
      id = 'e${_now().microsecondsSinceEpoch.toRadixString(36)}-${_ids++}';
    } while (_book.event(id) != null);
    return id;
  }

  int get today => dayOfTime(_now());
  int get nowMinute => minuteOfTime(_now());

  Occurrence? get selectedOccurrence =>
      selected == null ? null : _book.occurrence(selected!);

  /// What is on the days `[from, to)`, with the event being written as it is now.
  List<Occurrence> shown(int from, int to) {
    final List<Occurrence> all = _book.between(from, to);
    final Draft? d = draft;
    if (d == null) return all;
    if (d.of != null) all.removeWhere((Occurrence o) => o.key == d.of!.key);
    final Occurrence written = Occurrence(d.event, d.event.start);
    if (written.startDay < to && written.lastDay >= from) {
      all
        ..add(written)
        ..sort(compareOccurrences);
    }
    return all;
  }

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  String get undoLabel => canUndo ? _undo.last.$2 : '';

  void _load() {
    final String? text = store.read();
    if (text == null) return;
    try {
      final Map<String, Object?> json =
          jsonDecode(text) as Map<String, Object?>;
      _book = Book.fromJson(json);
      firstWeekday = (json['firstWeekday'] as int?) ?? firstWeekday;
      use24h = (json['use24h'] as bool?) ?? use24h;
      tinted = (json['tinted'] as bool?) ?? tinted;
      recent = <String>[...?(json['recent'] as List<Object?>?)?.cast<String>()];
    } on Object catch (error) {
      // What was saved cannot be read: start over rather than not at all.
      debugPrint('Calendar: saved data ignored, $error');
    }
  }

  String encode() => jsonEncode(<String, Object?>{
    'version': 1,
    ..._book.toJson(),
    'firstWeekday': firstWeekday,
    'use24h': use24h,
    'tinted': tinted,
    if (recent.isNotEmpty) 'recent': recent,
  });

  void _changed() {
    store.write(encode());
    notifyListeners();
  }

  void _commit(Book next, String label) {
    _undo.add((_book, label));
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
    _book = next;
    _changed();
  }

  // Which calendars are shown is a matter of looking, not of the data: undo leaves it.
  Book _keepShown(Book other) {
    Book result = other;
    for (final CalendarInfo c in _book.calendars) {
      final CalendarInfo back = result.calendar(c.id);
      if (back.id.isNotEmpty && back.visible != c.visible) {
        result = result.putCalendar(back.copyWith(visible: c.visible));
      }
    }
    return result;
  }

  void undo() {
    if (!canUndo) return;
    final (Book before, String label) = _undo.removeLast();
    _redo.add((_book, label));
    _book = _keepShown(before);
    draft = null;
    _changed();
  }

  void redo() {
    if (!canRedo) return;
    final (Book next, String label) = _redo.removeLast();
    _undo.add((_book, label));
    _book = _keepShown(next);
    draft = null;
    _changed();
  }

  void show(CalView next, {int? day}) {
    view = next;
    focus = day ?? focus;
    notifyListeners();
  }

  void goTo(int day) {
    if (day == focus) return;
    focus = day;
    notifyListeners();
  }

  /// A page back or forward in the current view.
  void step(int by) => goTo(switch (view) {
    CalView.day => focus + by,
    CalView.week => focus + 7 * by,
    CalView.month => addMonths(focus, by),
    CalView.year => addMonths(focus, 12 * by),
  });

  void goToday() => goTo(today);

  void select(String? key) {
    if (key == selected) return;
    selected = key;
    notifyListeners();
  }

  /// Starts a new event; it is saved with [save].
  void compose({
    int? start,
    int? end,
    bool allDay = false,
    String title = '',
    String location = '',
    Repeat? repeat,
    String? calendarId,
  }) {
    int from = start ?? focus * minutesPerDay + _nextHour();
    if (allDay) from = dayAt(from) * minutesPerDay;
    final String calendar =
        calendarId ??
        _book.calendars.where((CalendarInfo c) => c.visible).firstOrNull?.id ??
        _book.calendars.firstOrNull?.id ??
        'home';
    draft = Draft(
      CalEvent(
        id: newId(),
        title: title,
        calendarId: calendar,
        start: from,
        end: end ?? from + (allDay ? minutesPerDay : 60),
        allDay: allDay,
        location: location,
        repeat: repeat,
      ),
    );
    selected = null;
    notifyListeners();
  }

  int _nextHour() => ((nowMinute % minutesPerDay) ~/ 60 + 1).clamp(0, 23) * 60;

  void edit(Occurrence o) {
    draft = Draft(o.event.copyWith(start: o.start, end: o.end), o);
    selected = o.key;
    notifyListeners();
  }

  /// Keeps what is typed, without redrawing the calendar behind for every letter.
  void updateDraft(CalEvent event) {
    if (draft == null) return;
    draft = Draft(event, draft!.of);
    notifyListeners();
  }

  void cancel() {
    if (draft == null) return;
    draft = null;
    notifyListeners();
  }

  void save([Scope scope = Scope.all]) {
    final Draft? d = draft;
    if (d == null) return;
    draft = null;
    final Occurrence? of = d.of;
    if (of == null) {
      selected = '${d.event.id}@${d.event.startDay}';
      _commit(_book.put(d.event), 'New event');
    } else {
      change(of, d.event, scope);
    }
    // So that it is in sight.
    notifyListeners();
  }

  /// [edited] has the start and end that [o] should have.
  void change(Occurrence o, CalEvent edited, Scope scope, [String? label]) {
    final String id = newId();
    final Book next = _book.change(o, edited, scope, newId: id);
    final bool alone = o.event.repeat != null && scope == Scope.one;
    final String eventId = alone ? id : o.event.id;
    selected = '$eventId@${dayAt(edited.start)}';
    _commit(next, label ?? 'Change event');
  }

  void delete(Occurrence o, Scope scope) {
    if (selected == o.key) selected = null;
    if (draft?.of == o) draft = null;
    _commit(_book.delete(o, scope), 'Delete “${o.event.name}”');
  }

  /// A copy of this one occurrence, on the same time.
  void duplicate(Occurrence o) {
    final String id = newId();
    selected = '$id@${o.startDay}';
    _commit(
      _book.put(
        o.event.copyWith(
          id: id,
          start: o.start,
          end: o.end,
          repeat: () => null,
          skipped: const <int>{},
        ),
      ),
      'Duplicate “${o.event.name}”',
    );
  }

  void toggleCalendar(String id) {
    final CalendarInfo c = _book.calendar(id);
    if (c.id.isEmpty) return;
    _book = _book.putCalendar(c.copyWith(visible: !c.visible));
    _changed();
  }

  void saveCalendar(CalendarInfo calendar) => _commit(
    _book.putCalendar(calendar),
    _book.calendar(calendar.id).id.isEmpty ? 'New calendar' : 'Change calendar',
  );

  void removeCalendar(String id) {
    draft = null;
    _commit(_book.removeCalendar(id), 'Delete calendar');
  }

  void settings({int? firstWeekday, bool? use24h, bool? tinted}) {
    this.firstWeekday = firstWeekday ?? this.firstWeekday;
    this.use24h = use24h ?? this.use24h;
    this.tinted = tinted ?? this.tinted;
    _changed();
  }

  void reset() {
    draft = null;
    selected = null;
    focus = today;
    _commit(demoBook(today), 'Reset demo data');
  }
}
