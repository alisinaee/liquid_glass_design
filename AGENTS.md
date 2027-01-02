# Notes for AI agents working on this repo

- Read `doc/how-it-works.md` first.
- `shaders/liquid_glass_design_surface.frag` takes its values in the order that `lib/src/engine/glass_lens.dart` uploads them. Change both together.
- Turned glass: `shaders/liquid_glass_design_tilt.frag` shares `..._lens.glsl` with the flat one and takes the order of `GlassLens.tiltUniforms`. Change all of them together.
- Merged glass: `shaders/liquid_glass_design_merged*.frag` and `..._field.glsl` go with `lib/src/engine/glass_merge.dart` and `GlassLens.mergedUniforms`.
- Lamp light: `shaders/liquid_glass_design_glow.glsl`, `..._glow.frag` and `..._merged_glow.frag` go with `lib/src/engine/glass_glow.dart`. Their outlines must stay the ones of the lens shaders, and `..._merged_glow.frag` takes the shapes of `glass_merge.dart`.
- No dependency besides Flutter.
- Do not publish `example/`: it holds large media and personal data. Keep `.pubignore` as it is.
- Check work with `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`, and both in `example/`.
- Add a line under `## Unreleased` in `CHANGELOG.md`.
