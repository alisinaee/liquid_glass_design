/// Reads an event written as a sentence: "Lunch with Sara tomorrow 1pm at Fig & Olive".
///
/// It knows today, tonight, tomorrow, weekdays, dates as "14 Feb", "Feb 14" or "2027-02-14",
/// "in 3 days", ranges as "3-5 March", times as "1pm", "13:00", "noon" and "9-10:30am",
/// lengths as "for 45 min", repeats as "every week" or "every Monday", a place after "at" or
/// "in", and a calendar as "#work". What is left is the title.
library;

import 'dates.dart';
import 'event.dart';

class Quick {
  const Quick({
    required this.title,
    required this.start,
    required this.end,
    required this.allDay,
    this.repeat,
    this.location = '',
    this.calendar,
    this.understood = false,
  });

  final String title;
  final int start;
  final int end;
  final bool allDay;
  final Repeat? repeat;
  final String location;

  /// The name after "#".
  final String? calendar;

  /// Whether a day or a time was found.
  final bool understood;
}

const String _months =
    'jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|'
    'sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?';
const String _weekdays =
    'mon(?:day)?|tue(?:s(?:day)?)?|wed(?:nesday)?|thu(?:rs(?:day)?)?|fri(?:day)?|'
    'sat(?:urday)?|sun(?:day)?';

int _month(String s) =>
    monthNames.indexWhere(
      (String m) => m.toLowerCase().startsWith(s.substring(0, 3)),
    ) +
    1;

int _weekday(String s) =>
    weekdayNames.indexWhere(
      (String w) => w.toLowerCase().startsWith(s.substring(0, 3)),
    ) +
    1;

/// Minutes after midnight, or null if that is no time.
int? _time(String hour, String? minute, String? half) {
  int h = int.parse(hour);
  final int m = minute == null ? 0 : int.parse(minute);
  if (m > 59) return null;
  if (half != null) {
    if (h < 1 || h > 12) return null;
    h = h % 12 + (half.startsWith('p') ? 12 : 0);
  } else if (h > 23) {
    return null;
  }
  return h * 60 + m;
}

Quick parseQuick(
  String text, {
  required int today,
  required int nowMinute,
  int defaultMinutes = 60,
}) {
  String rest = ' ${text.trim()} ';

  /// Takes the first match of [pattern] out of the text.
  RegExpMatch? take(String pattern) {
    final RegExpMatch? m = RegExp(
      pattern,
      caseSensitive: false,
    ).firstMatch(rest);
    if (m != null) {
      rest = '${rest.substring(0, m.start)} ${rest.substring(m.end)}';
    }
    return m;
  }

  int? day;
  int? lastDay;
  Repeat? repeat;
  int? from;
  int? to;
  int? length;
  bool allDay = false;
  String? calendar;

  final RegExpMatch? tag = take(r'\s#([a-z]+)(?=\s)');
  if (tag != null) calendar = tag[1];

  int year(int month, int d) {
    final int y = dateOf(today).year;
    // A date that has passed means next year's.
    return dayOf(y, month, d) < today ? y + 1 : y;
  }

  bool real(int y, int month, int d) =>
      month >= 1 && month <= 12 && d >= 1 && d <= daysInMonth(y, month);

  if (take(r'\sall[- ]day(?=\s)') != null) allDay = true;

  // Repeats.
  final RegExpMatch? everyDay = take('\\severy\\s+($_weekdays)s?(?=\\s)');
  if (everyDay != null) {
    final int w = _weekday(everyDay[1]!.toLowerCase());
    repeat = Repeat(Frequency.weekly, weekdays: <int>{w});
    day = today + (w - weekdayOf(today) + 7) % 7;
  } else if (take(r'\s(every weekday|weekdays)(?=\s)') != null) {
    repeat = const Repeat(Frequency.weekly, weekdays: <int>{1, 2, 3, 4, 5});
    day = today;
    while (weekdayOf(day!) > 5) {
      day++;
    }
  } else {
    final RegExpMatch? every = take(
      r'\s(every\s+(?:(\d+)\s+)?(day|week|month|year)s?|daily|weekly|monthly|yearly)(?=\s)',
    );
    if (every != null) {
      final String unit = (every[3] ?? every[1]!).toLowerCase();
      final Frequency f = unit.startsWith('da')
          ? Frequency.daily
          : unit.startsWith('week')
          ? Frequency.weekly
          : unit.startsWith('month')
          ? Frequency.monthly
          : Frequency.yearly;
      final int n = int.tryParse(every[2] ?? '') ?? 1;
      repeat = Repeat(f, interval: n < 1 ? 1 : n);
    }
  }

  // Days.
  final RegExpMatch? iso = take(r'\s(\d{4})-(\d{2})-(\d{2})(?=\s)');
  if (iso != null) {
    final int y = int.parse(iso[1]!);
    final int m = int.parse(iso[2]!);
    final int d = int.parse(iso[3]!);
    if (real(y, m, d)) day = dayOf(y, m, d);
  }
  if (iso == null) {
    // "3-5 March", "14 Feb", "Feb 14".
    RegExpMatch? m = take(
      '\\s(\\d{1,2})(?:st|nd|rd|th)?(?:\\s*(?:-|–|to)\\s*(\\d{1,2})(?:st|nd|rd|th)?)?\\s+($_months)\\.?(?=\\s)',
    );
    String? first = m?[1];
    String? second = m?[2];
    String? month = m?[3];
    if (m == null) {
      m = take(
        '\\s($_months)\\.?\\s+(\\d{1,2})(?:st|nd|rd|th)?(?:\\s*(?:-|–|to)\\s*(\\d{1,2})(?:st|nd|rd|th)?)?(?=\\s)',
      );
      month = m?[1];
      first = m?[2];
      second = m?[3];
    }
    if (m != null) {
      final int mo = _month(month!.toLowerCase());
      final int d = int.parse(first!);
      final int y = year(mo, d);
      if (real(y, mo, d)) {
        day = dayOf(y, mo, d);
        final int? e = int.tryParse(second ?? '');
        if (e != null && e > d && real(y, mo, e)) {
          lastDay = dayOf(y, mo, e);
          allDay = true;
        }
      }
    }
  }
  if (take(r'\stomorrow(?=\s)') != null) {
    day = today + 1;
  } else if (take(r'\stoday(?=\s)') != null) {
    day = today;
  } else if (take(r'\stonight(?=\s)') != null) {
    day = today;
    from = 20 * 60;
  }
  final RegExpMatch? inDays = take(
    r'\sin\s+(\d{1,3})\s+(day|week|month)s?(?=\s)',
  );
  if (inDays != null) {
    final int n = int.parse(inDays[1]!);
    day = switch (inDays[2]!.toLowerCase()) {
      'day' => today + n,
      'week' => today + 7 * n,
      _ => addMonths(today, n),
    };
  }
  if (take(r'\snext\s+week(?=\s)') != null) day = today + 7;
  if (day == null) {
    final RegExpMatch? m = take(
      '\\s(?:(next|on|this)\\s+)?($_weekdays)(?=\\s)',
    );
    if (m != null) {
      int ahead = (_weekday(m[2]!.toLowerCase()) - weekdayOf(today) + 7) % 7;
      if (ahead == 0 && m[1]?.toLowerCase() == 'next') ahead = 7;
      day = today + ahead;
    }
  }

  // Lengths.
  final RegExpMatch? lasting = take(
    r'\sfor\s+(\d+(?:\.\d+)?)\s*(h(?:ours?|rs?)?|m(?:in(?:ute)?s?)?|days?)(?=\s)',
  );
  if (lasting != null) {
    final double n = double.parse(lasting[1]!);
    final String unit = lasting[2]!.toLowerCase();
    if (unit.startsWith('d')) {
      allDay = true;
      lastDay = (day ?? today) + (n < 1 ? 0 : n.round() - 1);
    } else {
      length = (unit.startsWith('h') ? n * 60 : n).round();
    }
  }

  // Times.
  if (take(r'\s(?:at\s+)?noon(?=\s)') != null) from = 12 * 60;
  if (take(r'\s(?:at\s+)?midnight(?=\s)') != null) from = 0;
  final RegExpMatch? range = RegExp(
    r'\s(?:from\s+|at\s+)?(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\s*(?:-|–|to|until)\s*(\d{1,2})(?::(\d{2}))?\s*(am|pm)?(?=\s)',
    caseSensitive: false,
  ).firstMatch(rest);
  if (range != null &&
      (range[2] != null ||
          range[3] != null ||
          range[5] != null ||
          range[6] != null)) {
    final String? after = range[6]?.toLowerCase();
    int? a = _time(range[1]!, range[2], range[3]?.toLowerCase() ?? after);
    final int? b = _time(range[4]!, range[5], after);
    // "11-1pm" starts before noon.
    if (a != null && b != null && range[3] == null && after != null && a > b) {
      a = (a + 12 * 60) % minutesPerDay;
    }
    if (a != null && b != null) {
      from = a;
      to = b;
      rest = '${rest.substring(0, range.start)} ${rest.substring(range.end)}';
    }
  }
  if (from == null || (to == null && range == null)) {
    final RegExpMatch? m =
        take(r'\s(?:at\s+|@\s*)?(\d{1,2})(?::(\d{2}))?\s*(am|pm)(?=\s)') ??
        take(r'\s(?:at\s+|@\s*)?(\d{1,2}):(\d{2})()(?=\s)') ??
        take(r'\sat\s+(\d{1,2})()()(?=\s)');
    if (m != null) {
      String? half = m[3]?.toLowerCase();
      if (half != null && half.isEmpty) half = null;
      final String? minute = (m[2]?.isEmpty ?? true) ? null : m[2];
      int? t = _time(m[1]!, minute, half);
      // A bare "at 3" is in the afternoon.
      if (t != null && half == null && minute == null && t < 7 * 60) {
        t += 12 * 60;
      }
      from = t ?? from;
    }
  }

  // The place, after "at" or "in", up to the end.
  String location = '';
  final RegExpMatch? place = take(r'\s(?:at|in|@)\s+([^\s].*?)\s*$');
  if (place != null) location = place[1]!.replaceAll(RegExp(r'\s+'), ' ');

  String title = rest
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+(on|at|from)$', caseSensitive: false), '')
      .replaceAll(RegExp(r'[,;:\-–]+$'), '')
      .trim();
  if (title.isNotEmpty) title = title[0].toUpperCase() + title.substring(1);

  final bool understood = day != null || from != null || allDay;
  int d = day ?? today;
  if (from == null && day != null && lasting == null) allDay = true;
  if (allDay) {
    return Quick(
      title: title,
      start: d * minutesPerDay,
      end: ((lastDay ?? d) + 1) * minutesPerDay,
      allDay: true,
      repeat: repeat,
      location: location,
      calendar: calendar,
      understood: understood,
    );
  }
  // With no time, the next full hour; a time today that has passed stays today.
  final int time = from ?? ((nowMinute ~/ 60) + 1).clamp(0, 23) * 60;
  final int start = d * minutesPerDay + time;
  int end = to == null
      ? start + (length ?? defaultMinutes)
      : d * minutesPerDay + to;
  if (end <= start) end += minutesPerDay;
  return Quick(
    title: title,
    start: start,
    end: end,
    allDay: false,
    repeat: repeat,
    location: location,
    calendar: calendar,
    understood: understood,
  );
}
