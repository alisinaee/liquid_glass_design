/// The component catalog of liquid_glass_design: every piece of the kit, live.
///
/// The portfolio that is built with it has its own entry, `portfolio.dart`.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'gallery/app.dart';
import 'gallery/backgrounds/backgrounds.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // So that the first frame already has real glass and no shader is compiled later.
  await (GlassShaderRegistry.load(), Wallpapers.load()).wait;
  runApp(const GalleryApp());
}
