/// https://alisinaee.github.io, rebuilt in Flutter to show what liquid_glass_design can do.
/// One of the live examples of the gallery in `main.dart`.
///
/// The rows in the back are one [CustomPaint]. Every box and the bar on top of them are pieces
/// of [GlassSurface], see `site/glass_box.dart`.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'lanes/lanes_view.dart';
import 'site/browser_back_stub.dart'
    if (dart.library.js_interop) 'site/browser_back_web.dart';
import 'site/content.dart';
import 'site/glass_box.dart';
import 'site/look.dart';
import 'site/menu_layer.dart' as menu;
import 'site/site_controller.dart';
import 'site/site_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (SiteContent content, String json, _) = await (
    SiteContent.load(),
    rootBundle.loadString('assets/content.json'),
    GlassShaderRegistry.load(), // so the first frame already has real glass
  ).wait;
  await loadPortfolioFonts();
  runApp(
    PortfolioApp(
      content: content,
      json: jsonDecode(json) as Map<String, dynamic>,
    ),
  );
}

/// The fonts of the portfolio. Loaded here and not by the engine, so that the gallery, which is
/// built from the same package, does not load them.
Future<void> loadPortfolioFonts() => Future.wait(<Future<void>>[
  for (final String family in const <String>[
    'Geist',
    'GoogleSans',
    'SNPro',
    'BigShoulders',
    'MonaSansWide',
    'MonaSans',
  ])
    (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load(),
]);

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key, required this.content, required this.json});

  final SiteContent content;
  final Map<String, dynamic> json;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  final SiteController _site = SiteController();
  late final LanesController _lanes = LanesController(content: widget.json);
  late final GlassLight _light = GlassLight(
    angleDegrees: _look('lightAngle', 325),
    spin: _look('lightSpin', 90),
  );
  late final RouterConfig<Object> _router = siteRouter(_site, _page);
  double _lane = 0;

  double _look(String key, double usual) =>
      ((widget.json['look'] as Map<String, dynamic>)[key] as num?)
          ?.toDouble() ??
      usual;

  @override
  void initState() {
    super.initState();
    _site.addListener(_turn);
    // Phones that share their tilt without asking move the light like real
    // glass would.
    browserTilt((double gamma) {
      if (mounted) _turned(clampDouble(gamma / 50, -0.7, 0.7));
    });
  }

  /// The light turns by up to about 50 degrees, and the rows lean with it.
  void _turned(double turned) {
    _lanes.tilt(turned);
    _light.lean = turned * _look('follow', 60) / 100 * 1.4;
  }

  @override
  void dispose() {
    _site.removeListener(_turn);
    _lanes.dispose();
    super.dispose();
  }

  // The light and the rows lean towards the mouse.
  void _lean(PointerEvent e) {
    if (e.kind != PointerDeviceKind.mouse) return;
    _turned(e.position.dx / MediaQuery.sizeOf(context).width - 0.5);
  }

  void _turn() => _lanes.show(SceneId.values.byName(_site.scene.name));

  // Larger rows need a wider blur, and how large they are is known after the first layout.
  void _measure(bool calm) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _lanes.calm = calm;
    if (_lanes.laneHeight > 0 && _lanes.laneHeight != _lane) {
      setState(() => _lane = _lanes.laneHeight);
    }
  });

  Widget _page(BuildContext context) {
    _measure(MediaQuery.disableAnimationsOf(context));
    final MediaQueryData media = MediaQuery.of(context);
    final SiteLook look = SiteLook(
      widget.content.look,
      media.size,
      media.padding.top,
      media.padding.bottom,
    );
    return Material(
      type: MaterialType.transparency,
      child: Listener(
        onPointerHover: _lean,
        onPointerMove: _lean,
        onPointerSignal: (PointerSignalEvent e) {
          if (e is PointerScrollEvent) {
            _lanes.boost(e.scrollDelta.dx + e.scrollDelta.dy);
          }
        },
        child: GlassScene(
          background: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (TapUpDetails d) =>
                _site.follow(_lanes.linkAt(d.localPosition) ?? ''),
            child: LanesView(controller: _lanes),
          ),
          child: GlassLayerGroup(
            light: _light,
            child: GlassLook(
              lane: _lane == 0 ? 148 : _lane,
              float: _look('float', 5),
              stretch: _look('flex', 300) / 100,
              box: math.min(look.heroWidth, look.vh - look.top - 20),
              child: SiteShell(
                controller: _site,
                content: widget.content,
                background: menu.MenuLayer(
                  controller: _site,
                  content: widget.content,
                  onPoint: _lanes.point,
                  laneAt: _lanes.menuIndexAt,
                  titles: () => <menu.MenuTitle>[
                    for (final MenuTitle t in _lanes.menuTitles)
                      (
                        index: t.index,
                        label: t.label,
                        center: t.center,
                        size: t.size,
                        angle: t.angle,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Ali Sinaee',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    routerConfig: _router,
  );
}
