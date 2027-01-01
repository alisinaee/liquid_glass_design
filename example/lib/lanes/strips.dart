/// Draws lane text once and keeps it as a picture. Moving text then only means
/// moving that picture, so a running lane costs nothing extra.
/// A port of `site/gl/strips.ts`.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import 'scenes.dart';

/// Cap height, as a part of the lane height.
const double _caps = 0.656;

/// Text sits a touch above the middle, which leaves room for g, p and y.
const double _lift = 0.03;

/// Space around a phrase and the size of the separator, in cap heights.
const double _gap = 0.42;
const double _dot = 0.33;

/// Space between an app icon and its name, and how round the icon is.
const double _lead = 0.28;
const double _round = 0.24;

/// Side of an app icon as the rows keep it, the empty px around its picture,
/// the most icons one row can have, and the most that are kept.
const int iconSide = 192;
const double _air = 4;
const int _iconsPerRow = 5;
const int _mostIcons = 128;

/// The fallback font, for scripts the others do not have.
const String _fallback = 'MonaSans';

/// Cap height of each font in em, as its OS/2 table says.
const Map<String, double> _capHeights = {
  'BigShoulders': 1600 / 2277,
  'Geist': 710 / 1008,
  'GoogleSans': 1432 / 1938,
  'MonaSans': 0.729,
  'MonaSansWide': 0.729,
  'SNPro': 670 / 940,
};

/// The letters of one kind of lane, and what stands between its phrases.
class StripType {
  const StripType(this.family, this.weight, this.size, this.gap, this.icon);
  final String family;
  final double weight;

  /// Letter size within the lane, 1 is the usual one.
  final double size;

  /// Space between phrases, 1 is the usual one.
  final double gap;

  /// Size of the app icons in cap heights, 0 leaves them out.
  final double icon;
}

class StripWish {
  StripWish(this.items, this.px, this.angle, this.once, this.type);
  final List<LaneItem> items;

  /// Lane height in device pixels.
  final int px;

  /// Lane angle, so separators stand upright on screen.
  final double angle;

  /// A title: shown a single time instead of repeating along the lane.
  final bool once;
  final StripType type;

  late final String key = [
    px,
    angle.toStringAsFixed(2),
    once,
    type.family,
    type.weight,
    type.size.toStringAsFixed(2),
    type.gap.toStringAsFixed(2),
    type.icon.toStringAsFixed(2),
    for (final x in items) '${x.text}\u0002${x.icon}',
  ].join('\u0001');
}

/// An app icon, cut to a round square. The picture arrives a little later.
class RoundIcon {
  RoundIcon(this.asset);
  final String asset;
  ui.Image? image;
  bool broken = false;
}

class Strip {
  Strip._({
    required this.image,
    required this.mid,
    required this.spans,
    required this.icons,
    required this.iconAt,
    required this.iconWidth,
    required this.iconTop,
    required this.iconHeight,
    required this.key,
  }) : width = image!.width,
       height = image.height,
       shader = ui.ImageShader(
         image,
         TileMode.repeated,
         TileMode.clamp,
         _identity,
         filterQuality: FilterQuality.low,
       );

  static final Float64List _identity = Float64List.fromList([
    1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, //
  ]);

  /// Null once it was let go.
  ui.Image? image;
  ui.ImageShader? shader;
  final int width, height;

  /// Width / height of one repeat.
  double get aspect => width / height;

  /// Where the middle of the first phrase is, 0..1.
  final double mid;

  /// From where to where each phrase goes, 0..1, as pairs.
  final List<double> spans;

  /// The app icons and where each one starts along the text, 0..1.
  final List<RoundIcon> icons;
  final List<double> iconAt;

  /// The same for all icons: width as a part of the repeat, top and height as a
  /// part of the lane height.
  final double iconWidth, iconTop, iconHeight;

  /// What it was drawn for.
  final String key;
  int used = 0;
  int get bytes => width * height * 4;

  void _free() {
    shader?.dispose();
    image?.dispose();
    shader = null;
    image = null;
  }
}

/// A phrase as a canvas in Chrome sets it: word by word, so no letters kern
/// with the spaces between them.
class _Phrase {
  _Phrase(String text, StripType t, double em)
    : parts = [
        for (final m in _words.allMatches(text))
          TextPainter(
            text: TextSpan(
              text: m[0],
              style: TextStyle(
                fontFamily: t.family,
                fontFamilyFallback: const [_fallback],
                fontSize: em,
                fontVariations: [ui.FontVariation('wght', t.weight)],
                color: const Color(0xFFFFFFFF),
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout(),
      ];

  static final RegExp _words = RegExp(r' |[^ ]+');
  final List<TextPainter> parts;

  double get width => parts.fold(0, (w, p) => w + p.width);

  void paint(Canvas canvas, double x, double baseline) {
    for (final p in parts) {
      final up = p.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      p.paint(canvas, Offset(x, baseline - up));
      x += p.width;
    }
  }

  void dispose() {
    for (final p in parts) {
      p.dispose();
    }
  }
}

class StripCache {
  StripCache({this.budget = 160 << 20, this.maxWidth = 8192});

  /// The most bytes that strips nobody looks at may keep.
  int budget;

  /// The widest picture. Longer rows are drawn a little smaller.
  int maxWidth;

  /// Called when rows have to be drawn again.
  void Function()? onchange;

  final Map<String, Strip> _map = {};
  final Map<String, RoundIcon> _icons = {};
  int _bytes = 0;
  int _frame = 0;
  bool _disposed = false;

  int get bytes => _bytes;
  int get length => _map.length;

  /// Size of one em, relative to the lane height. Every font gets capitals of
  /// the same height.
  double _em(StripType t) => _caps * t.size / (_capHeights[t.family] ?? 0.72);

  /// Width of a phrase relative to the lane height.
  double measure(String text, StripType type) {
    final p = _Phrase(text, type, 100);
    final w = p.width / 100 * _em(type);
    p.dispose();
    return w;
  }

  bool has(StripWish w) => _map.containsKey(w.key);

  Strip get(StripWish w) {
    var strip = _map[w.key];
    if (strip == null) {
      strip = _draw(w);
      _map[w.key] = strip;
      _bytes += strip.bytes;
    }
    strip.used = _frame;
    return strip;
  }

  /// Called once per frame with the strips on screen. Lets go of the oldest
  /// others when there are too many.
  void tick(List<Strip> used) {
    _frame++;
    for (final s in used) {
      s.used = _frame;
    }
    if (_bytes <= budget) return;
    final old = _map.values.toList()..sort((a, b) => a.used - b.used);
    for (final strip in old) {
      if (_bytes <= budget || strip.used == _frame) break;
      _drop(strip);
    }
  }

  void _drop(Strip strip) {
    _map.remove(strip.key);
    _bytes -= strip.bytes;
    strip._free();
  }

  /// Forgets all strips; they are drawn again when they are needed.
  void reset() {
    for (final s in _map.values) {
      s._free();
    }
    _map.clear();
    _bytes = 0;
  }

  void dispose() {
    _disposed = true;
    reset();
    for (final icon in _icons.values) {
      icon.image?.dispose();
      icon.image = null;
    }
    _icons.clear();
  }

  /// A row keeps the place for an icon that is still on its way, so nothing
  /// moves and nothing is drawn again when it arrives.
  RoundIcon? _icon(String asset) {
    if (asset.isEmpty) return null;
    final known = _icons[asset];
    if (known != null) return known.broken ? null : known;
    if (_icons.length >= _mostIcons) return null;
    final icon = _icons[asset] = RoundIcon(asset);
    _load(icon);
    return icon;
  }

  Future<void> _load(RoundIcon icon) async {
    try {
      final data = await rootBundle.load(icon.asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final source = (await codec.getNextFrame()).image;
      codec.dispose();
      if (_disposed) {
        source.dispose();
        return;
      }
      final cut = await _cut(source);
      source.dispose();
      if (_disposed) return cut.dispose();
      icon.image = cut;
    } catch (_) {
      icon.broken = true;
      for (final s in _map.values.toList()) {
        if (s.key.contains('\u0002${icon.asset}')) _drop(s);
      }
      onchange?.call();
    }
  }

  /// Cuts an icon to a round square.
  static Future<ui.Image> _cut(ui.Image img) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = iconSide - _air * 2;
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(_air, _air, size, size),
        const Radius.circular(size * _round),
      ),
    );
    final k = math.max(size / img.width, size / img.height);
    final w = img.width * k;
    final h = img.height * k;
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH((iconSide - w) / 2, (iconSide - h) / 2, w, h),
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    // Not `toImageSync`: some versions draw that later, when [img] is gone.
    final out = await picture.toImage(iconSide, iconSide);
    picture.dispose();
    return out;
  }

  Strip _draw(StripWish w) {
    final StripWish(:items, :px, :angle, :once, :type) = w;
    var em = px * _em(type);
    var cap = px * _caps * type.size;
    var painters = [for (final t in items) _Phrase(t.text, type, em)];
    var widths = [for (final p in painters) p.width];
    final icons = [
      for (var i = 0; i < items.length; i++)
        type.icon > 0 && i < _iconsPerRow ? _icon(items[i].icon) : null,
    ];
    final lead = [
      for (final icon in icons) icon == null ? 0.0 : type.icon + _lead,
    ];
    final gap = _gap * type.gap;
    final extra = once ? _gap * 2 : gap * 2 + _dot;
    var total = 0.0;
    for (var i = 0; i < items.length; i++) {
      total += widths[i] + cap * (extra + lead[i]);
    }

    // Very long lanes are drawn a little smaller instead of being cut.
    final fit = math.min(1.0, maxWidth / total);
    if (fit < 1) {
      em *= fit;
      cap *= fit;
      total *= fit;
      for (final p in painters) {
        p.dispose();
      }
      painters = [for (final t in items) _Phrase(t.text, type, em)];
      widths = [for (final v in widths) v * fit];
    }
    final h = (px * fit).round();
    final width = math.max(2, total.round());

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.clipRect(Rect.fromLTWH(0, 0, width.toDouble(), h.toDouble()));
    canvas.scale(width / total, 1);
    final middle = h * (0.5 - _lift);
    final white = Paint()..color = const Color(0xFFFFFFFF);

    // The strip repeats in the middle of a gap, where nothing is cut through.
    final start = cap * (once ? _gap : gap / 2);
    var x = start;
    final iconAt = <double>[];
    final shown = <RoundIcon>[];
    final spans = <double>[];
    final air = cap * type.icon * _air / (iconSide - _air * 2);
    for (var i = 0; i < items.length; i++) {
      final icon = icons[i];
      if (icon != null) {
        shown.add(icon);
        iconAt.add((x - air) / total);
      }
      spans.add(x / total);
      spans.add((x + cap * lead[i] + widths[i]) / total);
      x += cap * lead[i];
      painters[i].paint(canvas, x, middle + cap / 2);
      painters[i].dispose();
      x += widths[i];
      if (!once) {
        // Separator: an app-icon shape that stands upright on screen.
        final size = cap * _dot;
        canvas.save();
        canvas.translate(x + cap * (gap + _dot / 2), middle);
        canvas.rotate(-angle);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: size, height: size),
            Radius.circular(size * 0.3),
          ),
          white,
        );
        canvas.restore();
      }
      x += cap * extra;
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, h);
    picture.dispose();
    // The air around a picture is part of it, so it is laid out a little larger.
    final size = cap * type.icon * iconSide / (iconSide - _air * 2);
    return Strip._(
      image: image,
      mid: (start + (widths[0] + cap * lead[0]) / 2) / total,
      spans: spans,
      icons: shown,
      iconAt: iconAt,
      iconWidth: size / total,
      iconTop: (middle - size / 2) / h,
      iconHeight: size / h,
      key: w.key,
    );
  }
}
