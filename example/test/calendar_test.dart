import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/app.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/book.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/dates.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/event.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/layout.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/parser.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/model/seed.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/store/platform_io.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/ui/common.dart';
import 'package:liquid_glass_design_example/gallery/apps/calendar/ui/host.dart';

// A Wednesday.
DateTime clockNow() => DateTime(2027, 3, 17, 10, 40);
final int today = dayOf(2027, 3, 17);

int at(int day, int hour, [int minute = 0]) =>
    day * minutesPerDay + hour * 60 + minute;

CalEvent event(
  String id,
  int start,
  int end, {
  Repeat? repeat,
  bool allDay = false,
  String title = 'Event',
}) => CalEvent(
  id: id,
  title: title,
  calendarId: 'work',
  start: start,
  end: end,
  repeat: repeat,
  allDay: allDay,
);

List<int> starts(CalEvent e, int from, int to) =>
    startDays(e, from, to).toList();

void main() {
  group('dates', () {
    test('month ends and leap years', () {
      expect(addMonths(dayOf(2027, 1, 31), 1), dayOf(2027, 2, 28));
      expect(addMonths(dayOf(2028, 1, 31), 1), dayOf(2028, 2, 29));
      expect(addMonths(dayOf(2027, 12, 15), 1), dayOf(2028, 1, 15));
      expect(addMonths(dayOf(2028, 2, 29), 12), dayOf(2029, 2, 28));
      expect(isLeapYear(2000), isTrue);
      expect(isLeapYear(2100), isFalse);
      expect(daysInMonth(2028, 2), 29);
    });

    test('weeks start on Monday, Sunday or Saturday', () {
      expect(weekStart(today, DateTime.monday), dayOf(2027, 3, 15));
      expect(weekStart(today, DateTime.sunday), dayOf(2027, 3, 14));
      expect(weekStart(today, DateTime.saturday), dayOf(2027, 3, 13));
      expect(gridStart(today, DateTime.monday), dayOf(2027, 3, 1));
      expect(gridStart(today, DateTime.sunday), dayOf(2027, 2, 28));
      expect(isoWeek(dayOf(2027, 1, 1)), 53);
    });

    test('12 and 24 hour times', () {
      expect(clock(0, use24h: true), '00:00');
      expect(clock(0, use24h: false), '12:00 AM');
      expect(clock(12 * 60 + 5, use24h: false), '12:05 PM');
      expect(clock(13 * 60, use24h: false, compact: true), '1 PM');
    });

    test('daylight saving changes move nothing', () {
      final CalEvent e = event(
        'a',
        at(dayOf(2027, 3, 26), 9),
        at(dayOf(2027, 3, 26), 10),
        repeat: const Repeat(Frequency.daily),
      );
      final Book book = Book(calendars: const [], events: <CalEvent>[e]);
      for (final Occurrence o in book.between(
        dayOf(2027, 3, 27),
        dayOf(2027, 4, 2),
      )) {
        expect(o.start % minutesPerDay, 9 * 60);
        expect(o.end - o.start, 60);
      }
      for (int d = dayOf(2027, 1, 1); d < dayOf(2028, 1, 1); d++) {
        expect(dayOfTime(dateOf(d)), d);
      }
    });
  });

  group('repeats', () {
    final int jan31 = dayOf(2027, 1, 31);

    test('monthly skips months without the date', () {
      final CalEvent e = event(
        'm',
        at(jan31, 9),
        at(jan31, 10),
        repeat: const Repeat(Frequency.monthly),
      );
      expect(starts(e, jan31, dayOf(2027, 6, 1)), <int>[
        jan31,
        dayOf(2027, 3, 31),
        dayOf(2027, 5, 31),
      ]);
    });

    test('yearly on 29 February', () {
      final int leap = dayOf(2028, 2, 29);
      final CalEvent e = event(
        'y',
        at(leap, 0),
        at(leap + 1, 0),
        allDay: true,
        repeat: const Repeat(Frequency.yearly),
      );
      expect(starts(e, leap, dayOf(2033, 1, 1)), <int>[
        leap,
        dayOf(2032, 2, 29),
      ]);
    });

    test('weekly on chosen days, every other week, until a day', () {
      final int monday = dayOf(2027, 3, 15);
      final CalEvent e = event(
        'w',
        at(monday, 9),
        at(monday, 10),
        repeat: Repeat(
          Frequency.weekly,
          interval: 2,
          weekdays: const <int>{1, 5},
          until: monday + 18,
        ),
      );
      expect(starts(e, monday - 30, monday + 60), <int>[
        monday,
        monday + 4,
        monday + 14,
        monday + 18,
      ]);
    });

    test('an overnight occurrence reaches into the next window', () {
      final CalEvent e = event('n', at(today - 1, 23), at(today, 1));
      final Book book = Book(calendars: const [], events: <CalEvent>[e]);
      expect(book.on(today), hasLength(1));
    });

    final CalEvent daily = event(
      'd',
      at(today, 9),
      at(today, 10),
      repeat: const Repeat(Frequency.daily),
    );
    final Book book = Book(calendars: const [], events: <CalEvent>[daily]);
    final Occurrence second = book.on(today + 1).single;

    test('changing one leaves the series', () {
      final Book next = book.change(
        second,
        daily.copyWith(start: at(today + 1, 11), end: at(today + 1, 12)),
        Scope.one,
        newId: 'x',
      );
      expect(next.on(today).single.start, at(today, 9));
      expect(next.on(today + 1).single.event.id, 'x');
      expect(next.on(today + 1).single.event.repeat, isNull);
      expect(next.on(today + 2).single.start, at(today + 2, 9));
    });

    test('changing all moves the series by as much', () {
      final Book next = book.change(
        second,
        daily.copyWith(start: at(today + 1, 11), end: at(today + 1, 12)),
        Scope.all,
        newId: 'x',
      );
      expect(next.on(today).single.start, at(today, 11));
    });

    test('deleting one or all', () {
      expect(book.delete(second, Scope.one).on(today + 1), isEmpty);
      expect(book.delete(second, Scope.one).on(today + 2), hasLength(1));
      expect(book.delete(second, Scope.all).events, isEmpty);
    });
  });

  group('layout', () {
    Occurrence timed(String id, int from, int to) =>
        Occurrence(event(id, at(today, from), at(today, to)), at(today, from));

    test('overlapping events stand side by side', () {
      final List<Slot> slots = layoutDay(<Occurrence>[
        timed('a', 9, 12),
        timed('b', 10, 11),
        timed('c', 11, 12),
        timed('d', 14, 15),
      ]);
      Slot of(String id) =>
          slots.firstWhere((Slot s) => s.occurrence.event.id == id);
      expect((of('a').left, of('a').width), (0, 0.5));
      expect((of('b').left, of('b').width), (0.5, 0.5));
      expect((of('c').left, of('c').width), (0.5, 0.5));
      expect((of('d').left, of('d').width), (0, 1));
    });

    test('bars across a week take rows', () {
      final Occurrence long = Occurrence(
        event('l', at(today, 0), at(today + 3, 0), allDay: true),
        at(today, 0),
      );
      final List<Bar> bars = layoutWeek(<Occurrence>[
        timed('a', 9, 10),
        long,
      ], today);
      expect((bars[0].row, bars[0].first, bars[0].last), (0, 0, 2));
      expect(bars[1].row, 1);
    });
  });

  group('quick add', () {
    Quick read(String text) =>
        parseQuick(text, today: today, nowMinute: at(today, 10, 40));

    test('a day, a time and a place', () {
      final Quick q = read('Lunch with Sara tomorrow 1pm at Fig & Olive');
      expect(q.title, 'Lunch with Sara');
      expect(q.start, at(today + 1, 13));
      expect(q.end, at(today + 1, 14));
      expect(q.location, 'Fig & Olive');
      expect(q.allDay, isFalse);
    });

    test('ranges, lengths, repeats and calendars', () {
      final Quick range = read('Review friday 9-10:30am #work');
      expect(range.start, at(today + 2, 9));
      expect(range.end, at(today + 2, 10, 30));
      expect(range.calendar, 'work');
      final Quick long = read('Walk today 17:00 for 45 min');
      expect(long.end - long.start, 45);
      final Quick weekly = read('Yoga every Monday 8am');
      expect(weekly.repeat?.frequency, Frequency.weekly);
      expect(weekly.start, at(today + 5, 8));
      final Quick days = read('Trip 3-5 April');
      expect(days.allDay, isTrue);
      expect(days.end - days.start, 3 * minutesPerDay);
      expect(read('Call mum').understood, isFalse);
    });
  });

  group('controller and store', () {
    test('undo and redo', () {
      final CalendarController c = CalendarController(
        store: MemoryStore(),
        now: clockNow,
      );
      final int before = c.book.events.length;
      c.compose(title: 'Tea');
      c.save();
      expect(c.book.events.length, before + 1);
      c.undo();
      expect(c.book.events.length, before);
      c.redo();
      expect(c.book.events.length, before + 1);
      c.dispose();
    });

    test('what is saved comes back', () {
      final MemoryStore store = MemoryStore();
      final CalendarController c = CalendarController(
        store: store,
        now: clockNow,
      );
      c.compose(title: 'Tea', repeat: const Repeat(Frequency.weekly));
      c.save();
      c.toggleCalendar('work');
      c.settings(firstWeekday: DateTime.sunday, use24h: false);
      final CalendarController again = CalendarController(
        store: store,
        now: clockNow,
      );
      expect(again.encode(), c.encode());
      expect(again.firstWeekday, DateTime.sunday);
      expect(again.use24h, isFalse);
      expect(again.book.calendar('work').visible, isFalse);
      c.dispose();
      again.dispose();
    });

    test('broken data starts over', () {
      final CalendarController c = CalendarController(
        store: MemoryStore('{not json'),
        now: clockNow,
      );
      expect(c.book.events.length, demoBook(today).events.length);
      c.dispose();
    });

    test('the file store writes and reads', () {
      final Directory dir = Directory.systemTemp.createTempSync('calendar');
      addTearDown(() => dir.deleteSync(recursive: true));
      final String path = '${dir.path}/deep/calendar.json';
      expect(FileStore(path).read(), isNull);
      FileStore(path).write('hello');
      expect(FileStore(path).read(), 'hello');
      expect(FileStore(path).where, 'Saved on this device');
    });
  });

  test('the file store brings a calendar back', () {
    final Directory dir = Directory.systemTemp.createTempSync('calendar');
    addTearDown(() => dir.deleteSync(recursive: true));
    final String path = '${dir.path}/GlassCalendar/calendar.json';
    final CalendarController first = CalendarController(
      store: FileStore(path),
      now: clockNow,
    );
    first.compose(title: 'Kept');
    first.save();
    first.remember('kept');
    first.dispose();
    final CalendarController second = CalendarController(
      store: FileStore(path),
      now: clockNow,
    );
    expect(second.book.search('Kept', today).single.event.title, 'Kept');
    expect(second.recent, <String>['kept']);
    expect(second.store.where, 'Saved on this device');
    second.dispose();
  });

  test('text reads at 4.5:1 on the wallpaper tint', () {
    for (final bool dark in <bool>[false, true]) {
      // The colours of Style, which needs a widget to be asked.
      final Color page = Color(dark ? 0xFF101014 : 0xFFFDFDFE);
      final Color ink = Color(dark ? 0xFFF4F4F7 : 0xFF141417);
      final List<Color> texts = <Color>[
        ink,
        Color(dark ? 0xFFC0C0CA : 0xFF474750),
        Color(dark ? 0xFFA5A5B1 : 0xFF5B5B66),
        Color.lerp(const Color(0xFFD93A34), ink, dark ? 0.4 : 0.24)!,
      ];
      for (final (Color glow, double share) in tintGlows) {
        final Color under = Color.alphaBlend(
          glow.withValues(alpha: tintStrength(dark) * share),
          page,
        );
        for (final Color text in texts) {
          final double a = text.computeLuminance();
          final double b = under.computeLuminance();
          final double ratio =
              (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
          expect(ratio, greaterThanOrEqualTo(4.5), reason: '$dark $glow $text');
        }
      }
    }
  });

  Future<CalendarAppState> open(
    WidgetTester tester,
    Size size, {
    CalView view = CalView.week,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool still = false,
    EdgeInsets padding = EdgeInsets.zero,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(
      top: padding.top,
      bottom: padding.bottom,
    );
    tester.view.viewPadding = tester.view.padding;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: still,
          ),
          child: child!,
        ),
        home: CalendarApp(store: MemoryStore(), now: clockNow, view: view),
      ),
    );
    await settle(tester);
    return tester.state<CalendarAppState>(find.byType(CalendarApp));
  }

  Occurrence occurrence(CalendarAppState app, String title, [int? day]) => app
      .controller
      .book
      .on(day ?? today)
      .firstWhere((Occurrence o) => o.event.title == title);

  Finder card(Occurrence o) =>
      find.byKey(ValueKey<String>('${o.key}/${o.startDay}'));

  Future<void> drag(WidgetTester tester, Offset from, Offset by) async {
    final TestGesture g = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    for (int i = 1; i <= 8; i++) {
      await g.moveTo(from + by * (i / 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(tester);
  }

  Future<void> key(
    WidgetTester tester,
    LogicalKeyboardKey k, {
    bool command = false,
  }) async {
    if (command) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(k);
    if (command) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await settle(tester);
  }

  const Size mac = Size(1280, 800);
  const Size phone = Size(390, 844);

  testWidgets('dragging empty hours makes an event', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac, view: CalView.day);
    final Rect lunch = tester.getRect(card(occurrence(app, 'Lunch with Sara')));
    final double hour = lunch.height + 2;
    // Before the morning swim there is nothing: drag in the free hour at 8.
    final Offset from = Offset(lunch.center.dx, lunch.top - 5 * hour);
    await drag(tester, from, Offset(0, hour));
    final d = app.controller.draft;
    expect(d, isNotNull);
    expect(d!.event.start % 15, 0);
    expect(d.event.end - d.event.start, 60);
    app.controller.updateDraft(d.event.copyWith(title: 'Breakfast'));
    await key(tester, LogicalKeyboardKey.enter, command: true);
    expect(
      app.controller.book.on(today).map((o) => o.event.title),
      contains('Breakfast'),
    );
    await done(tester);
  });

  testWidgets('moving and resizing snap to quarters, and undo', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac, view: CalView.day);
    Occurrence o = occurrence(app, 'Lunch with Sara');
    Rect r = tester.getRect(card(o));
    final double hour = r.height + 2;
    await drag(tester, r.center, Offset(0, hour));
    o = occurrence(app, 'Lunch with Sara');
    expect(o.start, at(today, 14));
    expect(o.end, at(today, 15));
    r = tester.getRect(card(o));
    await drag(tester, Offset(r.center.dx, r.bottom - 2), Offset(0, hour / 2));
    o = occurrence(app, 'Lunch with Sara');
    expect((o.start, o.end), (at(today, 14), at(today, 15, 30)));
    await key(tester, LogicalKeyboardKey.keyZ, command: true);
    await key(tester, LogicalKeyboardKey.keyZ, command: true);
    expect(occurrence(app, 'Lunch with Sara').start, at(today, 13));
    await done(tester);
  });

  testWidgets('edit in the inspector, then delete by key', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac);
    await tester.tap(card(occurrence(app, 'Lunch with Sara')));
    await settle(tester);
    expect(app.host.detail, isNotNull);
    await tester.tap(find.text('Edit'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Late lunch');
    await tester.tap(find.text('Save'));
    await settle(tester);
    final Occurrence o = occurrence(app, 'Late lunch');
    app.controller.select(o.key);
    await key(tester, LogicalKeyboardKey.delete);
    expect(app.controller.book.event(o.event.id), isNull);
    expect(find.textContaining('Deleted'), findsOneWidget);
    await done(tester);
  });

  testWidgets('deleting a repeating event asks which', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac);
    final Occurrence o = occurrence(app, 'Stand-up');
    app.controller.select(o.key);
    await key(tester, LogicalKeyboardKey.delete);
    await tester.tap(find.text('This event only'));
    await settle(tester);
    expect(app.controller.book.occurrence(o.key), isNull);
    expect(app.controller.book.event(o.event.id), isNotNull);
    await done(tester);
  });

  testWidgets('search, calendars and keys', (WidgetTester tester) async {
    final CalendarAppState app = await open(tester, mac);
    await key(tester, LogicalKeyboardKey.keyF, command: true);
    await tester.enterText(find.byType(EditableText).first, 'lunch');
    await settle(tester);
    expect(find.text('Team lunch'), findsWidgets);
    // Once empties the field, twice closes the search.
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.escape);
    expect(app.host.searching, isFalse);

    expect(find.text('Lunch with Sara'), findsOneWidget);
    await tester.tap(find.text('Personal'));
    await settle(tester);
    expect(find.text('Lunch with Sara'), findsNothing);
    await tester.tap(find.text('Personal'));
    await settle(tester);

    for (final (LogicalKeyboardKey k, CalView v)
        in <(LogicalKeyboardKey, CalView)>[
          (LogicalKeyboardKey.keyM, CalView.month),
          (LogicalKeyboardKey.keyY, CalView.year),
          (LogicalKeyboardKey.keyD, CalView.day),
          (LogicalKeyboardKey.keyW, CalView.week),
        ]) {
      await key(tester, k);
      expect(app.controller.view, v);
    }
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(app.controller.focus, today + 7);
    await key(tester, LogicalKeyboardKey.keyT);
    expect(app.controller.focus, today);
    await key(tester, LogicalKeyboardKey.keyN, command: true);
    expect(app.controller.draft, isNotNull);
    await key(tester, LogicalKeyboardKey.escape);
    expect(app.controller.draft, isNull);
    await done(tester);
  });

  testWidgets('an empty search suggests, and remembers', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac);
    await key(tester, LogicalKeyboardKey.keyF, command: true);
    expect(find.text('Suggestions'), findsOneWidget);
    expect(find.text('Recent'), findsNothing);
    await tester.enterText(find.byType(EditableText).first, 'team');
    await settle(tester);
    await tester.tap(find.text('Team lunch').last);
    await settle(tester);
    expect(app.controller.recent, <String>['team']);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.keyF, command: true);
    expect(find.text('Recent'), findsOneWidget);
    await done(tester);
  });

  testWidgets('the year fits a window, or shows that it scrolls', (
    WidgetTester tester,
  ) async {
    await open(tester, mac, view: CalView.year);
    expect(
      tester
          .getRect(find.bySemanticsLabel(RegExp(r', 31 December 2027')))
          .bottom,
      lessThan(mac.height),
    );
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
      isFalse,
    );
    await done(tester);
    await open(tester, const Size(1000, 520), view: CalView.year);
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
      isTrue,
    );
    await done(tester);
  });

  testWidgets('a narrow window keeps the views in a menu', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, const Size(1000, 700));
    expect(find.text('Month'), findsNothing);
    await tester.tap(find.text('Week'));
    await settle(tester);
    await tester.tap(find.text('Month'));
    await settle(tester);
    expect(app.controller.view, CalView.month);
    await done(tester);
  });

  testWidgets('the sheet is as tall as the facts of an event', (
    WidgetTester tester,
  ) async {
    await open(tester, phone);
    await tester.tap(find.text('Lunch with Sara').first);
    await settle(tester);
    final double gap = phone.height - tester.getRect(find.text('Edit')).bottom;
    expect(gap, inInclusiveRange(12, 60));
    await done(tester);
  });

  testWidgets('what can be pressed takes Enter and Space', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac);
    bool shown() => app.controller.book.calendar('home').visible;
    Focus.of(tester.element(find.text('Personal'))).requestFocus();
    await settle(tester);
    await key(tester, LogicalKeyboardKey.space);
    expect(shown(), isFalse);
    await key(tester, LogicalKeyboardKey.enter);
    expect(shown(), isTrue);
    await done(tester);
  });

  testWidgets('the phone: tabs, an event and quick add', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(
      tester,
      phone,
      padding: const EdgeInsets.only(top: 47, bottom: 34),
    );
    expect(find.text('Today'), findsWidgets);
    await tester.tap(find.text('Lunch with Sara').first);
    await settle(tester);
    expect(app.host.detail, isNotNull);
    await tester.tap(find.text('Edit'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Brunch');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(occurrence(app, 'Brunch'), isNotNull);

    app.host.setTab(PhoneTab.agenda);
    await settle(tester);
    expect(find.text('Brunch'), findsWidgets);
    app.host.quickAdd();
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Tea tomorrow 4pm');
    await settle(tester);
    await tester.tap(find.text('Add event'));
    await settle(tester);
    expect(occurrence(app, 'Tea', today + 1).start, at(today + 1, 16));
    await done(tester);
  });

  for (final Size size in <Size>[
    const Size(360, 700),
    phone,
    const Size(430, 932),
    const Size(780, 1000),
    const Size(1000, 700),
    mac,
  ]) {
    testWidgets('no overflow at $size, also with large dark text', (
      WidgetTester tester,
    ) async {
      for (final (double scale, Brightness b) in <(double, Brightness)>[
        (1, Brightness.light),
        (1.6, Brightness.dark),
      ]) {
        final CalendarAppState app = await open(
          tester,
          size,
          textScale: scale,
          brightness: b,
        );
        for (final CalView v in CalView.values) {
          app.host.zoom(today, v);
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$v $scale');
        }
        app.host.compose();
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'editor $scale');
        await done(tester);
      }
    });
  }

  testWidgets('reduced motion changes views at once', (
    WidgetTester tester,
  ) async {
    final CalendarAppState app = await open(tester, mac, still: true);
    app.host.zoom(today, CalView.month);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(app.controller.view, CalView.month);
    expect(tester.takeException(), isNull);
    await done(tester);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

// Takes the app down and lets its timers run out.
Future<void> done(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}
