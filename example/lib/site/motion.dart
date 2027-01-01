// How the stylesheet of the site moves things: its curves, and its transitions.
import 'package:flutter/widgets.dart';

/// `cubic-bezier` of CSS "ease", the easing of every colour transition of the site.
const Curve kEase = Curves.ease;

/// CSS `linear()`: straight lines between points of (time, value).
class LinearCurve extends Curve {
  const LinearCurve(this.stops);
  final List<(double, double)> stops;

  @override
  double transformInternal(double t) {
    var i = 1;
    while (i < stops.length - 1 && stops[i].$1 < t) {
      i++;
    }
    final (a, from) = stops[i - 1];
    final (b, to) = stops[i];
    return b == a ? to : from + (to - from) * (t - a) / (b - a);
  }
}

/// `--spring`. Stops without a time of their own stand evenly between their neighbours.
const LinearCurve kSpring = LinearCurve([
  (0, 0),
  (.0105, .009),
  (.021, .035),
  (.036, .141),
  (.067, .281),
  (.129, .723),
  (.167, .938),
  (.186, 1.017),
  (.205, 1.077),
  (.224, 1.121),
  (.243, 1.149),
  (.257, 1.159),
  (.271, 1.163),
  (.285, 1.161),
  (.299, 1.154),
  (.328, 1.129),
  (.396, 1.051),
  (.431, 1.017),
  (.4573, .991),
  (.51, .977),
  (.538, .974),
  (.571, .975),
  (.698, .997),
  (.769, 1.003),
  (.838, 1.004),
  (1, 1),
]);

/// `--slide` of the switch.
const LinearCurve kSlide = LinearCurve([
  (0, 0),
  (.06, .12),
  (.15, .46),
  (.25, .78),
  (.34, .96),
  (.42, 1.045),
  (.48, 1.06),
  (.60, 1.035),
  (.74, 1.004),
  (.84, .995),
  (1, 1),
]);

/// `transition: x <ms> <curve>`: runs from where it is to 1 when [on], and back.
class Eased extends StatelessWidget {
  const Eased(
    this.on, {
    super.key,
    this.ms = 200,
    this.curve = kEase,
    required this.builder,
    this.child,
  });
  final bool on;
  final int ms;
  final Curve curve;
  final Widget Function(BuildContext context, double t, Widget? child) builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(end: on ? 1 : 0),
    duration: Duration(
      milliseconds: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
          ? 0
          : ms,
    ),
    curve: curve,
    builder: builder,
    child: child,
  );
}
