/// A first week to look at, laid out around today. Every name in it is invented.
library;

import 'book.dart';
import 'dates.dart';
import 'event.dart';

Book demoBook(int today) {
  const List<CalendarInfo> calendars = <CalendarInfo>[
    CalendarInfo(id: 'work', name: 'Work', color: 0),
    CalendarInfo(id: 'home', name: 'Personal', color: 1),
    CalendarInfo(id: 'family', name: 'Family', color: 3),
    CalendarInfo(id: 'health', name: 'Health', color: 2),
    CalendarInfo(id: 'travel', name: 'Travel', color: 4),
    CalendarInfo(id: 'birthdays', name: 'Birthdays', color: 5),
  ];
  final int monday = weekStart(today, DateTime.monday);
  int n = 0;
  final List<CalEvent> events = <CalEvent>[];

  void timed(
    String title,
    String calendar,
    int day,
    int from,
    int to, {
    Repeat? repeat,
    String location = '',
    String notes = '',
    String link = '',
    Reminder reminder = Reminder.none,
  }) {
    final int base = day * minutesPerDay;
    events.add(
      CalEvent(
        id: 'seed${n++}',
        title: title,
        calendarId: calendar,
        start: base + (from ~/ 100) * 60 + from % 100,
        end: base + (to ~/ 100) * 60 + to % 100,
        repeat: repeat,
        location: location,
        notes: notes,
        link: link,
        reminder: reminder,
      ),
    );
  }

  void days(
    String title,
    String calendar,
    int first,
    int count, {
    Repeat? repeat,
    String location = '',
    String notes = '',
  }) {
    events.add(
      CalEvent(
        id: 'seed${n++}',
        title: title,
        calendarId: calendar,
        start: first * minutesPerDay,
        end: (first + count) * minutesPerDay,
        allDay: true,
        repeat: repeat,
        location: location,
        notes: notes,
      ),
    );
  }

  // The rhythm of every week.
  timed(
    'Stand-up',
    'work',
    monday - 28,
    915,
    930,
    repeat: const Repeat(Frequency.weekly, weekdays: <int>{1, 2, 3, 4, 5}),
    location: 'Studio',
    reminder: Reminder.five,
  );
  timed(
    'Design review',
    'work',
    monday - 20,
    1400,
    1500,
    repeat: const Repeat(Frequency.weekly, weekdays: <int>{2}),
    location: 'Room Juniper',
    notes: 'Bring the latest prototypes.',
    reminder: Reminder.fifteen,
  );
  timed(
    'Morning swim',
    'health',
    monday - 28,
    700,
    800,
    repeat: const Repeat(Frequency.weekly, weekdays: <int>{1, 3, 5}),
    location: 'Harbour Baths',
  );
  timed(
    'Piano lesson',
    'family',
    monday - 18,
    1730,
    1830,
    repeat: const Repeat(Frequency.weekly, weekdays: <int>{4}),
    location: 'Mr Okafor',
  );
  timed(
    'Team lunch',
    'work',
    monday - 24,
    1230,
    1330,
    repeat: const Repeat(Frequency.weekly, interval: 2, weekdays: <int>{5}),
    location: 'Fig & Olive',
  );

  // This week.
  timed(
    'Roadmap workshop',
    'work',
    monday,
    1030,
    1230,
    location: 'Room Juniper',
    link: 'https://meet.example.com/roadmap',
  );
  timed('Dinner with Noor', 'home', monday, 1930, 2130, location: 'Basil Yard');
  timed('Prototype build', 'work', monday + 1, 1000, 1200);
  timed('Call with Mira', 'work', monday + 1, 1130, 1215);
  timed('Dentist', 'health', monday + 1, 1630, 1715, location: 'Dr Halvorsen');
  timed('Focus time', 'work', monday + 2, 1000, 1230, notes: 'No meetings.');
  timed(
    'Lunch with Sara',
    'home',
    monday + 2,
    1300,
    1400,
    location: 'Fig & Olive',
    reminder: Reminder.hour,
  );
  timed('User interviews', 'work', monday + 2, 1430, 1700);
  timed('Budget check', 'work', monday + 2, 1500, 1600);
  timed('Pottery evening', 'home', monday + 2, 1900, 2100);
  timed('Quarterly planning', 'work', monday + 3, 930, 1200);
  timed('Coffee with Jun', 'home', monday + 3, 1500, 1545);
  timed('Release party', 'work', monday + 4, 1700, 1900, location: 'Rooftop');
  timed('Farmers market', 'family', monday + 5, 930, 1100);
  timed('Bike ride', 'health', monday + 5, 1400, 1700, location: 'North Trail');
  timed('Brunch at home', 'family', monday + 6, 1100, 1300);
  days('Conference: Northlight', 'travel', monday + 3, 2, location: 'Aarhus');

  // Around it.
  days('Lake cabin', 'travel', monday + 11, 3, location: 'Lake Orrin');
  days('Kian is away', 'family', monday - 5, 4);
  days('Spring break', 'family', monday + 21, 7);
  days(
    "Leo's birthday",
    'birthdays',
    today + 2,
    1,
    repeat: const Repeat(Frequency.yearly),
  );
  days(
    "Amara's birthday",
    'birthdays',
    monday + 16,
    1,
    repeat: const Repeat(Frequency.yearly),
  );
  days(
    "Theo's birthday",
    'birthdays',
    monday - 9,
    1,
    repeat: const Repeat(Frequency.yearly),
  );
  timed(
    'Rent',
    'home',
    addMonths(monthStart(today), -3),
    900,
    930,
    repeat: const Repeat(Frequency.monthly),
  );
  timed('Car service', 'home', monday + 8, 800, 900, location: 'Gearhouse');
  timed('Parent evening', 'family', monday + 9, 1800, 1930);
  timed('Flight to Porto', 'travel', monday + 24, 655, 1010);
  timed('Eye test', 'health', monday - 6, 1100, 1130);
  timed('Book club', 'home', monday - 4, 1930, 2100);
  timed('Offsite', 'work', monday + 15, 900, 1700, location: 'Old Mill');
  timed('Concert', 'home', monday + 19, 2000, 2230, location: 'Larkin Hall');

  return Book(calendars: calendars, events: events);
}
