import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/catalog/look.dart';
import 'package:liquid_glass_design_example/gallery/catalog/specimen.dart';
import 'package:liquid_glass_design_example/gallery/design/tokens.dart';
import 'package:liquid_glass_design_example/gallery/shell/shell.dart';
import 'package:liquid_glass_design_example/gallery/stage/stage.dart';
import 'package:liquid_glass_design_example/gallery/studio/state.dart';

double _ratio(Color a, Color b) {
  final double x = a.computeLuminance();
  final double y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// What the middle of glass makes of [behind], as the surface shader does it: less
/// contrast, then darkened (a negative tint) or veiled with white. Blur, which only
/// evens out, is left aside, so this is the worst there can be.
Color _through(Color behind, GlassOpticalSpec glass) {
  double of(double c) {
    final double flat = 0.5 + (c - 0.5) * glass.contrast;
    final double to = glass.tint > 0 ? 1 : 0;
    return flat + (to - flat) * glass.tint.abs();
  }

  return Color.from(
    alpha: 1,
    red: of(behind.r),
    green: of(behind.g),
    blue: of(behind.b),
  );
}

void main() {
  test('text on the glass of a stage keeps 4.5:1 on every background', () {
    for (final Brightness page in Brightness.values) {
      for (final Wallpaper w in wallpapers) {
        final AppleThemeData theme = stageTheme(w, page);
        final Color behind = w.on(page) == Brightness.dark ? w.peak : w.shade!;
        final Color glass = _through(behind, theme.glass);
        for (final Color ink in <Color>[
          theme.colors.label,
          theme.colors.secondaryLabel,
        ]) {
          expect(
            _ratio(Color.alphaBlend(ink, glass), glass),
            greaterThanOrEqualTo(4.5),
            reason: '${w.id} on a ${page.name} page',
          );
        }
      }
    }
  });

  test('a look tried on a stage keeps text as readable', () {
    for (final Brightness page in Brightness.values) {
      for (final Wallpaper w in wallpapers) {
        final AppleThemeData stage = stageTheme(w, page);
        final Color behind = w.on(page) == Brightness.dark ? w.peak : w.shade!;
        for (final Preset look in presets) {
          final Color glass = _through(behind, lookTheme(stage, look).glass);
          expect(
            _ratio(Color.alphaBlend(stage.colors.label, glass), glass),
            greaterThanOrEqualTo(4.5),
            reason: '${look.id} on ${w.id}, ${page.name}',
          );
        }
      }
    }
  });

  test('text on the glass and the names of specimens keep 4.5:1', () {
    for (final Brightness page in Brightness.values) {
      final AppleThemeData theme = specimenTheme(page);
      for (final Color ground in specimenColours(page)) {
        final Color glass = _through(ground, theme.glass);
        expect(
          _ratio(Color.alphaBlend(theme.colors.label, glass), glass),
          greaterThanOrEqualTo(4.5),
          reason: '$ground, ${page.name}',
        );
      }
      final Shade s = page == Brightness.dark ? Shade.night : Shade.day;
      expect(_ratio(s.ink, s.surface), greaterThanOrEqualTo(4.5));
    }
  });

  test('the bright backgrounds say how bright they are', () {
    // The brightest ink of each shader, which its `peak` has to reach.
    for (final (String id, Color ink) in <(String, Color)>[
      ('mesh', const Color(0xFFFFF5EB)),
      ('type', const Color(0xFFF4ECDA)),
    ]) {
      final Wallpaper w = wallpaperOf(id);
      expect(w.id, id);
      expect(
        w.peak.computeLuminance(),
        greaterThanOrEqualTo(ink.computeLuminance() - 0.001),
      );
    }
  });

  test('the text colours keep 4.5:1 on every solid surface', () {
    for (final Shade s in <Shade>[Shade.night, Shade.day]) {
      for (final Color ground in <Color>[s.page, s.surface]) {
        for (final Color ink in <Color>[s.ink, s.dim, s.faint, s.accent]) {
          expect(
            _ratio(Color.alphaBlend(ink, ground), ground),
            greaterThanOrEqualTo(4.5),
            reason: '$ink on $ground',
          );
        }
      }
    }
  });

  test('the glass of the shell keeps its text readable', () {
    for (final Brightness page in Brightness.values) {
      final AppleThemeData theme = shellTheme(page);
      final Shade s = page == Brightness.dark ? Shade.night : Shade.day;
      // The sidebar lies on the bare page and its quiet drawing.
      final Color glass = _through(s.raised, theme.glass);
      expect(
        _ratio(Color.alphaBlend(theme.colors.label, glass), glass),
        greaterThanOrEqualTo(4.5),
      );
      // A scrolled bar may have the words of the hero, or a photo, under it.
      final GlassOpticalSpec sheet = overlayTheme(page).glass;
      expect(
        _ratio(
          overlayTheme(page).colors.label,
          _through(
            page == Brightness.dark ? Colors.white : Colors.black,
            sheet,
          ),
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'sheet, ${page.name}',
      );
      final GlassOpticalSpec bar = theme.glass.copyWith(
        tint: page == Brightness.dark ? -0.56 : 0.7,
      );
      final Color under = _through(
        page == Brightness.dark ? Colors.white : Colors.black,
        bar,
      );
      expect(
        _ratio(theme.colors.label, under),
        greaterThanOrEqualTo(4.5),
        reason: 'bar, ${page.name}',
      );
    }
  });
}
