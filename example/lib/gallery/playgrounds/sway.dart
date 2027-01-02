/// Lets tilted glass move by itself until someone takes it in hand.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Gives [builder] a lean that sways gently, for `GlassTilt.device`. It rests while the
/// pointer or a finger is on it, for who asked for less motion, and off the screen.
class Sway extends StatefulWidget {
  const Sway({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueListenable<Offset> lean)
  builder;

  @override
  State<Sway> createState() => _SwayState();
}

class _SwayState extends State<Sway> with SingleTickerProviderStateMixin {
  final ValueNotifier<Offset> _lean = ValueNotifier<Offset>(Offset.zero);
  late final Ticker _ticker = createTicker(_tick);
  ScrollPosition? _scroll;
  bool _held = false;
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    _scroll?.removeListener(_decide);
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_decide);
    _later();
  }

  // Where it is on the screen is known once it is laid out.
  void _later() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _decide());

  bool get _seen {
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    ).overlaps(Offset.zero & MediaQuery.sizeOf(context));
  }

  void _decide() {
    if (!mounted) return;
    final bool move = !_held && !_calm && _seen;
    if (move == _ticker.isActive) return;
    if (move) {
      _ticker.start();
    } else {
      _ticker.stop();
      _lean.value = Offset.zero;
    }
  }

  void _tick(Duration time) {
    final double t = time.inMicroseconds / 1e6;
    // It sets off softly.
    _lean.value =
        Offset(
          math.sin(t * 2 * math.pi / 6),
          0.6 * math.sin(t * 2 * math.pi / 4),
        ) *
        (0.6 * math.min(t, 1));
  }

  void _hold(bool held) {
    _held = held;
    _decide();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_decide);
    _ticker.dispose();
    _lean.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _hold(true),
    onExit: (_) => _hold(false),
    child: Listener(
      onPointerDown: (_) => _hold(true),
      onPointerUp: (PointerUpEvent e) {
        if (e.kind != PointerDeviceKind.mouse) _hold(false);
      },
      onPointerCancel: (_) => _hold(false),
      child: widget.builder(context, _lean),
    ),
  );
}
