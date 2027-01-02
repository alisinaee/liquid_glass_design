import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// One of the moving backgrounds of the stages.
@immutable
class Wallpaper {
  const Wallpaper(
    this.id,
    this.name,
    this.swatch,
    this.still, {
    this.tint = -0.36,
    this.follows = false,
    required this.peak,
    this.shade,
  });

  /// The name of its shader in `shaders/`, and its part of an address.
  final String id;
  final String name;

  /// The two colours that stand for it in a switch.
  final List<Color> swatch;

  /// The second it shows when it stands still.
  final double still;

  /// How far the glass on it is darkened, so that white text on it keeps 4.5:1.
  final double tint;

  /// The brightest colour the dark side draws, and the darkest of the light side. The
  /// contrast of text on glass is checked against them.
  final Color peak;
  final Color? shade;

  /// Whether it has a light side, and takes the appearance of the page.
  final bool follows;

  /// The appearance that glass and text on it have, on a page of [page].
  Brightness on(Brightness page) => follows ? page : Brightness.dark;
}

/// Every background, in the order of the switch.
const List<Wallpaper> wallpapers = <Wallpaper>[
  Wallpaper(
    'mesh',
    'Aurora Mesh',
    <Color>[Color(0xFFEC2178), Color(0xFF05B3D1)],
    4,
    tint: -0.54,
    // The white rings and bars are the brightest it draws.
    peak: Color(0xFFFFF5EB),
  ),
  Wallpaper(
    'type',
    'Bold Type',
    <Color>[Color(0xFFFDC421), Color(0xFF1C58ED)],
    6,
    tint: -0.54,
    peak: Color(0xFFF4ECDA),
  ),
  Wallpaper(
    'ribbon',
    'Obsidian Ribbon',
    <Color>[Color(0xFF38BDF8), Color(0xFF2563EB)],
    5,
    peak: Color(0xFF38BDF8),
  ),
  Wallpaper(
    'orbits',
    'Solaris Orbits',
    <Color>[Color(0xFFFFB020), Color(0xFFFF5A1F)],
    3,
    tint: -0.4,
    peak: Color(0xFFFFB020),
  ),
  Wallpaper(
    'grid',
    'Kinetic Grid',
    <Color>[Color(0xFF10B981), Color(0xFF2A313D)],
    8,
    follows: true,
    peak: Color(0xFF3B82F6),
    shade: Color(0xFF10B981),
  ),
  Wallpaper(
    'mercury',
    'Mercury Horizon',
    <Color>[Color(0xFFE5E7EB), Color(0xFFA855F7)],
    2,
    tint: -0.4,
    peak: Color(0xFFB8BAC1),
  ),
  Wallpaper(
    'arcs',
    'Chromatic Arcs',
    <Color>[Color(0xFFF43F5E), Color(0xFF06B6D4)],
    7,
    peak: Color(0xFFF59E0B),
  ),
];

Wallpaper wallpaperOf(String id) => wallpapers.firstWhere(
  (Wallpaper w) => w.id == id,
  orElse: () => wallpapers.first,
);

/// The shaders of the backgrounds, loaded before the first frame.
abstract final class Wallpapers {
  static final Map<String, ui.FragmentProgram> _programs =
      <String, ui.FragmentProgram>{};
  static Future<void>? _loading;

  /// Loads them all and draws each once, so that no page waits for one later.
  static Future<void> load() => _loading ??= Future.wait(<Future<void>>[
    for (final Wallpaper w in wallpapers)
      ui.FragmentProgram.fromAsset('shaders/${w.id}.frag').then((
        ui.FragmentProgram program,
      ) {
        _programs[w.id] = program;
        _warm(program);
      }),
  ]);

  // The first use of a shader compiles it for the graphics card.
  static void _warm(ui.FragmentProgram program) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.FragmentShader shader = program.fragmentShader();
    _set(shader, const Size(4, 4), 0, Offset.zero, 1, false);
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 4, 4), Paint()..shader = shader);
    final ui.Picture picture = recorder.endRecording();
    picture.toImage(4, 4).then((ui.Image image) {
      image.dispose();
      picture.dispose();
      shader.dispose();
    });
  }

  static void _set(
    ui.FragmentShader shader,
    Size size,
    double time,
    Offset pointer,
    double pixel,
    bool light,
  ) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, pointer.dx)
      ..setFloat(4, pointer.dy)
      ..setFloat(5, pixel)
      ..setFloat(6, light ? 1 : 0);
  }
}

/// Seconds since the start, the same for every background, so that a tile and the page it
/// grows into show the same moment.
final Stopwatch wallpaperClock = Stopwatch()..start();

/// What a background shows at one moment.
@immutable
class WallpaperMoment {
  const WallpaperMoment(this.seconds, [this.pointer = Offset.zero]);

  final double seconds;

  /// From -1 to 1 on both axes, around the middle.
  final Offset pointer;

  @override
  bool operator ==(Object other) =>
      other is WallpaperMoment &&
      other.seconds == seconds &&
      other.pointer == pointer;

  @override
  int get hashCode => Object.hash(seconds, pointer);
}

/// Draws one background at the moment of [moment].
class WallpaperPainter extends CustomPainter {
  WallpaperPainter(
    this.wallpaper,
    this.moment,
    this.pixelRatio, {
    this.light = false,
  }) : super(repaint: moment);

  final Wallpaper wallpaper;
  final ValueListenable<WallpaperMoment> moment;
  final double pixelRatio;
  final bool light;

  ui.FragmentShader? _shader;

  @override
  void paint(Canvas canvas, Size size) {
    final ui.FragmentProgram? program = Wallpapers._programs[wallpaper.id];
    if (program == null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = wallpaper.swatch.last,
      );
      return;
    }
    final ui.FragmentShader shader = _shader ??= program.fragmentShader();
    Wallpapers._set(
      shader,
      size,
      moment.value.seconds,
      moment.value.pointer,
      1 / pixelRatio,
      light,
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(WallpaperPainter old) =>
      old.wallpaper != wallpaper ||
      old.pixelRatio != pixelRatio ||
      old.light != light ||
      old.moment != moment;
}
