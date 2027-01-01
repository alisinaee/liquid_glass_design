// The measures, colours and text styles of the site: the live look of
// content.json and the rules of its stylesheet, as functions of the window.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const Color kBlack = Color(0xFF09090A);
const Color kWhite = Color(0xFFFBFBFB);
const Color kInk = Color(0xFFFFFFFF);
const Color kInk2 = Color(0xEBFFFFFF);
const Color kLine = Color(0x57FFFFFF);
const Color kStar = Color(0xFFFBBF24);

/// `--ic` colours a line drawing on the glass, `--plate` a full badge.
enum Tone {
  sky(Color(0xFF38BDF8), Color(0xFF0A84FF)),
  violet(Color(0xFFA78BFA), Color(0xFFA550F0)),
  indigo(Color(0xFF818CF8), Color(0xFF5E5CE6)),
  green(Color(0xFF34D399), Color(0xFF2BB856)),
  amber(Color(0xFFFBBF24), Color(0xFFFF9F0A)),
  orange(Color(0xFFFB923C), Color(0xFFFF6B2C)),
  pink(Color(0xFFF472B6), Color(0xFFF5386F)),
  coral(Color(0xFFF87171), Color(0xFFF0453A)),
  teal(Color(0xFF2DD4BF), Color(0xFF14B0A0)),
  grey(Color(0xFFC7C7CC), Color(0xFF6E6E73));

  const Tone(this.line, this.plate);
  final Color line;
  final Color plate;

  /// On white: `color-mix(in srgb, var(--ic) 72%, #000)`.
  Color get dark => Color.lerp(const Color(0xFF000000), line, 0.72)!;
}

/// Browsers draw dark text with a little more ink than Flutter does, so it is drawn twice.
/// Without any offset a shadow is skipped.
const Offset kTwice = Offset(0.01, 0);
const List<Shadow> kDarkInk = [Shadow(color: kBlack, offset: kTwice)];
const List<Shadow> kHalo = [
  Shadow(color: Color(0x80000000), blurRadius: 0.2),
  Shadow(color: Color(0x6B000000), offset: Offset(0, 1), blurRadius: 1.73),
  Shadow(color: Color(0x80000000), blurRadius: 11.3),
];

double clampD(double v, double lo, double hi) => math.max(lo, math.min(v, hi));

/// A font of the site. `k` makes the headings of all fonts about equally wide.
enum Face {
  geist('Geist', 1.058, 100, 900),
  google('GoogleSans', 1.045, 100, 900),
  mona('MonaSans', 1.078, 200, 900),
  monawide('MonaSansWide', 0.968, 200, 900),
  shoulders('BigShoulders', 1.309, 100, 900),
  snpro('SNPro', 1.08, 200, 900);

  const Face(this.family, this.k, this.thin, this.thick);
  final String family;
  final double k, thin, thick;

  static Face of(Object? key, Face fallback) =>
      values.asNameMap()['$key'] ?? fallback;
}

class SiteLook {
  SiteLook(this.raw, this.window, [this.safeTop = 0, this.safeBottom = 0]);

  final Map<String, dynamic> raw;
  final Size window;
  final double safeTop, safeBottom;

  double n(String key, double fallback) =>
      raw[key] is num ? (raw[key] as num).toDouble() : fallback;
  String s(String key, String fallback) =>
      raw[key] is String ? raw[key] as String : fallback;

  double get vw => window.width;
  double get vh => window.height;
  bool get wide => vw >= 820;
  bool get small => vw <= 480;
  bool get tiny => vw < 360;
  bool get low => vh <= 560;

  /// `--size: clamp(16px, 9.9px + 0.42vw, 20.8px)`
  double get size => clampD(9.9 + 0.0042 * vw, 16, 20.8);

  /// The root font size, which is what `rem` means on the site.
  double get rem => size * n('text', 90) / 100;

  double get radius => n('radius', 38) * (low ? 0.7 : (small ? 0.82 : 1));
  double get barK => n('barSize', 100) / 100;
  double get dockH => (low ? 46 : 54) * barK;
  double get dockGap => low ? math.max(8, safeTop) : math.max(18, safeTop + 6);
  double get top => dockH + dockGap;
  double get dockFont =>
      (tiny ? 14 : (small ? 15 : clampD(size * 0.94, 15, 18))) * barK;

  /// `--pad` of a box.
  double get pad =>
      math.max(16, math.min(math.min(n('cardPad', 36), 0.05 * vw), 64));
  double get heroPad => low ? 20 : (small ? 22 : pad);
  double get sectionPad => low ? 24 : (wide ? pad : 24);
  double get edge => low ? 8 : clampD(0.017 * vw, 12, 28);
  double get gap => n('boxGap', 16);

  double get heroWidth {
    if (low) {
      return math.max(
        0,
        math.min(vw - 24, math.max(vw * n('heroWidth', 70) / 100, 860)),
      );
    }
    final want = wide
        ? math.max(vw * n('heroWidth', 70) / 100, 34 * rem)
        : math.max(vw * n('phoneWidth', 100) / 100, 280.0);
    return math.max(0, math.min(vw - 24, want));
  }

  double get phoneSectionWidth => math.max(
    0,
    math.min(vw - 20, math.max(vw * n('phoneWidth', 100) / 100, 280.0)),
  );

  double get phoneSectionHeight => math.max(
    0,
    (vh - top - 12 - math.max(10, safeBottom)) * n('phoneHeight', 100) / 100,
  );

  double get sectionWidth =>
      math.min(vw * n('boxWidth', 100) / 100, vw - edge * 2);
  double get sectionHeight => math.max(
    0,
    math.min(vh * n('boxHeight', 100) / 100, vh - top - edge * 2),
  );

  late final Face head = Face.of(raw['headFont'], Face.geist);
  late final Face title = Face.of(raw['titleFont'], Face.google);
  late final Face text = Face.of(raw['textFont'], Face.snpro);

  double get textW => n('textWeight', 460);
  double get wMid => textW + 40;
  double get wBold => textW + 180;
  double get wHeavy => textW + 260;
  double get wordW => n('wordWeight', 480);
  double get leading => n('textLines', 150) / 100;

  static TextStyle font(
    Face face,
    double size,
    double weight, {
    double? height,
    double spacing = 0,
    Color? color,
    bool tabular = false,
  }) {
    final w = clampD(weight, face.thin, face.thick);
    return TextStyle(
      fontFamily: face.family,
      fontFamilyFallback: const ['MonaSans'],
      fontSize: size,
      fontWeight: FontWeight.values[((w / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', w)],
      height: height,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: spacing * size,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : const [],
    );
  }

  /// Text of the boxes, in the font for reading.
  TextStyle body(
    double size, {
    double? weight,
    double? height,
    double spacing = 0,
    Color color = kInk,
    bool tabular = false,
  }) => font(
    text,
    size,
    weight ?? textW,
    height: height ?? leading,
    spacing: spacing,
    color: color,
    tabular: tabular,
  );

  /// The one large heading: the name.
  TextStyle display(double size) => font(
    head,
    size * head.k * n('headSize', 100) / 100,
    n('headWeight', 800),
    height: 0.98,
    spacing: n('headSpace', -3) / 100,
    color: kInk,
  );

  /// The calm titles in the boxes. [size] is before the factor of the font.
  TextStyle heading(double size, {double height = 1.1, Color color = kInk}) =>
      font(
        title,
        size * title.k * n('titleSize', 100) / 100,
        n('titleWeight', 500),
        height: height,
        spacing: n('titleSpace', -2) / 100,
        color: color,
      );
}
