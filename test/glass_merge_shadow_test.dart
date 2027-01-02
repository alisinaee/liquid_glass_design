import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_lens.dart';
import 'package:liquid_glass_design/src/motion/glass_body.dart';

const int side = 200;

// Only the shadow at the contact: 0.8 on the outline, fading out within a few px.
const List<double> contact = <double>[0, 30, 0, 0.8];

Future<Uint8List> alphas(ui.FragmentShader shader, List<double> values) async {
  for (int i = 0; i < values.length; i++) {
    shader.setFloat(i, values[i]);
  }
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 200, 200), Paint()..shader = shader);
  final ui.Image image = await recorder.endRecording().toImage(side, side);
  final Uint8List all = (await image.toByteData())!.buffer.asUint8List();
  return Uint8List.fromList(<int>[for (int i = 3; i < all.length; i += 4) all[i]]);
}

// `uMerge`, `uShape`, `uForm` and `uColours`.
List<double> pack(List<Rect> shapes, double exponent, double spacing) {
  final List<double> values = List<double>.filled(4 + 12 * 12, 0)
    ..setAll(0, <double>[shapes.length.toDouble(), 2 * spacing, 20, 0]);
  for (int i = 0; i < shapes.length; i++) {
    final Rect r = shapes[i];
    final ({double size, double exponent}) corner = SuperellipsePath.corner(
      r.shortestSide / (exponent == 2 ? 2 : 3),
      exponent,
      r.shortestSide / 2,
    );
    values
      ..setAll(4 + i * 4, <double>[r.center.dx, r.center.dy, r.width / 2, r.height / 2])
      ..setAll(4 + 48 + i * 4, <double>[corner.size, corner.exponent, 1, 0]);
  }
  return values;
}

// The glass ends where the shadow begins: right outside every pixel at the edge of the glass
// there is the full contact shadow, and further away there is little of it.
void meet(Uint8List glass, Uint8List shadow) {
  bool inside(int x, int y) => glass[y * side + x] > 127;
  bool near(int x, int y, int by) {
    for (int dy = -by; dy <= by; dy++) {
      for (int dx = -by; dx <= by; dx++) {
        if (dx * dx + dy * dy <= by * by && inside(x + dx, y + dy)) return true;
      }
    }
    return false;
  }

  int edge = 0;
  for (int y = 8; y < side - 8; y++) {
    for (int x = 8; x < side - 8; x++) {
      if (inside(x, y)) continue;
      final int a = shadow[y * side + x];
      if (inside(x - 1, y) || inside(x + 1, y) || inside(x, y - 1) || inside(x, y + 1)) {
        edge++;
        expect(a, greaterThan(105), reason: 'a gap at $x,$y');
      } else if (!near(x, y, 6)) {
        expect(a, lessThan(60), reason: 'a second outline at $x,$y');
      }
    }
  }
  expect(edge, greaterThan(150));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(GlassShaderRegistry.load);

  final Map<String, (List<Rect>, double)> cases = <String, (List<Rect>, double)>{
    'at rest': (<Rect>[const Rect.fromLTWH(50, 50, 100, 100)], 10),
    'squashed': (<Rect>[const Rect.fromLTWH(30, 70, 140, 64)], 10),
    'with a neck': (
      <Rect>[const Rect.fromLTWH(25, 60, 70, 70), const Rect.fromLTWH(105, 70, 70, 70)],
      18,
    ),
    'with a hole': (
      <Rect>[
        for (final (double x, double y) in <(double, double)>[(62, 62), (138, 62), (100, 132)])
          Rect.fromCircle(center: Offset(x, y), radius: 35),
      ],
      20,
    ),
  };

  for (final double exponent in <double>[2, 3, 5]) {
    for (final MapEntry<String, (List<Rect>, double)> at in cases.entries) {
      test('merged shadow and glass meet ${at.key}, exponent $exponent', () async {
        final (List<Rect> shapes, double spacing) = at.value;
        final List<double> packed = pack(shapes, exponent, spacing);
        final GlassLens lens = GlassLens(
          spec: const GlassOpticalSpec(),
          size: const Size.square(100),
          body: GlassBody(),
          radius: 0,
          cornerExponent: 5,
        );
        final ui.FragmentShader glass = GlassShaderRegistry.createMergedShader()!;
        final ui.PictureRecorder recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
        glass.setImageSampler(0, recorder.endRecording().toImageSync(side, side));
        meet(
          await alphas(glass, <double>[
            ...lens.mergedUniforms(
              toFragments: GlassPlacement.same,
              toPicture: GlassPlacement.same,
              picture: const Size(200, 200),
              pixel: 1,
              pictureBlur: 0,
              light: const Offset(-0.7, -0.7),
              glow: (at: Offset.zero, radius: 1, strength: 0),
            ),
            ...packed,
          ]),
          await alphas(GlassShaderRegistry.createMergedShadowShader()!, <double>[
            ...contact,
            ...packed,
          ]),
        );
      });
    }

    test('single shadow and glass meet, exponent $exponent', () async {
      for (final Size size in const <Size>[Size(100, 100), Size(140, 64)]) {
        const Offset middle = Offset(100, 100);
        final ({double size, double exponent}) corner = SuperellipsePath.corner(
          size.shortestSide / (exponent == 2 ? 2 : 3),
          exponent,
          size.shortestSide / 2,
        );
        // The glass is inside where its outline says so.
        final Path path = SuperellipsePath.fromCorner(
          Rect.fromCenter(center: middle, width: size.width, height: size.height),
          corner,
          cornerSegments: 64,
        );
        meet(
          Uint8List.fromList(<int>[
            for (int y = 0; y < side; y++)
              for (int x = 0; x < side; x++) path.contains(Offset(x + 0.5, y + 0.5)) ? 255 : 0,
          ]),
          await alphas(GlassShaderRegistry.createShadowShader()!, <double>[
            middle.dx,
            middle.dy,
            math.max(1, size.width / 2),
            size.height / 2,
            corner.size,
            corner.exponent,
            ...contact,
          ]),
        );
      }
    });
  }
}
