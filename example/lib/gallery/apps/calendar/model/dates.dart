/// Calendar dates and wall-clock times as plain numbers, with no time zones.
///
/// A day is the count of days since 1 January 1970, a moment the count of minutes since its
/// midnight. An event at 9:00 stays at 9:00 across a daylight-saving change, and a day is
/// always 1440 minutes. Only "now" comes from the device, as its wall clock.
library;

const int minutesPerDay = 1440;

/// The day of a date. Months and days out of range roll over, as with [DateTime].
int dayOf(int year, [int month = 1, int day = 1]) =>
    DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;

/// The date of [day], at midnight UTC: read its fields only.
DateTime dateOf(int day) =>
    DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true);

/// The day of the wall-clock fields of [time].
int dayOfTime(DateTime time) => dayOf(time.year, time.month, time.day);

/// The moment of the wall-clock fields of [time].
int minuteOfTime(DateTime time) =>
    dayOfTime(time) * minutesPerDay + time.hour * 60 + time.minute;

/// The wall-clock fields of [minute].
DateTime timeOf(int minute) =>
    DateTime.fromMillisecondsSinceEpoch(minute * 60000, isUtc: true);

/// The day that [minute] lies in.
int dayAt(int minute) => (minute / minutesPerDay).floor();

/// 1 for Monday to 7 for Sunday.
int weekdayOf(int day) => dateOf(day).weekday;

bool isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// The same day [months] later, or the last day of that month when it is shorter.
int addMonths(int day, int months) {
  final DateTime d = dateOf(day);
  final DateTime first = DateTime.utc(d.year, d.month + months);
  final int last = daysInMonth(first.year, first.month);
  return dayOf(first.year, first.month, d.day < last ? d.day : last);
}

/// The first day of the week of [day], for weeks that start on [firstWeekday].
int weekStart(int day, int firstWeekday) =>
    day - (weekdayOf(day) - firstWeekday + 7) % 7;

/// The first of the month of [day].
int monthStart(int day) {
  final DateTime d = dateOf(day);
  return dayOf(d.year, d.month);
}

/// The first day of the six weeks a month grid shows.
int gridStart(int day, int firstWeekday) =>
    weekStart(monthStart(day), firstWeekday);

/// Months since year 0, to count pages.
int monthIndex(int day) {
  final DateTime d = dateOf(day);
  return d.year * 12 + d.month - 1;
}

/// The ISO 8601 week number of [day].
int isoWeek(int day) {
  final int thursday = day - weekdayOf(day) + 4;
  return (thursday - dayOf(dateOf(thursday).year)) ~/ 7 + 1;
}

const List<String> monthNames = <String>[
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
];

const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String monthName(int day) => monthNames[dateOf(day).month - 1];

String shortMonth(int day) => monthName(day).substring(0, 3);

String weekdayName(int day) => weekdayNames[weekdayOf(day) - 1];

String shortWeekday(int day) => weekdayName(day).substring(0, 3);

/// "Wednesday, 17 March", with the year when it is not [thisYear].
String longDate(int day, [int? thisYear]) {
  final DateTime d = dateOf(day);
  final String year = thisYear == null || thisYear == d.year
      ? ''
      : ' ${d.year}';
  return '${weekdayName(day)}, ${d.day} ${monthName(day)}$year';
}

/// "Wed 17 Mar".
String shortDate(int day) =>
    '${shortWeekday(day)} ${dateOf(day).day} ${shortMonth(day)}';

/// A time of day, [minute] counted from any midnight.
String clock(int minute, {required bool use24h, bool compact = false}) {
  final int m = minute % minutesPerDay;
  final int h = m ~/ 60;
  final String min = (m % 60).toString().padLeft(2, '0');
  if (use24h) return '${h.toString().padLeft(2, '0')}:$min';
  final int twelve = h % 12 == 0 ? 12 : h % 12;
  final String half = h < 12 ? 'AM' : 'PM';
  if (compact && min == '00') return '$twelve $half';
  return '$twelve:$min $half';
}
