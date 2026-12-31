import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Optical material parameters driving Tier 1 shaders and Tier 2 fallbacks.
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
    this.mergeRadius = 0.0,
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

  /// Rim backdrop blur standard deviation in logical pixels.
  final double rimBlurSigma;

  /// Distance inward from the edge over which blur transitions to [blurSigma].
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

  /// Additional horizontal split bias for spectral fringes.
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

  /// Light direction angle in degrees (`0` = right, `90` = down).
  final double lightAngleDegrees;

  /// Angular tightness of directional rim lighting.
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

  /// Smooth-union merge radius for sibling surfaces in a group.
  final double mergeRadius;

  /// Screen-space dither amplitude to prevent color banding.
  final double grainOpacity;

  /// Unit light direction vector derived from [lightAngleDegrees].
  Offset get lightDirection {
    final double radians = lightAngleDegrees * (math.pi / 180.0);
    return Offset(math.cos(radians), math.sin(radians));
  }

  /// Packs this specification into the flat float uniform array consumed by
  /// `shaders/liquid_glass.frag`, starting at uniform index `2` (indices `0..1`
  /// are reserved for Flutter's auto-bound `uSize`).
  List<double> toShaderUniforms({
    required Size size,
    required double cornerRadius,
    Offset? center,
    Size? halfSize,
    Offset? lightDirectionOverride,
    Offset? pointerPosition,
    double glowRadius = 180.0,
    double glowStrength = 0.0,
    double hoverLens = 0.0,
    double devicePixelRatio = 1.0,
    double alpha = 1.0,
  }) {
    final Offset effectiveCenter =
        center ?? Offset(size.width * 0.5, size.height * 0.5);
    final Size effectiveHalf =
        halfSize ?? Size(size.width * 0.5, size.height * 0.5);
    final Offset light = lightDirectionOverride ?? lightDirection;
    final Offset pointer = pointerPosition ?? effectiveCenter;

    return <double>[
      // uCenter (2..3)
      effectiveCenter.dx,
      effectiveCenter.dy,
      // uHalfSize (4..5)
      effectiveHalf.width,
      effectiveHalf.height,
      // uShape (6..9): cornerRadius, cornerExponent, edgeWidth, edgeBend
      cornerRadius,
      cornerExponent,
      edgeWidth,
      edgeBend,
      // uOptics (10..13): edgeCurve, reflect, prism, zoom
      edgeCurve,
      reflect,
      prism,
      zoom,
      // uLens (14..17): bulge, dome, twistRadians, clearWidth
      bulge,
      dome,
      twistRadians,
      clearWidth,
      // uRim (18..21): rimStrength, rimWidth, gloss, innerDark
      rimStrength,
      rimWidth,
      gloss,
      innerDark,
      // uLight (22..25): lightDirX, lightDirY, lightSpread, lightFar
      light.dx,
      light.dy,
      lightSpread,
      lightFar,
      // uBody (26..29): contrast, tint, grainOpacity, alpha
      contrast,
      tint,
      grainOpacity,
      alpha,
      // uPointer (30..33): pointerX, pointerY, glowRadius, glowStrength
      pointer.dx,
      pointer.dy,
      glowRadius,
      glowStrength,
      // uTouch (34..37): hoverLens, devicePixelRatio, blurSigma, rimBlurSigma
      hoverLens,
      devicePixelRatio,
      blurSigma,
      rimBlurSigma,
    ];
  }

  /// Writes [toShaderUniforms] directly into [shader] starting at slot `2`.
  void applyToShader(
    FragmentShader shader, {
    required Size size,
    required double cornerRadius,
    Offset? center,
    Size? halfSize,
    Offset? lightDirectionOverride,
    Offset? pointerPosition,
    double glowRadius = 180.0,
    double glowStrength = 0.0,
    double hoverLens = 0.0,
    double devicePixelRatio = 1.0,
    double alpha = 1.0,
  }) {
    final List<double> values = toShaderUniforms(
      size: size,
      cornerRadius: cornerRadius,
      center: center,
      halfSize: halfSize,
      lightDirectionOverride: lightDirectionOverride,
      pointerPosition: pointerPosition,
      glowRadius: glowRadius,
      glowStrength: glowStrength,
      hoverLens: hoverLens,
      devicePixelRatio: devicePixelRatio,
      alpha: alpha,
    );
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i + 2, values[i]);
    }
  }

  /// Returns a copy with selectively overridden optical properties.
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
    double? mergeRadius,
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
        mergeRadius: mergeRadius ?? this.mergeRadius,
        grainOpacity: grainOpacity ?? this.grainOpacity,
      );

  /// Linearly interpolates between two [GlassOpticalSpec] instances.
  static GlassOpticalSpec lerp(
    GlassOpticalSpec a,
    GlassOpticalSpec b,
    double t,
  ) {
    double l(double x, double y) => x + (y - x) * t;
    return GlassOpticalSpec(
      blurSigma: l(a.blurSigma, b.blurSigma),
      rimBlurSigma: l(a.rimBlurSigma, b.rimBlurSigma),
      clearWidth: l(a.clearWidth, b.clearWidth),
      edgeWidth: l(a.edgeWidth, b.edgeWidth),
      edgeBend: l(a.edgeBend, b.edgeBend),
      edgeCurve: l(a.edgeCurve, b.edgeCurve),
      reflect: l(a.reflect, b.reflect),
      prism: l(a.prism, b.prism),
      split: l(a.split, b.split),
      zoom: l(a.zoom, b.zoom),
      bulge: l(a.bulge, b.bulge),
      dome: l(a.dome, b.dome),
      twistRadians: l(a.twistRadians, b.twistRadians),
      waveHeight: l(a.waveHeight, b.waveHeight),
      waveSize: l(a.waveSize, b.waveSize),
      waveSpeed: l(a.waveSpeed, b.waveSpeed),
      rimStrength: l(a.rimStrength, b.rimStrength),
      rimWidth: l(a.rimWidth, b.rimWidth),
      gloss: l(a.gloss, b.gloss),
      lightAngleDegrees: l(a.lightAngleDegrees, b.lightAngleDegrees),
      lightSpread: l(a.lightSpread, b.lightSpread),
      lightFar: l(a.lightFar, b.lightFar),
      innerDark: l(a.innerDark, b.innerDark),
      tint: l(a.tint, b.tint),
      contrast: l(a.contrast, b.contrast),
      shadowOpacity: l(a.shadowOpacity, b.shadowOpacity),
      shadowSize: l(a.shadowSize, b.shadowSize),
      shadowOffsetY: l(a.shadowOffsetY, b.shadowOffsetY),
      cornerExponent: l(a.cornerExponent, b.cornerExponent),
      mergeRadius: l(a.mergeRadius, b.mergeRadius),
      grainOpacity: l(a.grainOpacity, b.grainOpacity),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassOpticalSpec &&
        other.blurSigma == blurSigma &&
        other.rimBlurSigma == rimBlurSigma &&
        other.clearWidth == clearWidth &&
        other.edgeWidth == edgeWidth &&
        other.edgeBend == edgeBend &&
        other.edgeCurve == edgeCurve &&
        other.reflect == reflect &&
        other.prism == prism &&
        other.split == split &&
        other.zoom == zoom &&
        other.bulge == bulge &&
        other.dome == dome &&
        other.twistRadians == twistRadians &&
        other.waveHeight == waveHeight &&
        other.waveSize == waveSize &&
        other.waveSpeed == waveSpeed &&
        other.rimStrength == rimStrength &&
        other.rimWidth == rimWidth &&
        other.gloss == gloss &&
        other.lightAngleDegrees == lightAngleDegrees &&
        other.lightSpread == lightSpread &&
        other.lightFar == lightFar &&
        other.innerDark == innerDark &&
        other.tint == tint &&
        other.contrast == contrast &&
        other.shadowOpacity == shadowOpacity &&
        other.shadowSize == shadowSize &&
        other.shadowOffsetY == shadowOffsetY &&
        other.cornerExponent == cornerExponent &&
        other.mergeRadius == mergeRadius &&
        other.grainOpacity == grainOpacity;
  }

  @override
  int get hashCode => Object.hashAll(<Object>[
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
        mergeRadius,
        grainOpacity,
      ]);
}
