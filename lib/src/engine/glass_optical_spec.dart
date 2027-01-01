import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// What a piece of glass is like: how it bends, blurs, tints and catches light.
///
/// The lengths are made for a box whose shorter side is 420 logical pixels. Smaller pieces are
/// thinner glass: `GlassSurface` scales the rim, the bend and the shadow to its size.
@immutable
class GlassOpticalSpec {
  /// Creates a [GlassOpticalSpec].
  const GlassOpticalSpec({
    this.blurSigma = 8.5,
    this.rimBlurSigma = 4.0,
    this.clearWidth = 60.0,
    this.edgeWidth = 34.0,
    this.edgeBend = 80.0,
    this.edgeCurve = 2.0,
    this.reflect = 0.12,
    this.prism = 0.50,
    this.split = 0.0,
    this.zoom = 1.0,
    this.bulge = 0.0,
    this.dome = 2.0,
    this.twistRadians = 0.0,
    this.waveHeight = 0.0,
    this.waveSize = 300.0,
    this.waveSpeed = 1.0,
    this.rimStrength = 0.90,
    this.rimWidth = 1.3,
    this.gloss = 0.18,
    this.lightAngleDegrees = 325.0,
    this.lightSpread = 0.55,
    this.lightFar = 0.70,
    this.innerDark = 1.0,
    this.tint = -0.70,
    this.contrast = 1.0,
    this.shadowOpacity = 0.80,
    this.shadowSize = 160.0,
    this.shadowOffsetY = 100.0,
    this.cornerExponent = 5.0,
    this.grainOpacity = 1.0 / 255.0,
  });

  /// Default showcase look matching the production glass baseline.
  static const GlassOpticalSpec resWebDefault = GlassOpticalSpec();

  /// Balanced frosted-clear surface modeled after regular iOS glass.
  static const GlassOpticalSpec iosRegular = GlassOpticalSpec(
    blurSigma: 26.0,
    rimBlurSigma: 3.0,
    clearWidth: 26.0,
    edgeWidth: 30.0,
    edgeBend: 62.0,
    bulge: 0.08,
    rimStrength: 1.0,
    rimWidth: 1.2,
    tint: 0.0,
    prism: 0.25,
    shadowOpacity: 0.22,
    shadowSize: 50.0,
    shadowOffsetY: 18.0,
    innerDark: 0.22,
  );

  /// Crisp, high-clarity glass with pronounced specular rim and dispersion.
  static const GlassOpticalSpec iosClear = GlassOpticalSpec(
    blurSigma: 3.0,
    rimBlurSigma: 0.5,
    clearWidth: 30.0,
    rimStrength: 1.2,
    gloss: 0.26,
    tint: 0.0,
    prism: 0.60,
    shadowOpacity: 0.22,
    shadowSize: 50.0,
    shadowOffsetY: 18.0,
    innerDark: 0.22,
  );

  /// Deeply diffused frosted glass for high legibility over busy backdrops.
  static const GlassOpticalSpec frosted = GlassOpticalSpec(
    blurSigma: 36.0,
    rimBlurSigma: 18.0,
    clearWidth: 30.0,
    edgeWidth: 24.0,
    edgeBend: 30.0,
    bulge: 0.12,
    gloss: 0.08,
    tint: 0.0,
    prism: 0.25,
    shadowOpacity: 0.22,
    shadowSize: 50.0,
    shadowOffsetY: 18.0,
    innerDark: 0.22,
  );

  /// Strong magnifying lens preset inspired by a curved glass droplet.
  static const GlassOpticalSpec droplet = GlassOpticalSpec(
    blurSigma: 12.0,
    rimBlurSigma: 3.0,
    clearWidth: 130.0,
    edgeWidth: 120.0,
    edgeBend: 130.0,
    edgeCurve: 2.4,
    zoom: 1.3,
    bulge: 0.80,
    dome: 3.2,
    gloss: 0.40,
    tint: 0.0,
    prism: 0.25,
    shadowOpacity: 0.34,
    shadowSize: 50.0,
    shadowOffsetY: 18.0,
    innerDark: 0.22,
  );

  /// Center backdrop blur standard deviation in logical pixels.
  final double blurSigma;

  /// Blur on the rim in logical pixels. Never less than about a third of [blurSigma].
  final double rimBlurSigma;

  /// How far from the edge the blur takes to get from [rimBlurSigma] to [blurSigma].
  final double clearWidth;

  /// Width of the beveled refracting edge in logical pixels.
  final double edgeWidth;

  /// Strength of refraction displacement along the bevel edge.
  final double edgeBend;

  /// Exponent shaping the bevel curve profile.
  final double edgeCurve;

  /// Internal edge reflection factor (`0.0`..`1.0`).
  final double reflect;

  /// Chromatic dispersion factor (`0.0`..`1.0`).
  final double prism;

  /// How much further the colours part (`0.0`..`1.0`).
  final double split;

  /// Whole-face lens magnification factor.
  final double zoom;

  /// Radial lens bulge factor.
  final double bulge;

  /// Exponent controlling the radial bulge dome curve.
  final double dome;

  /// Subtle rotational twist across the glass face in radians.
  final double twistRadians;

  /// Optional surface wave amplitude.
  final double waveHeight;

  /// Wavelength scale for optional surface waves.
  final double waveSize;

  /// Phase speed multiplier for optional surface waves.
  final double waveSpeed;

  /// Specular rim highlight intensity.
  final double rimStrength;

  /// Specular rim line width in logical pixels.
  final double rimWidth;

  /// Broad bevel gloss strength.
  final double gloss;

  /// Where the light comes from in degrees, clockwise (`0` = above, `90` = right).
  final double lightAngleDegrees;

  /// How far the light spreads along the rim (`0.0` a tight spot, `1.0` all around).
  final double lightSpread;

  /// Transmitted highlight strength on the side opposite the light.
  final double lightFar;

  /// Darkening intensity along the unlit inner bevel edge.
  final double innerDark;

  /// Surface tint (`-1.0` dark, `0.0` clear, `+1.0` light).
  final double tint;

  /// Backdrop contrast multiplier through the glass body.
  final double contrast;

  /// Drop shadow opacity (`0.0`..`1.0`).
  final double shadowOpacity;

  /// Drop shadow spread size in logical pixels.
  final double shadowSize;

  /// Vertical drop shadow offset in logical pixels.
  final double shadowOffsetY;

  /// Continuous superellipse corner exponent (`2.0` circle, `5.0` squircle).
  final double cornerExponent;

  /// Screen-space dither amplitude to prevent color banding.
  final double grainOpacity;

  /// Unit vector towards the light, worked out from [lightAngleDegrees].
  Offset get lightDirection {
    final double a = (lightAngleDegrees - 90) * (math.pi / 180);
    return Offset(math.cos(a), math.sin(a));
  }

  /// A copy with some values replaced.
  GlassOpticalSpec copyWith({
    double? blurSigma,
    double? rimBlurSigma,
    double? clearWidth,
    double? edgeWidth,
    double? edgeBend,
    double? edgeCurve,
    double? reflect,
    double? prism,
    double? split,
    double? zoom,
    double? bulge,
    double? dome,
    double? twistRadians,
    double? waveHeight,
    double? waveSize,
    double? waveSpeed,
    double? rimStrength,
    double? rimWidth,
    double? gloss,
    double? lightAngleDegrees,
    double? lightSpread,
    double? lightFar,
    double? innerDark,
    double? tint,
    double? contrast,
    double? shadowOpacity,
    double? shadowSize,
    double? shadowOffsetY,
    double? cornerExponent,
    double? grainOpacity,
  }) =>
      GlassOpticalSpec(
        blurSigma: blurSigma ?? this.blurSigma,
        rimBlurSigma: rimBlurSigma ?? this.rimBlurSigma,
        clearWidth: clearWidth ?? this.clearWidth,
        edgeWidth: edgeWidth ?? this.edgeWidth,
        edgeBend: edgeBend ?? this.edgeBend,
        edgeCurve: edgeCurve ?? this.edgeCurve,
        reflect: reflect ?? this.reflect,
        prism: prism ?? this.prism,
        split: split ?? this.split,
        zoom: zoom ?? this.zoom,
        bulge: bulge ?? this.bulge,
        dome: dome ?? this.dome,
        twistRadians: twistRadians ?? this.twistRadians,
        waveHeight: waveHeight ?? this.waveHeight,
        waveSize: waveSize ?? this.waveSize,
        waveSpeed: waveSpeed ?? this.waveSpeed,
        rimStrength: rimStrength ?? this.rimStrength,
        rimWidth: rimWidth ?? this.rimWidth,
        gloss: gloss ?? this.gloss,
        lightAngleDegrees: lightAngleDegrees ?? this.lightAngleDegrees,
        lightSpread: lightSpread ?? this.lightSpread,
        lightFar: lightFar ?? this.lightFar,
        innerDark: innerDark ?? this.innerDark,
        tint: tint ?? this.tint,
        contrast: contrast ?? this.contrast,
        shadowOpacity: shadowOpacity ?? this.shadowOpacity,
        shadowSize: shadowSize ?? this.shadowSize,
        shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
        cornerExponent: cornerExponent ?? this.cornerExponent,
        grainOpacity: grainOpacity ?? this.grainOpacity,
      );

  /// The look on the way from [a] to [b].
  static GlassOpticalSpec lerp(GlassOpticalSpec a, GlassOpticalSpec b, double t) =>
      GlassOpticalSpec(
        blurSigma: a.blurSigma + (b.blurSigma - a.blurSigma) * t,
        rimBlurSigma: a.rimBlurSigma + (b.rimBlurSigma - a.rimBlurSigma) * t,
        clearWidth: a.clearWidth + (b.clearWidth - a.clearWidth) * t,
        edgeWidth: a.edgeWidth + (b.edgeWidth - a.edgeWidth) * t,
        edgeBend: a.edgeBend + (b.edgeBend - a.edgeBend) * t,
        edgeCurve: a.edgeCurve + (b.edgeCurve - a.edgeCurve) * t,
        reflect: a.reflect + (b.reflect - a.reflect) * t,
        prism: a.prism + (b.prism - a.prism) * t,
        split: a.split + (b.split - a.split) * t,
        zoom: a.zoom + (b.zoom - a.zoom) * t,
        bulge: a.bulge + (b.bulge - a.bulge) * t,
        dome: a.dome + (b.dome - a.dome) * t,
        twistRadians: a.twistRadians + (b.twistRadians - a.twistRadians) * t,
        waveHeight: a.waveHeight + (b.waveHeight - a.waveHeight) * t,
        waveSize: a.waveSize + (b.waveSize - a.waveSize) * t,
        waveSpeed: a.waveSpeed + (b.waveSpeed - a.waveSpeed) * t,
        rimStrength: a.rimStrength + (b.rimStrength - a.rimStrength) * t,
        rimWidth: a.rimWidth + (b.rimWidth - a.rimWidth) * t,
        gloss: a.gloss + (b.gloss - a.gloss) * t,
        lightAngleDegrees: a.lightAngleDegrees + (b.lightAngleDegrees - a.lightAngleDegrees) * t,
        lightSpread: a.lightSpread + (b.lightSpread - a.lightSpread) * t,
        lightFar: a.lightFar + (b.lightFar - a.lightFar) * t,
        innerDark: a.innerDark + (b.innerDark - a.innerDark) * t,
        tint: a.tint + (b.tint - a.tint) * t,
        contrast: a.contrast + (b.contrast - a.contrast) * t,
        shadowOpacity: a.shadowOpacity + (b.shadowOpacity - a.shadowOpacity) * t,
        shadowSize: a.shadowSize + (b.shadowSize - a.shadowSize) * t,
        shadowOffsetY: a.shadowOffsetY + (b.shadowOffsetY - a.shadowOffsetY) * t,
        cornerExponent: a.cornerExponent + (b.cornerExponent - a.cornerExponent) * t,
        grainOpacity: a.grainOpacity + (b.grainOpacity - a.grainOpacity) * t,
      );

  List<double> get _values => <double>[
        blurSigma,
        rimBlurSigma,
        clearWidth,
        edgeWidth,
        edgeBend,
        edgeCurve,
        reflect,
        prism,
        split,
        zoom,
        bulge,
        dome,
        twistRadians,
        waveHeight,
        waveSize,
        waveSpeed,
        rimStrength,
        rimWidth,
        gloss,
        lightAngleDegrees,
        lightSpread,
        lightFar,
        innerDark,
        tint,
        contrast,
        shadowOpacity,
        shadowSize,
        shadowOffsetY,
        cornerExponent,
        grainOpacity,
      ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is GlassOpticalSpec && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}
