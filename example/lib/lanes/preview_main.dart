// Shows only the rows, to compare them with the site. Not part of the app.
//   ?scene=menu     opens a place
//   ?hud=1          prints frame and paint times every two seconds
// Keys 1..8 go to a place, the wheel boosts the home scene.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:ui' show FramePhase;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'lanes_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content =
      jsonDecode(await rootBundle.loadString('assets/content.json'))
          as Map<String, dynamic>;
  final lanes = LanesController(content: content);
  final query = Uri.base.queryParameters;
  final scene = SceneId.values.asNameMap()[query['scene']] ?? SceneId.home;
  lanes.calm = query['calm'] != null;
  lanes.show(scene);
  if (query['hud'] != null) _measure(lanes);

  HardwareKeyboard.instance.addHandler((event) {
    final n = int.tryParse(event.character ?? '');
    if (n == null || n < 1 || n > SceneId.values.length) return false;
    lanes.show(SceneId.values[n - 1]);
    return true;
  });

  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Listener(
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) {
            lanes.boost(e.scrollDelta.dx + e.scrollDelta.dy);
          }
        },
        onPointerUp: (e) {
          final index = lanes.menuIndexAt(e.localPosition);
          if (index != null) {
            lanes.show(SceneId.values[SceneId.about.index + index]);
          } else if (lanes.linkAt(e.localPosition) case final link?) {
            print('link: $link');
          }
        },
        child: LanesView(controller: lanes),
      ),
    ),
  );
}

void _measure(LanesController lanes) {
  final paints = <int>[];
  final build = <int>[], raster = <int>[], starts = <int>[];
  lanes.onPaintTime = (d) => paints.add(d.inMicroseconds);
  SchedulerBinding.instance.addTimingsCallback((timings) {
    for (final t in timings) {
      build.add(t.buildDuration.inMicroseconds);
      raster.add(t.rasterDuration.inMicroseconds);
      starts.add(t.timestampInMicroseconds(FramePhase.vsyncStart));
    }
    if (starts.length < 100) return;
    String stat(List<int> list) {
      final s = [...list]..sort();
      final mean = s.fold(0, (a, b) => a + b) / s.length;
      return '${(mean / 1000).toStringAsFixed(2)}'
          '/${(s[s.length * 95 ~/ 100] / 1000).toStringAsFixed(2)}';
    }

    final fps = (starts.length - 1) * 1e6 / (starts.last - starts.first);
    print(
      'TIMES ms mean/p95: paint ${stat(paints)} build ${stat(build)} '
      'raster ${stat(raster)} fps ${fps.toStringAsFixed(1)} '
      'strips ${lanes.field.strips.length} '
      '${lanes.field.strips.bytes >> 20}MB',
    );
    for (final l in [paints, build, raster, starts]) {
      l.clear();
    }
  });
}
