/// What the example apps have in common: the way back on a phone, their look and their springs.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';

/// Where an app runs. [back] is there when it fills the screen of a phone.
class AppHost extends InheritedWidget {
  const AppHost({super.key, required this.back, required super.child});

  final VoidCallback? back;

  static VoidCallback? backOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppHost>()?.back;

  @override
  bool updateShouldNotify(AppHost old) => (old.back == null) != (back == null);
}

/// The theme of an app: the glass is clear enough to show what bends under it.
AppleThemeData appTheme(Brightness brightness) {
  final bool dark = brightness == Brightness.dark;
  final AppleThemeData base = dark
      ? AppleThemeData.dark()
      : AppleThemeData.light();
  return base.copyWith(
    glass: base.glass.copyWith(
      blurSigma: 8,
      rimBlurSigma: 1,
      tint: dark ? -0.5 : 0.6,
      shadowOpacity: dark ? 0.45 : 0.16,
    ),
  );
}

/// The frame of an app: its theme and its text style.
class AppSurface extends StatelessWidget {
  const AppSurface({super.key, required this.brightness, required this.child});

  final Brightness brightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = appTheme(brightness);
    return AppleTheme(
      data: theme,
      child: DefaultTextStyle(
        style: type(15, color: theme.colors.label, height: 1.3),
        child: IconTheme(
          data: IconThemeData(color: theme.colors.label, size: 22),
          child: child,
        ),
      ),
    );
  }
}

/// Moves a value with a spring of the site, from where it is and with the speed it has.
extension SpringTo on AnimationController {
  void springTo(
    BuildContext context,
    double to, {
    Springy spring = Motion.standard,
    double? velocity,
  }) {
    final double speed = velocity ?? (isAnimating ? this.velocity : 0);
    if (Motion.calm(context)) {
      value = to;
      return;
    }
    // A spring ends near its goal; what hides at rest needs it to be exactly there.
    animateWith(spring.run(value, to, velocity: speed)).then((_) => value = to);
  }
}

/// A round control: plain, for what lies on glass already.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 44,
    this.iconSize = 24,
    this.fill,
    this.color,
    this.selected,
    this.focusNode,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? fill;
  final Color? color;
  final bool? selected;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: GlassPressable(
      onPressed: onPressed,
      semanticsLabel: label,
      radius: Round.pill,
      minSize: size,
      fill: fill,
      selected: selected,
      focusNode: focusNode,
      child: Icon(icon, size: iconSize, color: color),
    ),
  );
}

/// The way back of an app that fills a phone: one round glass, above the app's own content.
class BackGlass extends StatelessWidget {
  const BackGlass({super.key, this.presence = 1});

  final double presence;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? back = AppHost.backOf(context);
    if (back == null || presence <= 0) return const SizedBox();
    return GlassSurface(
      borderRadius: Round.pill,
      presence: presence,
      child: RoundButton(
        icon: Icons.arrow_back_rounded,
        label: 'Back to the examples',
        onPressed: back,
      ),
    );
  }
}

/// `4:07` of a number of seconds.
String clockText(double seconds) {
  final int s = seconds.floor();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
