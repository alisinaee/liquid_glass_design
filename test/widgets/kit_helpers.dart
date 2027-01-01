import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Pumps [child] in an app with a Navigator, shortcuts and a theme.
Future<void> pumpKit(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.dark,
  TextDirection direction = TextDirection.ltr,
  double width = 800,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 640);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    AppleTheme(
      data: brightness == Brightness.dark ? AppleThemeData.dark() : AppleThemeData.light(),
      child: WidgetsApp(
        color: const Color(0xFF0A84FF),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
        builder: (BuildContext context, Widget? app) =>
            Directionality(textDirection: direction, child: app!),
        home: Center(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
