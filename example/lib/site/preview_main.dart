// A private entry point: the site on grey diagonal bars instead of the rows.
import 'package:flutter/material.dart';

import 'content.dart';
import 'menu_layer.dart';
import 'site_controller.dart';
import 'site_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await SiteContent.load();
  final controller = SiteController();
  runApp(MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    routerConfig: siteRouter(
      controller,
      (context) => Material(
        type: MaterialType.transparency,
        child: SiteShell(
          controller: controller,
          content: content,
          background: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: Bars()),
              MenuLayer(
                controller: controller,
                content: content,
                titles: () {
                  final s = MediaQuery.sizeOf(context);
                  return [
                    for (var i = 0; i < 5; i++)
                      (
                        index: i,
                        label: content.menu.values.elementAt(i),
                        center: Offset(s.width / 2, s.height / 2 + (i - 2) * 90),
                        size: Size(s.width * .6, 70),
                        angle: -0.35,
                      ),
                  ];
                },
                onPoint: (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  ));
}

class Bars extends CustomPainter {
  const Bars();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFF000000), BlendMode.src);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.35);
    final r = size.longestSide;
    for (var y = -r; y < r; y += 120) {
      canvas.drawRect(Rect.fromLTWH(-r, y, r * 2, 34),
          Paint()..color = const Color(0xFF6A6A6A));
    }
  }

  @override
  bool shouldRepaint(Bars oldDelegate) => false;
}
