/// The calendar as an entry of the example apps, with the picture of its card.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../pages/examples.dart' show ExampleApp;
import 'app.dart';

Widget _calendar(BuildContext context) => const CalendarApp();
CustomPainter _calendarPreview(ValueListenable<double> time) =>
    CalendarPreview(time);

const ExampleApp calendarExample = ExampleApp(
  'calendar',
  'Calendar',
  'A calendar to live in: drag, draw and search your week.',
  Icons.calendar_month_rounded,
  'grid',
  about:
      'A whole calendar with a layout for a Mac and one for an iPhone. Draw an '
      'event on the week, drag it, pull its lower edge, or type "Lunch with '
      'Sara tomorrow 1pm". Repeats, several calendars, search and undo work, and '
      'it is kept between visits. The names in it are invented.',
  build: _calendar,
  preview: _calendarPreview,
  uses: <String>['surface', 'merge', 'tab-bar', 'scene', 'springs'],
  wide: true,
  code: '''
// The calendar is what the glass sees; the bars float over it.
GlassScene(
  background: Timeline(controller: calendar, days: 7, topInset: 60),
  child: Stack(children: [
    Positioned(left: 8, top: 8, bottom: 8, width: 228,
        child: GlassSurface(borderRadius: 20, child: sidebar)),
    Positioned(right: 12, top: 10, child: toolbar),
  ]),
)''',
);

/// Blocks of a week that breathe, in the colours of the calendars.
class CalendarPreview extends CustomPainter {
  CalendarPreview(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  static const List<Color> _colors = <Color>[
    Color(0xFF0A84FF),
    Color(0xFFA259E6),
    Color(0xFF27AE60),
    Color(0xFFF5822A),
    Color(0xFF0FA8A0),
    Color(0xFFF0468A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF111116),
    );
    final double col = size.width / 7;
    final double hour = size.height / 9;
    final Paint line = Paint()..color = const Color(0x14FFFFFF);
    for (int h = 1; h < 9; h++) {
      canvas.drawRect(Rect.fromLTWH(0, h * hour, size.width, 1), line);
    }
    final math.Random random = math.Random(7);
    for (int day = 0; day < 7; day++) {
      canvas.drawRect(Rect.fromLTWH(day * col, 0, 1, size.height), line);
      double y = hour * (0.4 + random.nextDouble());
      while (y < size.height - hour) {
        final double tall = hour * (0.8 + random.nextInt(3) * 0.6);
        final Color color = _colors[random.nextInt(_colors.length)];
        final double sway =
            math.sin(time.value * 0.5 + day * 1.3 + y / hour) * hour * 0.14;
        final RRect card = RRect.fromRectAndRadius(
          Rect.fromLTWH(day * col + 3, y + sway, col - 6, tall),
          const Radius.circular(8),
        );
        canvas
          ..drawRRect(card, Paint()..color = color.withValues(alpha: 0.42))
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(card.left, card.top, 3.5, tall),
              const Radius.circular(2),
            ),
            Paint()..color = color,
          );
        y += tall + hour * (0.3 + random.nextDouble() * 1.4);
      }
    }
    final double now = size.height * 0.46;
    canvas
      ..drawRect(
        Rect.fromLTWH(0, now, size.width, 1.5),
        Paint()..color = const Color(0xFFE5484D),
      )
      ..drawCircle(
        Offset(col * 2, now),
        4,
        Paint()..color = const Color(0xFFE5484D),
      );
  }

  @override
  bool shouldRepaint(CalendarPreview old) => old.time != time;
}
