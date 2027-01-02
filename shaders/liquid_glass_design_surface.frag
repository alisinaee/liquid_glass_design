#version 460 core

// Liquid Glass. One program for two ways to look through the glass:
//  - as a backdrop filter (Impeller): the engine binds what the screen shows behind it,
//  - as a paint shader (web and Skia): the package binds a picture of the GlassScene.
// Everything is worked out in logical px from the middle of the glass. Two small matrices
// lead from a fragment to there, and from there into the picture. So the glass is right
// wherever it is, at any pixel ratio, and when it is scaled or turned.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;      // size of the picture in px. The engine sets it for a backdrop filter.
uniform vec2 uCenter;    // the fragment in the middle of the glass
uniform vec4 uToLocal;   // from fragments to logical px, as two columns
uniform vec2 uOrigin;    // the middle of the glass in the picture
uniform vec4 uToPicture; // from logical px to picture px, as two columns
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
uniform sampler2D uPicture;

out vec4 fragColor;

#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_lens.glsl"
