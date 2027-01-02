/// What a calendar holds: events, their repeats and the calendars they belong to.
library;

import 'dates.dart';

enum Frequency { daily, weekly, monthly, yearly }

/// How an event repeats. Dates that do not exist, such as 31 April or 29 February in a common
/// year, are skipped, as the iCalendar rules say.
class Repeat {
  const Repeat(
    this.frequency, {
    this.interval = 1,
    this.weekdays = const <int>{},
    this.until,
  }) : assert(interval > 0);

  final Frequency frequency;
  final int interval;

  /// For weekly repeats, 1 for Monday to 7 for Sunday. Empty means the day of the start.
  final Set<int> weekdays;

  /// The last day an occurrence may start on.
  final int? until;

  Repeat copyWith({
    Frequency? frequency,
    int? interval,
    Set<int>? weekdays,
    int? Function()? until,
  }) => Repeat(
    frequency ?? this.frequency,
    interval: interval ?? this.interval,
    weekdays: weekdays ?? this.weekdays,
    until: until == null ? this.until : until(),
  );

  String get label {
    final String every = switch (frequency) {
      Frequency.daily => interval == 1 ? 'Every day' : 'Every $interval days',
      Frequency.weekly =>
        interval == 1 ? 'Every week' : 'Every $interval weeks',
      Frequency.monthly =>
        interval == 1 ? 'Every month' : 'Every $interval months',
      Frequency.yearly =>
        interval == 1 ? 'Every year' : 'Every $interval years',
    };
    final String days = frequency == Frequency.weekly && weekdays.isNotEmpty
        ? ' on ${(weekdays.toList()..sort()).map((int d) => weekdayNames[d - 1].substring(0, 3)).join(', ')}'
        : '';
    final int? end = until;
    final String to = end == null
        ? ''
        : ' until ${dateOf(end).day} ${shortMonth(end)} ${dateOf(end).year}';
    return '$every$days$to';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'frequency': frequency.name,
    'interval': interval,
    if (weekdays.isNotEmpty) 'weekdays': weekdays.toList()..sort(),
    'until': ?until,
  };

  static Repeat fromJson(Map<String, Object?> json) => Repeat(
    Frequency.values.byName(json['frequency']! as String),
    interval: (json['interval'] as int?) ?? 1,
    weekdays: <int>{...?(json['weekdays'] as List<Object?>?)?.cast<int>()},
    until: json['until'] as int?,
  );

  @override
  bool operator ==(Object other) =>
      other is Repeat &&
      other.frequency == frequency &&
      other.interval == interval &&
      other.until == until &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays);

  @override
  int get hashCode => Object.hash(
    frequency,
    interval,
    until,
    Object.hashAllUnordered(weekdays),
  );
}

enum Reminder {
  none('None', null),
  atStart('At start time', 0),
  five('5 minutes before', 5),
  fifteen('15 minutes before', 15),
  hour('1 hour before', 60),
  day('1 day before', 1440);

  const Reminder(this.label, this.minutes);

  final String label;
  final int? minutes;
}

class CalEvent {
  const CalEvent({
    required this.id,
    required this.title,
    required this.calendarId,
    required this.start,
    required this.end,
    this.allDay = false,
    this.repeat,
    this.skipped = const <int>{},
    this.location = '',
    this.notes = '',
    this.link = '',
    this.reminder = Reminder.none,
  }) : assert(end >= start);

  final String id;
  final String title;
  final String calendarId;

  /// Wall-clock minutes. An all-day event starts and ends at midnight, and [end] is the
  /// midnight after its last day.
  final int start;
  final int end;
  final bool allDay;
  final Repeat? repeat;

  /// Start days of occurrences that were deleted or changed on their own.
  final Set<int> skipped;

  final String location;
  final String notes;
  final String link;
  final Reminder reminder;

  int get duration => end - start;
  int get startDay => dayAt(start);
  String get name => title.trim().isEmpty ? 'New Event' : title.trim();

  CalEvent copyWith({
    String? id,
    String? title,
    String? calendarId,
    int? start,
    int? end,
    bool? allDay,
    Repeat? Function()? repeat,
    Set<int>? skipped,
    String? location,
    String? notes,
    String? link,
    Reminder? reminder,
  }) => CalEvent(
    id: id ?? this.id,
    title: title ?? this.title,
    calendarId: calendarId ?? this.calendarId,
    start: start ?? this.start,
    end: end ?? this.end,
    allDay: allDay ?? this.allDay,
    repeat: repeat == null ? this.repeat : repeat(),
    skipped: skipped ?? this.skipped,
    location: location ?? this.location,
    notes: notes ?? this.notes,
    link: link ?? this.link,
    reminder: reminder ?? this.reminder,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'calendar': calendarId,
    'start': start,
    'end': end,
    if (allDay) 'allDay': true,
    if (repeat != null) 'repeat': repeat!.toJson(),
    if (skipped.isNotEmpty) 'skipped': skipped.toList()..sort(),
    if (location.isNotEmpty) 'location': location,
    if (notes.isNotEmpty) 'notes': notes,
    if (link.isNotEmpty) 'link': link,
    if (reminder != Reminder.none) 'reminder': reminder.name,
  };

  static CalEvent fromJson(Map<String, Object?> json) => CalEvent(
    id: json['id']! as String,
    title: json['title']! as String,
    calendarId: json['calendar']! as String,
    start: json['start']! as int,
    end: json['end']! as int,
    allDay: json['allDay'] == true,
    repeat: switch (json['repeat']) {
      final Map<String, Object?> r => Repeat.fromJson(r),
      _ => null,
    },
    skipped: <int>{...?(json['skipped'] as List<Object?>?)?.cast<int>()},
    location: (json['location'] as String?) ?? '',
    notes: (json['notes'] as String?) ?? '',
    link: (json['link'] as String?) ?? '',
    reminder: Reminder.values.byName((json['reminder'] as String?) ?? 'none'),
  );
}

/// One time an event takes place.
class Occurrence {
  const Occurrence(this.event, this.start);

  final CalEvent event;
  final int start;

  int get end => start + event.duration;
  int get startDay => dayAt(start);

  /// The last day it touches.
  int get lastDay => dayAt(end > start ? end - 1 : start);

  bool get allDay => event.allDay;

  /// All-day and overnight events are drawn as bars across days.
  bool get spansDays => allDay || lastDay > startDay;

  bool covers(int day) => day >= startDay && day <= lastDay;

  /// Which occurrence of which event.
  String get key => '${event.id}@$startDay';

  @override
  bool operator ==(Object other) =>
      other is Occurrence &&
      identical(other.event, event) &&
      other.start == start;

  @override
  int get hashCode => Object.hash(event, start);
}

class CalendarInfo {
  const CalendarInfo({
    required this.id,
    required this.name,
    required this.color,
    this.visible = true,
  });

  final String id;
  final String name;

  /// An index into the colours of the app.
  final int color;
  final bool visible;

  CalendarInfo copyWith({String? name, int? color, bool? visible}) =>
      CalendarInfo(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        visible: visible ?? this.visible,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'color': color,
    if (!visible) 'visible': false,
  };

  static CalendarInfo fromJson(Map<String, Object?> json) => CalendarInfo(
    id: json['id']! as String,
    name: json['name']! as String,
    color: json['color']! as int,
    visible: json['visible'] != false,
  );
}
