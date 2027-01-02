/// Glass Calendar as an app of its own: `flutter run -t lib/calendar.dart`.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'gallery/apps/calendar/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // So that the first frame already has real glass.
  await GlassShaderRegistry.load();
  runApp(const GlassCalendar());
}

class GlassCalendar extends StatelessWidget {
  const GlassCalendar({super.key, this.store, this.now});

  final CalendarStore? store;
  final DateTime Function()? now;

  static ThemeData _theme(Brightness brightness) => ThemeData(
    brightness: brightness,
    fontFamily: 'Roboto',
    colorSchemeSeed: const Color(0xFFD93A34),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Glass Calendar',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: CalendarApp(
      store: store,
      now: now,
      // A Mac keeps its own buttons in the corner of the window.
      chrome: !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS
          ? WindowChrome.system
          : WindowChrome.none,
    ),
  );
}
