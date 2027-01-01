/// Spreads the building of heavy parts over frames, so that a page that comes in does not
/// build everything in its first one.
library;

import 'dart:collection';

import 'package:flutter/widgets.dart';

/// [child] in its turn, one part a frame in the order they were asked for, and
/// [placeholder] until then. Both must have the same size.
class Later extends StatefulWidget {
  const Later({super.key, required this.placeholder, required this.builder});

  final Widget placeholder;
  final WidgetBuilder builder;

  /// Tests that want whole pages in one frame turn this off.
  @visibleForTesting
  static bool enabled = true;

  @override
  State<Later> createState() => _LaterState();
}

class _LaterState extends State<Later> {
  static final Queue<_LaterState> _waiting = Queue<_LaterState>();
  static bool _asked = false;

  late bool _here = !Later.enabled;

  static void _ask() {
    if (_asked || _waiting.isEmpty) return;
    _asked = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _asked = false;
        if (_waiting.isNotEmpty) {
          final _LaterState next = _waiting.removeFirst();
          next.setState(() => next._here = true);
        }
        _ask();
      })
      ..scheduleFrame();
  }

  @override
  void initState() {
    super.initState();
    if (_here) return;
    _waiting.add(this);
    _ask();
  }

  @override
  void dispose() {
    _waiting.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _here ? widget.builder(context) : widget.placeholder;
}
