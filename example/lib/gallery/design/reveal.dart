import 'package:flutter/material.dart';

import 'tokens.dart';

/// The pages whose parts have arrived once already.
final Set<String> _arrived = <String>{};

/// Lets a part of a page arrive, a little after the part before it, once in a session for
/// each [page].
///
/// [order] is its place in the stagger. With animations turned off it is simply there.
class Reveal extends StatefulWidget {
  const Reveal({super.key, this.order = 0, this.page, required this.child});

  final int order;
  final String? page;
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final int _wait =
      Motion.stagger.inMilliseconds * widget.order.clamp(0, 5);
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _wait + Motion.base.inMilliseconds),
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _in,
    curve: Interval(
      _wait / (_wait + Motion.base.inMilliseconds),
      1,
      curve: Motion.ease,
    ),
  );

  @override
  void initState() {
    super.initState();
    final String? id = widget.page == null
        ? null
        : '${widget.page} ${widget.order}';
    if (id != null && !_arrived.add(id)) {
      _in.value = 1;
    } else {
      _in.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.calm(context)) _in.value = 1;
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  // Moved and not faded: a fade puts glass into a layer of its own, which hides from it what
  // lies behind.
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (BuildContext context, Widget? child) => Transform.translate(
      offset: Offset(0, 12 * (1 - _t.value)),
      child: Opacity(opacity: _t.value, child: child),
    ),
    child: widget.child,
  );
}
