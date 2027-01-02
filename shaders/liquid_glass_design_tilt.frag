#version 460 core

// Liquid Glass that is turned in space, or seen through a transform with perspective. Same
// lens as `liquid_glass_design_surface.frag`. The values are uploaded in `GlassLens.tiltUniforms`.

#define GLASS_TILT

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;      // size of the picture in px. The engine sets it for a backdrop filter.
uniform vec4 uLocalX;    // from fragments to logical px from the middle of the glass, the three
uniform vec4 uLocalY;    // rows of a homography
uniform vec4 uLocalW;
uniform vec4 uPictureX;  // from there to picture px, in the same way
uniform vec4 uPictureY;
uniform vec4 uPictureW;
uniform vec4 uBox;       // half width, half height, corner size, corner exponent
uniform vec4 uWarp;      // 1 / zoom, bulge, where it bends, twist
uniform vec4 uEdge;      // width, bend, curve, reflection
uniform vec4 uBlur;      // in the middle, on the rim, width of the clearer rim, one device px
uniform vec4 uBody;      // contrast, tint, grain, alpha
uniform vec4 uLight;     // direction, how tight it is, far side
uniform vec4 uRim;       // strength, width, gloss, dark inner edge
uniform vec4 uGlow;      // x, y, radius, strength
uniform vec4 uTouch;     // x, y, radius, depth
uniform vec4 uWave;      // height, frequency, time, corner size deep inside
uniform vec4 uPrism;     // how far colours part, how clear the thin edge is, blur of the picture, blurred under the glass only
uniform vec4 uColour;    // the tint colour and how strong it is
uniform vec4 uTilt;      // towards the side that came nearer, how much, unused
uniform vec4 uGlare;     // x, y, radius, strength of the reflection of the lamp
uniform vec2 uShift;     // how far the thickness moves what is seen through the face
uniform sampler2D uPicture;

out vec4 fragColor;

#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_lens.glsl"
