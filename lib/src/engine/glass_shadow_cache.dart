import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'glass_lens.dart';
import 'glass_shader_registry.dart';

/// Shadows drawn once by their shader into a small picture and stretched from then on, which
/// costs a small part of running the shader for every piece of glass in every frame.
///
/// A shadow is the same all along a straight side, so a picture of a small piece of glass with
/// the same corners serves glass of any size. Internal.
abstract final class GlassShadowCache {
  static const int _most = 24;
  static final Map<String, ui.Image> _pictures = <String, ui.Image>{};
  static final Set<String> _coming = <String>{};

  /// Goes up with every new picture, so that what was drawn without it can be drawn again.
  static int get generation => _generation;
  static int _generation = 0;

  /// How many pictures it holds.
  @visibleForTesting
  static int get length => _pictures.length;

  /// Drops all pictures.
  @visibleForTesting
  static void clear() {
    for (final ui.Image image in _pictures.values) {
      image.dispose();
    }
    _pictures.clear();
    _coming.clear();
  }

  // Not `toImageSync`: a picture that is not drawn yet comes out as garbage on the first frame
  // that draws it through an image shader.
  static Future<void> _make(String key, List<double> values, double s, int w, int h) async {
    final ui.FragmentShader? shader = GlassShaderRegistry.createShadowShader();
    if (shader == null) return;
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(s)
      ..drawRect(Rect.fromLTWH(0, 0, w / s, h / s), Paint()..shader = shader);
    final ui.Picture picture = recorder.endRecording();
    try {
      final ui.Image image = await picture.toImage(w, h);
      // Gone again if the cache was cleared in the meantime.
      if (!_coming.contains(key)) return image.dispose();
      _pictures[key] = image;
      // Pictures that a frame still draws stay alive until it is done with them.
      if (_pictures.length > _most) _pictures.remove(_pictures.keys.first)!.dispose();
      _generation++;
    } finally {
      _coming.remove(key);
      picture.dispose();
      shader.dispose();
    }
  }

  /// The picture of the shadow of [lens] at [scale] device pixels per logical pixel, and where
  /// its nine parts go. `null` if there is none yet, and then the shader has to draw the shadow.
  static GlassShadowParts? of(GlassLens lens, double scale) {
    final List<double> values = lens.shadowValues;
    final double corner = values[4];
    final double drop = values[6];
    final double soft = values[7];
    // In steps, so that glass that is appearing does not draw a picture for every tiny change.
    final double strength = (values[8] * 50).round() / 50;
    final double contact = (values[9] * 50).round() / 50;
    final double s = (scale * 4).ceil() / 4;
    final double reach = lens.shadowReach;
    final Rect box = lens.bounds;
    // From here inwards a side of the shadow does not change along its length.
    final double across = math.max(corner, soft) + 2;
    final double width = math.min(box.width, 2 * across + 2);
    final double height = math.min(box.height, 2 * (across + drop.abs()) + 2);
    final int w = ((width + 2 * reach) * s).ceil();
    final int h = ((height + 2 * reach) * s).ceil();
    if (w <= 2 || h <= 2 || w > 1024 || h > 1024) return null;
    final String key = <double>[
      width, height, corner, values[5], drop, soft, strength, contact, s, //
    ].map((double v) => v.toStringAsFixed(2)).join(' ');
    final ui.Image? image = _pictures.remove(key);
    if (image == null) {
      if (_coming.add(key)) {
        final List<double> own = <double>[
          reach + width / 2,
          reach + height / 2,
          width / 2,
          height / 2,
          corner,
          values[5], //
          drop, soft, strength, contact,
        ];
        _make(key, own, s, w, h);
      }
      return null;
    }
    _pictures[key] = image; // the one used last is the last to go
    // The middle column and row are stretched to the size of the glass.
    final double left = box.left - reach;
    final double top = box.top - reach;
    final double right = left + w / s + box.width - width;
    final double bottom = top + h / s + box.height - height;
    final double u = (w ~/ 2) - 1;
    final double v = (h ~/ 2) - 1;
    // Further out there is nothing to see, and every pixel that is drawn costs. The wide shadow
    // is gone three quarters of its softness out, the one at the contact after 14 px.
    final double far = soft * 0.75;
    final double beside = math.min(reach, math.max(far, 14));
    final double above = math.min(reach, math.max(far - drop, 14));
    final double below = math.min(reach, math.max(far + drop, 14));
    final double cutLeft = reach - beside;
    final double cutTop = reach - above;
    final double cutRight = right - box.right - beside;
    final double cutBottom = bottom - box.bottom - below;
    return GlassShadowParts._(
      image,
      x: <double>[left + cutLeft, left + u / s, right - (w - u - 2) / s, right - cutRight],
      y: <double>[top + cutTop, top + v / s, bottom - (h - v - 2) / s, bottom - cutBottom],
      u: <double>[cutLeft * s, u, u + 2, w - cutRight * s],
      v: <double>[cutTop * s, v, v + 2, h - cutBottom * s],
    );
  }
}

/// A shadow picture and the lines that cut it and its place into nine parts. Internal.
class GlassShadowParts {
  GlassShadowParts._(
    this.image, {
    required this.x,
    required this.y,
    required this.u,
    required this.v,
  });

  /// The picture.
  final ui.Image image;

  /// The lines in the coordinates of the glass, and in the pixels of the picture.
  final List<double> x, y, u, v;
}

/// Draws many shadows with one call for every picture, which costs a good deal less than one
/// call for every part. They are all black, so the order in which they lie on each other does
/// not show. Internal.
class GlassShadowBatch {
  /// The place of glass that is not moved.
  static final Float64List same = Float64List(16)
    ..[0] = 1
    ..[5] = 1
    ..[10] = 1
    ..[15] = 1;

  // Two triangles, as steps from one line of the parts to the next.
  static const List<(int, int)> _corners = <(int, int)>[
    (0, 0), (1, 0), (0, 1), (0, 1), (1, 0), (1, 1), //
  ];

  final Map<ui.Image, (List<double>, List<double>)> _quads =
      <ui.Image, (List<double>, List<double>)>{};

  /// Adds the shadow [parts], placed by [place], which has no perspective.
  void add(GlassShadowParts parts, Float64List place) {
    final (List<double> at, List<double> from) = _quads.putIfAbsent(
      parts.image,
      () => (<double>[], <double>[]),
    );
    for (int j = 0; j < 3; j++) {
      for (int i = 0; i < 3; i++) {
        // Under the middle of the glass there is nothing.
        if (i == 1 && j == 1) continue;
        for (final (int a, int b) in _corners) {
          final double x = parts.x[i + a];
          final double y = parts.y[j + b];
          at
            ..add(place[0] * x + place[4] * y + place[12])
            ..add(place[1] * x + place[5] * y + place[13]);
          from
            ..add(parts.u[i + a])
            ..add(parts.v[j + b]);
        }
      }
    }
  }

  /// Draws what was added, and forgets it.
  void draw(Canvas canvas) {
    _quads.forEach((ui.Image image, (List<double>, List<double>) quads) {
      final ui.ImageShader shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        same,
        filterQuality: FilterQuality.low,
      );
      final ui.Vertices vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        Float32List.fromList(quads.$1),
        textureCoordinates: Float32List.fromList(quads.$2),
      );
      canvas.drawVertices(vertices, BlendMode.srcOver, Paint()..shader = shader);
      vertices.dispose();
      shader.dispose();
    });
    _quads.clear();
  }
}
