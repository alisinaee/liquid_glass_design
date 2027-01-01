/// Draws one of each kind of glass and background once, before a page needs it, so that the
/// graphics card has its programs ready and nothing stutters the first time it shows.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../stage/stage.dart';

/// [child], with the warming done under it, one piece a frame, where it is painted over.
class WarmUp extends StatefulWidget {
  const WarmUp({super.key, required this.child});

  final Widget child;

  @override
  State<WarmUp> createState() => _WarmUpState();
}

class _WarmUpState extends State<WarmUp> {
  int _at = 0;

  static final List<Widget> _pieces = <Widget>[
    const GlassSurface(
      borderRadius: 32,
      child: SizedBox(width: 160, height: 64),
    ),
    const GlassSurface(
      borderRadius: 24,
      spec: GlassOpticalSpec.frosted,
      child: SizedBox(width: 220, height: 160),
    ),
    const GlassMerge(
      spacing: 30,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: <Widget>[
          GlassSurface(borderRadius: 30, child: SizedBox.square(dimension: 60)),
          GlassSurface(borderRadius: 30, child: SizedBox.square(dimension: 60)),
        ],
      ),
    ),
    GlassSlider(value: 0.5, onChanged: (_) {}),
    GlassSwitch(value: true, onChanged: (_) {}),
    GlassSegmentedControl<int>(
      children: const <int, Widget>{0: Text('a'), 1: Text('b')},
      groupValue: 0,
      onValueChanged: (_) {},
    ),
    GlassChip(label: 'a', onPressed: () {}),
  ];

  void _next(Duration _) {
    if (!mounted) return;
    setState(() => _at++);
    if (_at < wallpapers.length + _pieces.length) {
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
  Widget build(BuildContext context) {
    final bool done = _at >= wallpapers.length + _pieces.length;
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: <Widget>[
        if (!done)
          Positioned(
            left: 0,
            top: 0,
            width: 360,
            height: 240,
            child: ExcludeSemantics(
              child: ExcludeFocus(
                child: IgnorePointer(
                  child: Material(
                    type: MaterialType.transparency,
                    child: StageScene(
                      wallpaper: wallpapers[_at % wallpapers.length],
                      playing: false,
                      child: Center(child: _pieces[_at % _pieces.length]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}
