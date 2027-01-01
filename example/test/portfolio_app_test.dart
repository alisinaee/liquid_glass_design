// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/main.dart';

void main() {
  testWidgets('desktop viewport navigates all 4 views with zero overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioGlassApp());
    await tester.pumpAndSettle();

    expect(find.text('Ali Sinaee'), findsWidgets);
    expect(find.text('Open Glass Inspector'), findsOneWidget);

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Glass Inspector'), findsOneWidget);

    await tester.tap(find.text('Tier 3 · Accessible'));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);

    await tester.tap(find.text('Paper'));
    await tester.pumpAndSettle();
    expect(find.text('PUBLISHED PACKAGES'), findsOneWidget);

    await tester.tap(find.text('Kit'));
    await tester.pumpAndSettle();
    expect(find.text('Component Playground'), findsOneWidget);
  });

  testWidgets('mobile viewport uses floating GlassTabBar with zero overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioGlassApp());
    await tester.pumpAndSettle();

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.text('Ali Sinaee'), findsOneWidget);

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Glass Inspector'), findsOneWidget);
  });
}
