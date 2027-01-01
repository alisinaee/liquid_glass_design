/// An invented city, drawn by code: its streets, water, parks and houses, and a painter that
/// shows it through a camera.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../design/tokens.dart' show textFamily;

/// The streets that run down and across, in the units of the city.
final List<double> streetsX = _streets(11, 1600);
final List<double> streetsY = _streets(23, 1800);

const Size citySize = Size(1600, 1800);

List<double> _streets(int seed, double length) {
  final math.Random r = math.Random(seed);
  final List<double> at = <double>[60];
  while (at.last < length - 190) {
    at.add(at.last + 90 + r.nextInt(60));
  }
  return at;
}

/// Where street [i] and street [j] cross.
Offset crossing(int i, int j) => Offset(streetsX[i], streetsY[j]);

/// A place to go to.
@immutable
class Place {
  const Place(this.name, this.kind, this.icon, this.i, this.j, this.note);

  final String name;
  final String kind;
  final IconData icon;

  /// The crossing it is at.
  final int i;
  final int j;
  final String note;

  Offset get at => crossing(i, j);
}

const List<Place> places = <Place>[
  Place(
    'Fern and Kettle',
    'Café',
    Icons.local_cafe_rounded,
    8,
    5,
    'Quiet corner tables, open until 18:00.',
  ),
  Place(
    'Lantern Library',
    'Library',
    Icons.local_library_rounded,
    3,
    4,
    'Three floors of reading rooms.',
  ),
  Place(
    'North Quay Park',
    'Park',
    Icons.park_rounded,
    9,
    2,
    'Lawns and a path along the water.',
  ),
  Place(
    'Copper Spoon',
    'Restaurant',
    Icons.restaurant_rounded,
    2,
    10,
    'Soup and fresh bread at lunch.',
  ),
  Place(
    'Tidewater Museum',
    'Museum',
    Icons.museum_rounded,
    9,
    11,
    'Boats, charts and old lamps.',
  ),
  Place(
    'Juniper Market',
    'Market',
    Icons.storefront_rounded,
    5,
    12,
    'Stalls every morning.',
  ),
];

/// Where "you" are.
const (int, int) home = (5, 8);

/// The way from home to [place], along the streets.
List<Offset> routeTo(Place place) {
  final (int i, int j) = home;
  final int mi = (i + place.i) ~/ 2;
  final int mj = (j + place.j) ~/ 2;
  return <Offset>[
    crossing(i, j),
    crossing(mi, j),
    crossing(mi, mj),
    crossing(place.i, mj),
    place.at,
  ];
}

/// Length in metres, one unit being a metre and a half.
double metres(List<Offset> route) {
  double sum = 0;
  for (int i = 1; i < route.length; i++) {
    sum += (route[i] - route[i - 1]).distance;
  }
  return sum * 1.5;
}

const List<String> _across = <String>[
  'Alder Way',
  'Bell Street',
  'Cinder Lane',
  'Dovetail Road',
  'Elm Walk',
  'Foundry Street',
  'Glasshouse Avenue',
];

/// The colours of the map, by day or by night.
@immutable
class MapStyle {
  const MapStyle({
    required this.light,
    required this.land,
    required this.block,
    required this.street,
    required this.avenue,
    required this.edge,
    required this.water,
    required this.park,
    required this.label,
  });

  static const MapStyle night = MapStyle(
    light: false,
    land: Color(0xFF141821),
    block: Color(0xFF222938),
    street: Color(0xFF4A5468),
    avenue: Color(0xFFC99A3F),
    edge: Color(0xFF0E1118),
    water: Color(0xFF1B4E86),
    park: Color(0xFF1D5B43),
    label: Color(0xFFD5D9E2),
  );

  static const MapStyle day = MapStyle(
    light: true,
    land: Color(0xFFEDEAE2),
    block: Color(0xFFDDD8CD),
    street: Color(0xFFFFFFFF),
    avenue: Color(0xFFF6C453),
    edge: Color(0xFFC9C3B6),
    water: Color(0xFF8CC4F2),
    park: Color(0xFFADDCA4),
    label: Color(0xFF3B3F48),
  );

  final bool light;
  final Color land;
  final Color block;
  final Color street;
  final Color avenue;
  final Color edge;
  final Color water;
  final Color park;
  final Color label;
}

// The streets go on past the edges, so that no view has an end in it.
List<double> _beyond(List<double> streets) => <double>[
  for (int k = 7; k > 0; k--) streets.first - k * 120,
  ...streets,
  for (int k = 1; k < 9; k++) streets.last + k * 120,
];

final Map<bool, ui.Picture> _pictures = <bool, ui.Picture>{};

// All of the city once, as vectors: it is only moved and scaled afterwards.
ui.Picture _city(MapStyle s) => _pictures.putIfAbsent(s.light, () {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final math.Random r = math.Random(5);
  final double w = citySize.width;
  final double h = citySize.height;
  final List<double> xs = _beyond(streetsX);
  final List<double> ys = _beyond(streetsY);
  canvas.drawRect(
    const Rect.fromLTWH(-900, -900, 3400, 3600),
    Paint()..color = s.land,
  );
  // One path for all houses and one for all parks: one draw each, however many.
  final Path houses = Path();
  final Path parks = Path();
  for (int i = 0; i + 1 < xs.length; i++) {
    for (int j = 0; j + 1 < ys.length; j++) {
      final Rect cell = Rect.fromLTRB(
        xs[i],
        ys[j],
        xs[i + 1],
        ys[j + 1],
      ).deflate(13);
      if (r.nextInt(9) == 0) {
        parks.addRRect(
          RRect.fromRectAndRadius(cell, const Radius.circular(14)),
        );
        continue;
      }
      // Two or four houses to a block.
      final double cx = cell.left + cell.width * (0.35 + r.nextDouble() * 0.3);
      final double cy = cell.top + cell.height * (0.35 + r.nextDouble() * 0.3);
      for (final Rect house in <Rect>[
        Rect.fromLTRB(cell.left, cell.top, cx - 3, cy - 3),
        Rect.fromLTRB(cx + 3, cell.top, cell.right, cy - 3),
        Rect.fromLTRB(cell.left, cy + 3, cx - 3, cell.bottom),
        Rect.fromLTRB(cx + 3, cy + 3, cell.right, cell.bottom),
      ]) {
        houses.addRect(house);
      }
    }
  }
  canvas
    ..drawPath(houses, Paint()..color = s.block)
    ..drawPath(parks, Paint()..color = s.park);
  final Path river = Path()
    ..moveTo(-900, h * 0.62)
    ..cubicTo(w * 0.2, h * 0.5, w * 0.35, h * 0.72, w * 0.62, h * 0.5)
    ..cubicTo(w * 0.85, h * 0.32, w * 0.7, h * 0.12, w + 900, -100);
  canvas.drawPath(
    river,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 110
      ..color = s.water,
  );
  Paint line(Color c, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = c;
  final Path small = Path();
  final Path big = Path();
  // The avenues are counted from the first street of the middle, which is the seventh.
  for (int i = 0; i < xs.length; i++) {
    ((i - 7) % 4 == 1 ? big : small)
      ..moveTo(xs[i], -900)
      ..lineTo(xs[i], h + 1000);
  }
  for (int j = 0; j < ys.length; j++) {
    ((j - 7) % 5 == 3 ? big : small)
      ..moveTo(-900, ys[j])
      ..lineTo(w + 1000, ys[j]);
  }
  big
    ..moveTo(-900, -h * 0.05)
    ..quadraticBezierTo(w * 0.35, h * 0.5, w + 1000, h * 1.35);
  canvas
    ..drawPath(small, line(s.edge, 15))
    ..drawPath(big, line(s.edge, 26))
    ..drawPath(small, line(s.street, 10))
    ..drawPath(big, line(s.avenue, 19));
  return recorder.endRecording();
});

/// Where the map is looked at from.
@immutable
class Camera {
  const Camera(this.center, this.scale);

  final Offset center;
  final double scale;

  Offset toScreen(Offset world, Size size) =>
      (world - center) * scale + size.center(Offset.zero);

  Offset toWorld(Offset screen, Size size) =>
      (screen - size.center(Offset.zero)) / scale + center;
}

final Map<(String, bool), TextPainter> _labels =
    <(String, bool), TextPainter>{};

TextPainter _label(String text, MapStyle s) => _labels.putIfAbsent(
  (text, s.light),
  () => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: textFamily,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: s.label,
        shadows: <Shadow>[Shadow(color: s.land, blurRadius: 3)],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout(),
);

/// Paints the city, the names of its streets and places, and a route as far as [drawn].
class CityPainter extends CustomPainter {
  CityPainter({
    required this.camera,
    required this.style,
    this.route,
    this.drawn,
    this.selected,
    this.labels = true,
  }) : super(repaint: Listenable.merge(<Listenable?>[camera, drawn]));

  final ValueListenable<Camera> camera;
  final MapStyle style;
  final List<Offset>? route;

  /// How much of the route is there, from 0 to 1.
  final ValueListenable<double>? drawn;
  final Place? selected;
  final bool labels;

  @override
  void paint(Canvas canvas, Size size) {
    final Camera c = camera.value;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(c.scale)
      ..translate(-c.center.dx, -c.center.dy)
      ..drawPicture(_city(style));
    final List<Offset>? way = route;
    if (way != null) {
      final Path path = Path()..addPolygon(way, false);
      final double share = (drawn?.value ?? 1).clamp(0.0, 1.0);
      for (final ui.PathMetric m in path.computeMetrics()) {
        final Path part = m.extractPath(0, m.length * share);
        for (final (Color colour, double width) in const <(Color, double)>[
          (Color(0xFFFFFFFF), 11),
          (Color(0xFF1277FF), 7),
        ]) {
          canvas.drawPath(
            part,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width / c.scale
              ..strokeJoin = StrokeJoin.round
              ..strokeCap = StrokeCap.round
              ..color = colour,
          );
        }
      }
    }
    canvas.restore();
    final Rect screen = (Offset.zero & size).inflate(60);
    if (labels) {
      for (int j = 1; j < streetsY.length; j += 2) {
        final TextPainter name = _label(
          _across[j ~/ 2 % _across.length],
          style,
        );
        for (double x = 150; x < citySize.width; x += 460) {
          final Offset at = c.toScreen(Offset(x, streetsY[j]), size);
          if (screen.contains(at)) {
            name.paint(canvas, at - name.size.center(Offset.zero));
          }
        }
      }
      for (final Place p in places) {
        final Offset at = c.toScreen(p.at, size);
        if (!screen.contains(at)) continue;
        final bool on = p == selected;
        final double radius = on ? 13 : 8;
        canvas
          ..drawCircle(at, radius + 2, Paint()..color = const Color(0xFFFFFFFF))
          ..drawCircle(
            at,
            radius,
            Paint()..color = Color(on ? 0xFFD81B60 : 0xFF7B38C9),
          );
        final TextPainter name = _label(p.name, style);
        name.paint(canvas, at + Offset(-name.width / 2, radius + 4));
      }
    }
    final Offset me = c.toScreen(crossing(home.$1, home.$2), size);
    canvas
      ..drawCircle(me, 20, Paint()..color = const Color(0x401277FF))
      ..drawCircle(me, 9, Paint()..color = const Color(0xFFFFFFFF))
      ..drawCircle(me, 6, Paint()..color = const Color(0xFF1277FF));
  }

  @override
  bool shouldRepaint(CityPainter old) =>
      old.style != style || old.route != route || old.selected != selected;
}
