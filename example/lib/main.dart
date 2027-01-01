/// The component gallery of liquid_glass_design: every piece of the kit, live.
///
/// The portfolio that is built with it has its own entry, `portfolio.dart`.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'gallery/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaderRegistry.load(); // so the first frame already has real glass
  runApp(const GalleryApp());
}
