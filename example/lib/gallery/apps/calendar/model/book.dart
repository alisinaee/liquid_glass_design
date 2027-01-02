/// All calendars and events, and what can be done with them. Every change gives a new [Book],
/// which is what undo keeps.
library;

import 'dates.dart';
import 'event.dart';

/// Which occurrences of a repeating event a change is for.
enum Scope { one, all }

/// The start days of the occurrences of [event] that start in `[from, to)`.
Iterable<int> startDays(CalEvent event, int from, int to) sync* {
  final int first = event.startDay;
  final Repeat? repeat = event.repeat;
  if (repeat == null) {
    if (first >= from && first < to) yield first;
    return;
  }
  final int? until = repeat.until;
  final int stop = until == null || until + 1 > to ? to : until + 1;
  final int every = repeat.interval;
  bool wanted(int day) =>
      day >= from && day >= first && !event.skipped.contains(day);

  switch (repeat.frequency) {
    case Frequency.daily:
      // Jump close to the window instead of walking there from the start.
      final int skip = from > first ? (from - first) ~/ every : 0;
      for (int d = first + skip * every; d < stop; d += every) {
        if (wanted(d)) yield d;
      }
    case Frequency.weekly:
      final List<int> days = repeat.weekdays.isEmpty
          ? <int>[weekdayOf(first)]
          : (repeat.weekdays.toList()..sort());
      // Weeks count from the Monday of the first one, whatever the calendar shows.
      final int monday = weekStart(first, DateTime.monday);
      final int skip = from > monday ? (from - monday) ~/ (7 * every) : 0;
      for (int w = monday + skip * 7 * every; w < stop; w += 7 * every) {
        for (final int weekday in days) {
          final int d = w + weekday - 1;
          if (d < stop && wanted(d)) yield d;
        }
      }
    case Frequency.monthly:
    case Frequency.yearly:
      final DateTime start = dateOf(first);
      final int step = repeat.frequency == Frequency.yearly
          ? 12 * every
          : every;
      for (int i = 0; ; i++) {
        final int month = start.month + i * step;
        if (dayOf(start.year, month) >= stop) break;
        final int d = dayOf(start.year, month, start.day);
        // It rolled over into the next month: that date does not exist.
        if (dateOf(d).day != start.day) continue;
        if (d < stop && wanted(d)) yield d;
      }
  }
}

class Book {
  const Book({required this.calendars, required this.events});

  static const Book empty = Book(
    calendars: <CalendarInfo>[],
    events: <CalEvent>[],
  );

  final List<CalendarInfo> calendars;
  final List<CalEvent> events;

  CalendarInfo calendar(String id) => calendars.firstWhere(
    (CalendarInfo c) => c.id == id,
    orElse: () => const CalendarInfo(id: '', name: 'Calendar', color: 0),
  );

  CalEvent? event(String id) {
    for (final CalEvent e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// The occurrence with [Occurrence.key] [key], or null if it is gone.
  Occurrence? occurrence(String key) {
    final int at = key.lastIndexOf('@');
    if (at < 0) return null;
    final CalEvent? e = event(key.substring(0, at));
    final int? day = int.tryParse(key.substring(at + 1));
    if (e == null || day == null) return null;
    if (e.repeat != null && !startDays(e, day, day + 1).contains(day)) {
      return null;
    }
    if (e.repeat == null && e.startDay != day) return null;
    return Occurrence(e, day * minutesPerDay + e.start % minutesPerDay);
  }

  /// What takes place on the days `[from, to)` in the calendars that are shown, by start,
  /// longer first.
  List<Occurrence> between(int from, int to) {
    final Set<String> hidden = <String>{
      for (final CalendarInfo c in calendars)
        if (!c.visible) c.id,
    };
    final List<Occurrence> found = <Occurrence>[];
    for (final CalEvent e in events) {
      if (hidden.contains(e.calendarId)) continue;
      // An occurrence that starts earlier may still reach into the window.
      final int reach = e.duration ~/ minutesPerDay + 1;
      for (final int d in startDays(e, from - reach, to)) {
        final Occurrence o = Occurrence(
          e,
          d * minutesPerDay + e.start % minutesPerDay,
        );
        if (o.lastDay >= from) found.add(o);
      }
    }
    return found..sort(compareOccurrences);
  }

  List<Occurrence> on(int day) => between(day, day + 1);

  /// Events whose title, place or notes have every word of [query]: for a repeating one its
  /// next occurrence from [today], or its last. Upcoming first, then past ones, newest first.
  List<Occurrence> search(String query, int today) {
    final List<String> words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return const <Occurrence>[];
    final List<Occurrence> upcoming = <Occurrence>[];
    final List<Occurrence> past = <Occurrence>[];
    for (final CalEvent e in events) {
      final CalendarInfo c = calendar(e.calendarId);
      if (!c.visible) continue;
      final String text = '${e.title} ${e.location} ${e.notes} ${c.name}'
          .toLowerCase();
      if (!words.every(text.contains)) continue;
      int? next = startDays(e, today, today + 800).firstOrNull;
      int? last;
      if (next == null) {
        for (final int d in startDays(e, today - 1500, today)) {
          last = d;
        }
        last ??= e.startDay;
      }
      final int day = next ?? last!;
      final Occurrence o = Occurrence(
        e,
        day * minutesPerDay + e.start % minutesPerDay,
      );
      (day >= today ? upcoming : past).add(o);
    }
    upcoming.sort(compareOccurrences);
    past.sort((Occurrence a, Occurrence b) => b.start.compareTo(a.start));
    return <Occurrence>[...upcoming, ...past];
  }

  Book _withEvents(List<CalEvent> next) =>
      Book(calendars: calendars, events: next);

  /// Adds [event], or replaces the one with its id.
  Book put(CalEvent event) {
    final int at = events.indexWhere((CalEvent e) => e.id == event.id);
    final List<CalEvent> next = <CalEvent>[...events];
    if (at < 0) {
      next.add(event);
    } else {
      next[at] = event;
    }
    return _withEvents(next);
  }

  Book remove(String id) => _withEvents(<CalEvent>[
    for (final CalEvent e in events)
      if (e.id != id) e,
  ]);

  /// Applies what was done to one occurrence of an event: [edited] has its new fields, with
  /// [CalEvent.start] and [CalEvent.end] of that occurrence. With [Scope.one] a repeating
  /// event leaves that occurrence out and [newId] becomes an event of its own; with
  /// [Scope.all] the whole series moves by as much as the occurrence did.
  Book change(
    Occurrence occurrence,
    CalEvent edited,
    Scope scope, {
    required String newId,
  }) {
    final CalEvent old = occurrence.event;
    if (old.repeat == null) return put(edited.copyWith(id: old.id));
    if (scope == Scope.one) {
      return put(
        old.copyWith(skipped: <int>{...old.skipped, occurrence.startDay}),
      ).put(
        edited.copyWith(id: newId, repeat: () => null, skipped: const <int>{}),
      );
    }
    final int moved = dayAt(edited.start) - occurrence.startDay;
    final int start =
        (old.startDay + moved) * minutesPerDay + edited.start % minutesPerDay;
    Repeat? repeat = edited.repeat;
    // Moving the series to other days takes its weekdays along, unless they were edited.
    if (repeat != null &&
        moved != 0 &&
        repeat.weekdays.isNotEmpty &&
        repeat == old.repeat) {
      repeat = repeat.copyWith(
        weekdays: <int>{
          for (final int d in repeat.weekdays) (d - 1 + moved) % 7 + 1,
        },
      );
    }
    return put(
      edited.copyWith(
        id: old.id,
        start: start,
        end: start + edited.duration,
        repeat: () => repeat,
        skipped: <int>{for (final int d in old.skipped) d + moved},
      ),
    );
  }

  Book delete(Occurrence occurrence, Scope scope) {
    final CalEvent e = occurrence.event;
    if (e.repeat == null || scope == Scope.all) return remove(e.id);
    return put(e.copyWith(skipped: <int>{...e.skipped, occurrence.startDay}));
  }

  Book putCalendar(CalendarInfo calendar) {
    final int at = calendars.indexWhere(
      (CalendarInfo c) => c.id == calendar.id,
    );
    final List<CalendarInfo> next = <CalendarInfo>[...calendars];
    if (at < 0) {
      next.add(calendar);
    } else {
      next[at] = calendar;
    }
    return Book(calendars: next, events: events);
  }

  /// Takes a calendar and its events away.
  Book removeCalendar(String id) => Book(
    calendars: <CalendarInfo>[
      for (final CalendarInfo c in calendars)
        if (c.id != id) c,
    ],
    events: <CalEvent>[
      for (final CalEvent e in events)
        if (e.calendarId != id) e,
    ],
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'calendars': <Object?>[for (final CalendarInfo c in calendars) c.toJson()],
    'events': <Object?>[for (final CalEvent e in events) e.toJson()],
  };

  static Book fromJson(Map<String, Object?> json) => Book(
    calendars: <CalendarInfo>[
      for (final Object? c in json['calendars']! as List<Object?>)
        CalendarInfo.fromJson(c! as Map<String, Object?>),
    ],
    events: <CalEvent>[
      for (final Object? e in json['events']! as List<Object?>)
        CalEvent.fromJson(e! as Map<String, Object?>),
    ],
  );
}

int compareOccurrences(Occurrence a, Occurrence b) {
  if (a.start != b.start) return a.start.compareTo(b.start);
  if (a.end != b.end) return b.end.compareTo(a.end);
  return a.event.title.compareTo(b.event.title);
}
