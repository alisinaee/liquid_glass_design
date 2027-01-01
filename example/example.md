# Examples

The [live catalog](https://alisinaee.github.io/liquid_glass_design/) shows every component, with code to copy. The [playground](https://alisinaee.github.io/liquid_glass_design/#/playground) sets every value of the glass, and the [example apps](https://alisinaee.github.io/liquid_glass_design/#/examples) are small complete apps. A [portfolio site](https://alisinaee.github.io/liquid_glass_design/portfolio/) built with the package is one more example.

Their code is in [`example/`](https://github.com/alisinaee/liquid_glass_design/tree/main/example) in the repository: `flutter run` opens the catalog, `flutter run -t lib/portfolio.dart` the portfolio.

## Glass you can pull, with moving light

Copy this into `lib/main.dart`. It works on every platform, also on the web.

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaderRegistry.load();
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlassLight _light = GlassLight(angleDegrees: 325, spin: 45);
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassScene(
        background: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF7C3AED)]),
          ),
          child: Center(child: FlutterLogo(size: 280)),
        ),
        child: GlassLayerGroup(
          light: _light,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _visible ? 1 : 0),
              duration: const Duration(milliseconds: 400),
              builder: (context, presence, child) => GlassSurface(
                presence: presence,
                draggable: true,
                spec: GlassOpticalSpec.iosClear,
                child: child!,
              ),
              child: const SizedBox(width: 220, height: 160),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _visible = !_visible),
        child: const Icon(Icons.visibility),
      ),
    );
  }
}
```

## Tab bar, button and sheet

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaderRegistry.load();
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Center(
        child: GlassButton(
          onPressed: () => showGlassSheet<void>(
            context: context,
            builder: (context) => const Text('A glass sheet'),
          ),
          child: Text('Open a sheet from tab ${_tab + 1}'),
        ),
      ),
      bottomNavigationBar: GlassTabBar(
        currentIndex: _tab,
        onTap: (index) => setState(() => _tab = index),
        items: const [
          GlassTabItem(label: 'Home', icon: Icon(Icons.home)),
          GlassTabItem(label: 'Profile', icon: Icon(Icons.person)),
        ],
      ),
    );
  }
}
```
