/// Where events that overlap go: side by side in a day, and in rows across a week.
library;

import 'dart:math' as math;

import 'event.dart';

/// The place of an event in the width of its day: from [left] to [left] + [width], both as
/// shares of it.
class Slot {
  const Slot(this.occurrence, this.left, this.width);

  final Occurrence occurrence;
  final double left;
  final double width;
}

/// Lays out the timed events of one day. Events that overlap, directly or through others,
/// share the width in columns; one with free columns to its right takes them too. An event
/// shorter than [minMinutes] counts as that long, which is how tall it is drawn.
List<Slot> layoutDay(List<Occurrence> events, {int minMinutes = 30}) {
  final List<Occurrence> sorted = <Occurrence>[...events]
    ..sort((Occurrence a, Occurrence b) {
      if (a.start != b.start) return a.start.compareTo(b.start);
      return b.end.compareTo(a.end);
    });
  int endOf(Occurrence o) => math.max(o.end, o.start + minMinutes);

  final List<Slot> slots = <Slot>[];
  final List<List<Occurrence>> columns = <List<Occurrence>>[];
  int clusterEnd = 0;

  void close() {
    for (int c = 0; c < columns.length; c++) {
      for (final Occurrence o in columns[c]) {
        int span = 1;
        while (c + span < columns.length &&
            !columns[c + span].any(
              (Occurrence p) => p.start < endOf(o) && o.start < endOf(p),
            )) {
          span++;
        }
        slots.add(Slot(o, c / columns.length, span / columns.length));
      }
    }
    columns.clear();
  }

  for (final Occurrence o in sorted) {
    if (columns.isNotEmpty && o.start >= clusterEnd) close();
    if (columns.isEmpty) clusterEnd = 0;
    clusterEnd = math.max(clusterEnd, endOf(o));
    final List<Occurrence>? free = columns
        .where((List<Occurrence> c) => endOf(c.last) <= o.start)
        .firstOrNull;
    if (free == null) {
      columns.add(<Occurrence>[o]);
    } else {
      free.add(o);
    }
  }
  close();
  return slots;
}

/// An event across the days of a week: in [row], from day [first] to day [last], 0 to 6.
class Bar {
  const Bar(this.occurrence, this.row, this.first, this.last);

  final Occurrence occurrence;
  final int row;
  final int first;
  final int last;
}

/// Places the events of the week that starts on [weekStart] in rows, those across days first.
List<Bar> layoutWeek(List<Occurrence> events, int weekStart, [int days = 7]) {
  final List<Occurrence> inWeek =
      events
          .where(
            (Occurrence o) =>
                o.lastDay >= weekStart && o.startDay < weekStart + days,
          )
          .toList()
        ..sort((Occurrence a, Occurrence b) {
          if (a.spansDays != b.spansDays) return a.spansDays ? -1 : 1;
          if (a.startDay != b.startDay) return a.startDay - b.startDay;
          if (a.spansDays && a.lastDay != b.lastDay) {
            return b.lastDay - a.lastDay;
          }
          return a.start - b.start;
        });
  final List<List<Bar>> rows = <List<Bar>>[];
  final List<Bar> bars = <Bar>[];
  for (final Occurrence o in inWeek) {
    final int first = math.max(0, o.startDay - weekStart);
    final int last = math.min(days - 1, o.lastDay - weekStart);
    int row = 0;
    while (row < rows.length &&
        rows[row].any((Bar b) => b.first <= last && first <= b.last)) {
      row++;
    }
    final Bar bar = Bar(o, row, first, last);
    if (row == rows.length) rows.add(<Bar>[]);
    rows[row].add(bar);
    bars.add(bar);
  }
  return bars;
}
