/// The covers of the music player: abstract pictures drawn by code, that move while it plays.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// An invented record.
class Album {
  const Album(this.title, this.artist, this.style, this.colors, this.tracks);

  final String title;
  final String artist;

  /// Which of the drawings it has.
  final int style;

  /// The ground and three colours on it.
  final List<Color> colors;

  /// Titles and seconds.
  final List<(String, int)> tracks;
}

const List<Album> albums = <Album>[
  Album(
    'Paper Lanterns',
    'Low Tide Society',
    0,
    <Color>[
      Color(0xFF1B1035),
      Color(0xFFFF6B4A),
      Color(0xFFFFC65C),
      Color(0xFF8E5CF7),
    ],
    <(String, int)>[
      ('Harbour Lights', 214),
      ('Slow Ferry', 187),
      ('Salt Window', 243),
    ],
  ),
  Album(
    'Glass Orchard',
    'Kite Weather',
    1,
    <Color>[
      Color(0xFF04231F),
      Color(0xFF2EE6A6),
      Color(0xFF1C8CFF),
      Color(0xFFD9F99D),
    ],
    <(String, int)>[('Green Static', 198), ('Orchard Run', 226)],
  ),
  Album(
    'Northern Hours',
    'Second Meridian',
    2,
    <Color>[
      Color(0xFF071A3D),
      Color(0xFF38BDF8),
      Color(0xFFF472B6),
      Color(0xFFE2E8F0),
    ],
    <(String, int)>[('Blue Interval', 251), ('Quiet Signal', 205)],
  ),
  Album(
    'Copper Fields',
    'The Slow Satellites',
    3,
    <Color>[
      Color(0xFF2A0F0A),
      Color(0xFFF59E0B),
      Color(0xFFEF4444),
      Color(0xFFFDE68A),
    ],
    <(String, int)>[('Dust and Brass', 233), ('Long Evening', 262)],
  ),
];

/// One title of one record.
@immutable
class Track {
  const Track(this.album, this.title, this.seconds);

  final Album album;
  final String title;
  final int seconds;
}

final List<Track> tracks = <Track>[
  for (final Album a in albums)
    for (final (String title, int seconds) in a.tracks)
      Track(a, title, seconds),
];

/// Draws the cover of [album] at the moment [phase], in seconds. [opacity] fades all of it
/// without a layer of its own.
class AlbumPainter extends CustomPainter {
  AlbumPainter(this.album, {this.phase, this.opacity = 1, this.dim = 0})
    : super(repaint: phase);

  final Album album;
  final ValueListenable<double>? phase;
  final double opacity;

  /// How far it is darkened, so that it can lie under text.
  final double dim;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = phase?.value ?? 0;
    final double w = size.width;
    final double h = size.height;
    final double u = size.shortestSide;
    Color c(int i) => Color.lerp(
      album.colors[i],
      album.colors[0],
      dim,
    )!.withValues(alpha: opacity);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = c(0));
    final Paint p = Paint();
    switch (album.style) {
      case 0:
        // Lanterns: discs that circle one another.
        for (int i = 0; i < 3; i++) {
          final double a = t * (0.5 + i * 0.17) + i * 2.1;
          canvas.drawCircle(
            Offset(
              w / 2 + math.cos(a) * u * 0.2,
              h / 2 + math.sin(a) * u * 0.2,
            ),
            u * (0.34 - i * 0.08),
            p..color = c(i + 1),
          );
        }
      case 1:
        // Orchard: rows of slanted bars that sway.
        for (int i = 0; i < 9; i++) {
          final double x = w * (i + 0.5) / 9;
          final double lift = math.sin(t * 1.6 + i * 0.8);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(x, h * 0.55 + lift * u * 0.08),
                width: w / 16,
                height: u * (0.42 + 0.22 * math.sin(i * 1.7 + t)),
              ),
              Radius.circular(w / 32),
            ),
            p..color = c(1 + i % 3),
          );
        }
      case 2:
        // Hours: waves that roll.
        for (int i = 0; i < 3; i++) {
          final double base = h * (0.38 + i * 0.18);
          final Path path = Path()..moveTo(0, h);
          for (int s = 0; s <= 24; s++) {
            final double x = w * s / 24;
            path.lineTo(
              x,
              base +
                  math.sin(s / 24 * math.pi * 2 + t * (0.9 - i * 0.2) + i * 2) *
                      u *
                      0.09,
            );
          }
          path
            ..lineTo(w, h)
            ..close();
          canvas.drawPath(path, p..color = c(i + 1));
        }
        canvas.drawCircle(Offset(w * 0.72, h * 0.2), u * 0.09, p..color = c(3));
      default:
        // Fields: rings around a low sun.
        final Offset sun = Offset(w * 0.5, h * 0.78);
        final double step = u * 0.16;
        final double grow = (t * u * 0.04) % step;
        for (int i = 7; i >= 1; i--) {
          canvas.drawCircle(
            sun,
            i * step + grow,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = step * 0.45
              ..color = c(1 + i % 2),
          );
        }
        canvas.drawCircle(sun, u * 0.14, p..color = c(3));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(AlbumPainter old) =>
      old.album != album || old.opacity != opacity || old.dim != dim;
}

/// The cover of [album] with rounded corners.
class Cover extends StatelessWidget {
  const Cover(this.album, {super.key, this.phase, this.radius = 12});

  final Album album;
  final ValueListenable<double>? phase;
  final double radius;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        size: Size.infinite,
        painter: AlbumPainter(album, phase: phase),
      ),
    ),
  );
}
