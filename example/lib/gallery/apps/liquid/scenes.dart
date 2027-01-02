/// Where the twelve pieces of the liquid are in each scene, for any size of screen.
library;

import 'dart:math' as math;
import 'dart:ui' show Rect, Size, Offset;

import 'simulation.dart';

/// The screens the liquid turns into.
enum Scene {
  drops('Drops'),
  home('Home'),
  player('Player'),
  controls('Controls');

  const Scene(this.label);
  final String label;
}

/// What lies on a piece.
enum Content {
  none,
  tabs,
  clock,
  music,
  house,
  dock,
  now,
  previous,
  play,
  next,
  toggles,
  brightness,
  volume,
}

/// The layout of one scene: the goals of the pieces and the boxes of its cards.
class Layout {
  Layout(this.goals, this.size);

  final List<Goal> goals;
  final Size size;
}

// The drops of the first scene: place as a share of the room, and size.
const List<(double, double, double, int)> _drops =
    <(double, double, double, int)>[
      (0.28, 0.23, 112, 0),
      (0.54, 0.29, 78, 0x3800C8FF),
      (0.74, 0.15, 64, 0),
      (0.70, 0.52, 124, 0),
      (0.24, 0.50, 72, 0x40FF4F81),
      (0.43, 0.62, 92, 0),
      (0.20, 0.77, 96, 0x38FFB020),
      (0.72, 0.80, 76, 0),
      (0.48, 0.44, 56, 0),
      (0.84, 0.35, 58, 0x38A070FF),
      (0.50, 0.85, 52, 0),
    ];

/// The glass of the cards is darker, so that white text reads.
const int cardTint = 0xA60B0A22;

/// The height of the pill that switches the scenes.
const double pillHeight = 56;

/// The box of the pill: at the bottom.
Rect pillRect(Size size, {double bottom = 16}) {
  final double w = math.min(372, size.width - 24);
  return Rect.fromLTWH(
    (size.width - w) / 2,
    size.height - bottom - pillHeight,
    w,
    pillHeight,
  );
}

/// The goals of [scene] in a room of [size]. [top] is kept free for buttons.
Layout layoutScene(
  Scene scene,
  Size size, {
  double top = 64,
  double bottom = 16,
}) {
  final Rect pill = pillRect(size, bottom: bottom);
  final List<Goal?> goals = List<Goal?>.filled(pieceCount, null);
  goals[0] = _card(
    pill,
    Content.tabs,
    radius: pillHeight / 2,
    tint: 0x800B0A22,
  );
  final Rect room = Rect.fromLTRB(0, top, size.width, pill.top - 12);
  if (scene == Scene.drops) {
    final double k = (math.min(size.width, size.height) / 390).clamp(0.9, 1.5);
    for (int i = 0; i < _drops.length; i++) {
      final (double x, double y, double d, int tint) = _drops[i];
      goals[i + 1] = Goal.drop(
        room.left + room.width * x,
        room.top + room.height * y,
        d * k,
        tint: tint,
      );
    }
    return Layout(goals.cast<Goal>(), size);
  }

  final List<Rect> cards = <Rect>[];
  void put(
    int i,
    Rect r,
    Content content, {
    double radius = 34,
    int tint = cardTint,
    int order = 0,
  }) {
    cards.add(r);
    goals[i] = _card(
      r,
      content,
      radius: radius,
      tint: tint,
      delay: 0.24 + order * 0.08,
    );
  }

  final bool wide = size.width >= 720;
  const double gap = 28;
  final Offset mid = Offset(size.width / 2, room.center.dy);
  final double w = math.min(360, size.width - 32);
  switch (scene) {
    case Scene.drops:
      break;
    case Scene.home:
      if (wide) {
        final double h = math.min(340, room.height - 72 - gap - 24);
        const double left = 420, right = 270, between = 32;
        final double x = mid.dx - (left + gap + right) / 2;
        final double y = mid.dy - (h + gap + 72) / 2;
        final double half = (h - between) / 2;
        put(1, Rect.fromLTWH(x, y, left, h), Content.clock, radius: 44);
        put(
          2,
          Rect.fromLTWH(x + left + gap, y, right, half),
          Content.music,
          order: 1,
        );
        put(
          3,
          Rect.fromLTWH(x + left + gap, y + half + between, right, half),
          Content.house,
          order: 2,
        );
        put(
          4,
          Rect.fromLTWH(mid.dx - 170, y + h + gap, 340, 72),
          Content.dock,
          radius: 36,
          order: 3,
        );
      } else {
        final double hero = (room.height - 2 * gap - 72 - 16) * 0.58;
        final double h1 = hero.clamp(150.0, 220.0);
        final double h2 = (room.height - 2 * gap - 72 - 16 - h1).clamp(
          118.0,
          150.0,
        );
        final double y = mid.dy - (h1 + h2 + 72 + 2 * gap) / 2;
        final double x = mid.dx - w / 2, half = (w - 30) / 2;
        put(1, Rect.fromLTWH(x, y, w, h1), Content.clock, radius: 40);
        put(
          2,
          Rect.fromLTWH(x, y + h1 + gap, half, h2),
          Content.music,
          order: 1,
        );
        put(
          3,
          Rect.fromLTWH(x + half + 30, y + h1 + gap, half, h2),
          Content.house,
          order: 2,
        );
        put(
          4,
          Rect.fromLTWH(x + 12, y + h1 + h2 + 2 * gap, w - 24, 72),
          Content.dock,
          radius: 36,
          order: 3,
        );
      }
    case Scene.player:
      final double cw = wide ? 400 : w;
      final double ch = math.min(wide ? 470 : 440, room.height - 76 - gap - 16);
      final double y = mid.dy - (ch + gap + 76) / 2;
      put(
        2,
        Rect.fromLTWH(mid.dx - cw / 2, y, cw, ch),
        Content.now,
        radius: 44,
      );
      final double cy = y + ch + gap + 38;
      put(
        1,
        Rect.fromCircle(center: Offset(mid.dx - 98, cy), radius: 30),
        Content.previous,
        order: 1,
      );
      put(
        3,
        Rect.fromCircle(center: Offset(mid.dx, cy), radius: 38),
        Content.play,
        order: 2,
      );
      put(
        4,
        Rect.fromCircle(center: Offset(mid.dx + 98, cy), radius: 30),
        Content.next,
        order: 3,
      );
    case Scene.controls:
      if (wide) {
        final double h = math.min(340, room.height - 32);
        const double left = 340, slim = 130;
        final double x = mid.dx - (left + 2 * slim + 2 * gap) / 2,
            y = mid.dy - h / 2;
        put(1, Rect.fromLTWH(x, y, left, h), Content.toggles, radius: 44);
        put(
          3,
          Rect.fromLTWH(x + left + gap, y, slim, h),
          Content.brightness,
          radius: 52,
          order: 1,
        );
        put(
          2,
          Rect.fromLTWH(x + left + slim + 2 * gap, y, slim, h),
          Content.volume,
          radius: 52,
          order: 2,
        );
      } else {
        const double th = 216;
        final double sh = math.min(290, room.height - th - gap - 24);
        final double y = mid.dy - (th + gap + sh) / 2;
        final double slim = (w - gap) / 2;
        final double x = mid.dx - w / 2;
        put(1, Rect.fromLTWH(x, y, w, th), Content.toggles, radius: 40);
        put(
          3,
          Rect.fromLTWH(x, y + th + gap, slim, sh),
          Content.brightness,
          radius: 52,
          order: 1,
        );
        put(
          2,
          Rect.fromLTWH(x + slim + gap, y + th + gap, slim, sh),
          Content.volume,
          radius: 52,
          order: 2,
        );
      }
  }

  // The other drops float in the free places, or hide in the first card.
  final List<(Offset, double)> free = <(Offset, double)>[];
  Rect around = cards.first;
  for (final Rect c in cards) {
    around = around.expandToInclude(c);
  }
  final List<(Offset, double)> spots = <(Offset, double)>[
    (Offset(around.left - 70, around.top + 40), 34),
    (Offset(around.right + 78, around.top + around.height * 0.3), 46),
    (Offset(around.right - 44, around.top - 44), 30),
    (Offset(around.left + 54, around.bottom + 42), 26),
    (Offset(around.left - 110, around.bottom - 60), 52),
    (Offset(around.right + 60, around.bottom - 20), 28),
    (Offset(around.left + around.width * 0.36, around.top - 38), 22),
    (Offset(around.right - 70, around.bottom + 40), 30),
  ];
  for (final (Offset at, double r) in spots) {
    final Rect box = Rect.fromCircle(center: at, radius: r);
    if (box.left < 6 || box.right > size.width - 6) continue;
    if (box.top < top - 8 || box.bottom > pill.top - 24) continue;
    if (cards.any((Rect c) => c.inflate(30).overlaps(box))) continue;
    if (free.any(
      ((Offset, double) o) => (o.$1 - at).distance < o.$2 + r + 30,
    )) {
      continue;
    }
    free.add((at, r));
  }
  int spot = 0;
  for (int i = 1; i < pieceCount; i++) {
    if (goals[i] != null) continue;
    if (spot < free.length) {
      final (Offset at, double r) = free[spot];
      goals[i] = Goal(
        x: at.dx,
        y: at.dy,
        width: 2 * r,
        height: 2 * r,
        bob: 5,
        tint: _drops[i - 1].$4,
        delay: 0.18 + spot * 0.05,
      );
      spot++;
    } else {
      // Absorbed: small, in the middle of the first card.
      final Offset at = cards.first.center;
      goals[i] = Goal(x: at.dx, y: at.dy, width: 24, height: 24);
    }
  }
  return Layout(goals.cast<Goal>(), size);
}

Goal _card(
  Rect r,
  Content content, {
  required double radius,
  required int tint,
  double delay = 0,
}) {
  final bool round = radius * 2 >= r.shortestSide - 1;
  return Goal(
    x: r.center.dx,
    y: r.center.dy,
    width: r.width,
    height: r.height,
    radius: radius,
    exponent: round && r.width == r.height ? 2 : 4,
    tint: tint,
    delay: delay,
    content: content.index,
  );
}
