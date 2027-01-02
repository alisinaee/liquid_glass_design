/// What the pieces carry once they have become parts of a screen, and then a title.
library;

import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import 'film.dart';
import 'look.dart';

/// The size each content is drawn at, in design units.
Size partSize(Part part, {required bool wide}) => switch (part) {
  Part.card => wide ? const Size(268, 330) : const Size(308, 160),
  Part.toggle => const Size(142, 74),
  Part.tabs => wide ? const Size(320, 66) : const Size(286, 64),
  Part.player => wide ? const Size(320, 98) : const Size(308, 86),
  Part.dial => const Size(126, 126),
  Part.liquid => wide ? const Size(262, 132) : const Size(296, 108),
  Part.glass => wide ? const Size(232, 132) : const Size(296, 108),
  Part.design => wide ? const Size(278, 132) : const Size(296, 108),
  Part.none => const Size(1, 1),
};

Widget partContent(Part part, Color ink, {required bool wide}) {
  final Color dim = ink.withValues(alpha: 0.62);
  Text over(String text) => Text(
    text,
    maxLines: 1,
    style: type(10, weight: 600, color: dim, spacing: 2.2, height: 1.2),
  );
  Widget word(String text) => Center(
    child: Text(
      text,
      maxLines: 1,
      style: type(
        wide ? 64 : 60,
        weight: 600,
        color: ink,
        height: 1.05,
        spacing: -2.4,
      ),
    ),
  );
  Widget line(double at, {double width = double.infinity}) => SizedBox(
    width: width,
    height: 14,
    child: CustomPaint(painter: _LinePainter(at, ink)),
  );
  return switch (part) {
    Part.none => const SizedBox.shrink(),
    Part.liquid => word('Liquid'),
    Part.glass => word('Glass'),
    Part.design => word('Design'),
    Part.card => Padding(
      padding: EdgeInsets.fromLTRB(26, wide ? 34 : 20, 26, wide ? 34 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          over('KEY LIGHT'),
          const Spacer(),
          Text(
            '5600 K',
            maxLines: 1,
            style: type(
              wide ? 54 : 40,
              weight: 300,
              color: ink,
              height: 1.05,
              spacing: -1.6,
            ),
          ),
          Text(
            'Softbox, 40 degrees left',
            maxLines: 1,
            style: type(13, color: dim, height: 1.4),
          ),
          const Spacer(),
          SizedBox(
            height: wide ? 60 : 24,
            width: double.infinity,
            child: CustomPaint(painter: _MeterPainter(ink)),
          ),
        ],
      ),
    ),
    Part.player => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 28,
              color: ink.computeLuminance() > 0.5
                  ? const Color(0xFF0A0A0C)
                  : const Color(0xFFFFFFFF),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Slow Light',
                  maxLines: 1,
                  style: type(15, weight: 600, color: ink, height: 1.3),
                ),
                Text(
                  'Studio session',
                  maxLines: 1,
                  style: type(12, color: dim, height: 1.3),
                ),
                const SizedBox(height: 4),
                line(0.38),
              ],
            ),
          ),
        ],
      ),
    ),
    Part.toggle => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              'Fill',
              maxLines: 1,
              style: type(16, weight: 600, color: ink),
            ),
          ),
          Container(
            width: 52,
            height: 30,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: amber,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const SizedBox.square(
              dimension: 24,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    Part.tabs => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        for (final (int i, IconData icon) in const <IconData>[
          Icons.camera_rounded,
          Icons.wb_iridescent_rounded,
          Icons.layers_rounded,
          Icons.tune_rounded,
        ].indexed)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 24, color: i == 0 ? ink : dim),
              const SizedBox(height: 5),
              SizedBox(
                width: 4,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == 0 ? amber : const Color(0x00000000),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
    Part.dial => CustomPaint(
      painter: _DialPainter(ink),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text('f 1.4', style: type(24, weight: 300, color: ink, height: 1.1)),
          const SizedBox(height: 2),
          over('IRIS'),
        ],
      ),
    ),
  };
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.at, this.ink);

  final double at;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final Paint line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: 0.25);
    canvas.drawLine(Offset(2, y), Offset(size.width - 2, y), line);
    canvas.drawLine(
      Offset(2, y),
      Offset(size.width * at, y),
      line..color = ink,
    );
    canvas.drawCircle(Offset(size.width * at, y), 5, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.at != at || old.ink != ink;
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const List<double> bars = <double>[
      0.2, 0.28, 0.35, 0.5, 0.62, 0.8, 0.94, 1, 0.9, 0.74, 0.66, 0.5, //
      0.42, 0.38, 0.3, 0.22, 0.26, 0.18, 0.14, 0.1,
    ];
    final double step = size.width / bars.length;
    for (int i = 0; i < bars.length; i++) {
      final double h = size.height * bars[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * step, size.height - h, step * 0.45, h),
          const Radius.circular(2),
        ),
        Paint()
          ..color = i == 7 ? amber : ink.withValues(alpha: i < 7 ? 0.8 : 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) => old.ink != ink;
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect ring = (Offset.zero & size).deflate(14);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = ink.withValues(alpha: 0.2);
    canvas.drawArc(ring, 2.36, 4.71, false, line);
    canvas.drawArc(ring, 2.36, 3.1, false, line..color = amber);
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.ink != ink;
}
