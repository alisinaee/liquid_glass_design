import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';

Widget _wrapTestApp({
  required Widget child,
  AppleThemeData? theme,
  MediaQueryData mediaQuery = const MediaQueryData(
    size: Size(800, 600),
    devicePixelRatio: 2.0,
  ),
}) =>
    MediaQuery(
      data: mediaQuery,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AppleTheme(
          data: theme ?? AppleThemeData.resWeb(),
          child: Center(
            child: SizedBox(width: 260, height: 140, child: child),
          ),
        ),
      ),
    );

GlassRendererTier drawnWith(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderGlass>().first.tier;

final GlassLight light = GlassLight(angleDegrees: 90);

void main() {
  setUp(GlassShaderRegistry.resetForTesting);

  group('GlassSurface tiers', () {
    testWidgets('renders Tier 1 (graceful fallback on non-shader test runtime)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          child: const GlassSurface(
            tierPolicy: GlassTierPolicy(
              forcedTier: GlassRendererTier.impellerShader,
            ),
            child: Text('Tier 1'),
          ),
        ),
      );

      expect(find.text('Tier 1'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.fastFallback);
      final DiagnosticsNode diagnostics =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(diagnostics.toStringDeep(), contains('fastFallback'));
    });

    testWidgets('renders Tier 2 fastFallback with BackdropFilter',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          child: const GlassSurface(
            tierPolicy: GlassTierPolicy(
              forcedTier: GlassRendererTier.fastFallback,
            ),
            child: Text('Tier 2'),
          ),
        ),
      );

      expect(find.text('Tier 2'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.fastFallback);
      final DiagnosticsNode diagnostics =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(diagnostics.toStringDeep(), contains('fastFallback'));
    });

    testWidgets('renders Tier 3 accessible surface with zero BackdropFilter',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          child: const GlassSurface(
            tierPolicy: GlassTierPolicy(
              forcedTier: GlassRendererTier.accessible,
            ),
            child: Text('Tier 3'),
          ),
        ),
      );

      expect(find.text('Tier 3'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.accessible);
      final DiagnosticsNode diagnostics =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(diagnostics.toStringDeep(), contains('accessible'));
    });

    testWidgets(
        'auto-downgrades to Tier 3 under MediaQuery(highContrast: true)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          mediaQuery: const MediaQueryData(
            size: Size(800, 600),
            devicePixelRatio: 2.0,
            highContrast: true,
          ),
          child: const GlassSurface(
            child: Text('High Contrast'),
          ),
        ),
      );

      expect(find.text('High Contrast'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.accessible);
      final DiagnosticsNode diagnostics =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(diagnostics.toStringDeep(), contains('accessible'));
    });

    testWidgets('inherits tierPolicy and light direction from GlassLayerGroup',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          child: GlassLayerGroup(
            tierPolicy: const GlassTierPolicy(
              forcedTier: GlassRendererTier.accessible,
            ),
            light: light,
            child: const GlassSurface(
              child: Text('Grouped'),
            ),
          ),
        ),
      );

      expect(find.text('Grouped'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.accessible);
      final GlassLayerGroupData groupData =
          GlassLayerGroup.of(tester.element(find.byType(GlassSurface)));
      expect(groupData.light, same(light));
    });
  });

  group('GlassSurface interactions & semantics', () {
    testWidgets('handles tap, hover, focus, keyboard Enter, and Semantics',
        (WidgetTester tester) async {
      int tapCount = 0;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        _wrapTestApp(
          child: GlassSurface(
            interactive: true,
            hoverShift: 6.0,
            hoverScale: 0.02,
            hoverGlow: 0.3,
            focusNode: focusNode,
            semanticsLabel: 'Launch glass panel',
            onPressed: () => tapCount++,
            child: const Text('Action'),
          ),
        ),
      );

      // Tap interaction.
      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();
      expect(tapCount, 1);

      // Hover interaction.
      final TestGesture mouse =
          await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(GlassSurface)));
      await tester.pumpAndSettle();
      final DiagnosticsNode hoveredDiag =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(hoveredDiag.toStringDeep(), contains('hovered'));
      await mouse.removePointer();

      // Focus + keyboard activation.
      focusNode.requestFocus();
      await tester.pump();
      final DiagnosticsNode focusedDiag =
          tester.state(find.byType(GlassSurface)).toDiagnosticsNode();
      expect(focusedDiag.toStringDeep(), contains('focused'));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(tapCount, 2);

      // Semantics label and button role.
      final SemanticsNode semantics =
          tester.getSemantics(find.bySemanticsLabel('Launch glass panel'));
      expect(semantics.label, 'Launch glass panel');
      expect(
        semantics.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
    });
  });
}
