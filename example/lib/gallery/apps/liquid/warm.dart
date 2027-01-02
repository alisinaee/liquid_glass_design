/// Draws what the other scenes will show once at the start, so that no change of scene has to
/// lay out letters and icons or wait for the graphics card to make a program.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'content.dart';
import 'scenes.dart';

/// [child], which has to cover all of it, with the warming done underneath, one content a
/// frame.
class WarmLiquid extends StatefulWidget {
  const WarmLiquid({super.key, required this.blur, required this.child});

  /// The blur behind the cards.
  final double blur;

  final Widget child;

  @override
  State<WarmLiquid> createState() => _WarmLiquidState();
}

class _WarmLiquidState extends State<WarmLiquid> {
  static final List<Content> _contents = <Content>[
    for (final Content c in Content.values)
      if (c != Content.none && c != Content.tabs) c,
  ];

  final LiquidModel _model = LiquidModel();
  // Half way in, as the parts of a card are while they rise.
  final ValueNotifier<double> _reveal = ValueNotifier<double>(0.6);
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  int _at = 0;

  bool get _done => _at >= _contents.length;

  void _next(Duration _) {
    if (!mounted) return;
    setState(() => _at++);
    if (!_done) {
      SchedulerBinding.instance
        ..addPostFrameCallback(_next)
        ..scheduleFrame();
    }
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(_next);
  }

  @override
  void dispose() {
    _model.dispose();
    _reveal.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      if (!_done)
        Align(
          alignment: Alignment.topLeft,
          child: ExcludeSemantics(
            child: ExcludeFocus(
              child: IgnorePointer(
                child: TickerMode(
                  enabled: false,
                  // The blur that the picture behind the cards has.
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: widget.blur * 0.47,
                      sigmaY: widget.blur * 0.47,
                    ),
                    child: SizedBox.fromSize(
                      size: const Size(360, 440), // Room for any of them.
                      child: Reveal(
                        value: _reveal,
                        child: KeyedSubtree(
                          key: ValueKey<int>(_at),
                          child: buildContent(
                            _contents[_at],
                            _model,
                            go: (Scene _) {},
                            toggle: (String _, BuildContext _) {},
                            time: _time,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      // Keeps its place when the warming is taken away.
      KeyedSubtree(key: const ValueKey<String>('liquid'), child: widget.child),
    ],
  );
}
