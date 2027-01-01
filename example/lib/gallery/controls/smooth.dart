import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'controls.dart';

/// Shows [values] on a spring: numbers and colours that change slide to where they go and
/// never jump. Only what [builder] builds is built again.
class SmoothValues extends StatefulWidget {
  const SmoothValues({super.key, required this.values, required this.builder});

  final Values values;
  final Widget Function(BuildContext context, Values values) builder;

  @override
  State<SmoothValues> createState() => _SmoothValuesState();
}

class _SmoothValuesState extends State<SmoothValues>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t;
  late Values _from = widget.values;
  late Values _to = widget.values;

  Values get _now {
    final double t = _t.value;
    return Values(<String, Object>{
      for (final MapEntry<String, Object> e in _to.map.entries)
        e.key: switch ((e.value, _from.map[e.key])) {
          // The spring overshoots: a size on its way to 0 must not go below it.
          (final double to, final double from) when to >= 0 && from >= 0 =>
            math.max(0, from + (to - from) * t).toDouble(),
          (final double to, final double from) => from + (to - from) * t,
          (final int to, final int from) when to != 0 && from != 0 =>
            Color.lerp(Color(from), Color(to), t.clamp(0, 1))!.toARGB32(),
          _ => e.value,
        },
    });
  }

  @override
  void initState() {
    super.initState();
    _t = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void didUpdateWidget(SmoothValues old) {
    super.didUpdateWidget(old);
    if (widget.values == _to) return;
    _from = _now;
    _to = widget.values;
    if (Motion.calm(context)) {
      _t.value = 1;
    } else {
      _t
        ..value = 0
        ..animateWith(Motion.micro.run(0, 1));
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (BuildContext context, _) =>
        widget.builder(context, _t.isAnimating ? _now : _to),
  );
}
