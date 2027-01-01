import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/src/engine/glass_scene.dart';

class _Probe extends SingleChildRenderObjectWidget {
  const _Probe({super.key}) : super(child: const SizedBox(width: 100, height: 50));

  @override
  RenderProxyBox createRenderObject(BuildContext context) => RenderProxyBox();
}

void main() {
  testWidgets('a scene takes pictures of the parts its glass looks at', (
    WidgetTester tester,
  ) async {
    final GlobalKey probe = GlobalKey();
    late GlassBackdrop backdrop;
    await tester.pumpWidget(
      MaterialApp(
        home: GlassScene(
          background: const ColoredBox(color: Colors.blue),
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (BuildContext context) {
                backdrop = GlassScene.maybeOf(context)!;
                return _Probe(key: probe);
              },
            ),
          ),
        ),
      ),
    );
    final Object glass = probe.currentContext!.findRenderObject()!;
    backdrop.want(glass, 4);
    await tester.pump();

    final GlassShot shot = backdrop.shotFor(4)!;
    // The glass, and around it as far as it looks, but not the whole of 800 by 600.
    expect(shot.area, const Rect.fromLTRB(0, 0, 174, 124));
    expect(shot.image.width, (174 * shot.scale).ceil());
    backdrop.forget(glass);
  });
}
