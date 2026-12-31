import 'package:flutter/painting.dart';

/// SF-calibrated Apple HIG type scale with optical tracking and tabular figures.
class AppleTypography {
  /// Creates an [AppleTypography] scale from explicit [TextStyle] entries.
  const AppleTypography({
    required this.largeTitle,
    required this.title1,
    required this.title2,
    required this.title3,
    required this.headline,
    required this.body,
    required this.callout,
    required this.subheadline,
    required this.footnote,
    required this.caption1,
    required this.caption2,
  });

  /// Standard SF-calibrated Apple HIG typography scale.
  factory AppleTypography.standard({
    String? fontFamily,
    Color? color,
  }) =>
      AppleTypography(
        largeTitle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 34,
          height: 41 / 34,
          letterSpacing: 0.37,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        title1: TextStyle(
          fontFamily: fontFamily,
          fontSize: 28,
          height: 34 / 28,
          letterSpacing: 0.36,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        title2: TextStyle(
          fontFamily: fontFamily,
          fontSize: 22,
          height: 28 / 22,
          letterSpacing: 0.35,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        title3: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          height: 25 / 20,
          letterSpacing: 0.38,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        headline: TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          height: 22 / 17,
          letterSpacing: -0.41,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        body: TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          height: 22 / 17,
          letterSpacing: -0.41,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        callout: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          height: 21 / 16,
          letterSpacing: -0.32,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        subheadline: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          height: 20 / 15,
          letterSpacing: -0.24,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        footnote: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          height: 18 / 13,
          letterSpacing: -0.08,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        caption1: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          height: 16 / 12,
          letterSpacing: 0.0,
          fontWeight: FontWeight.w400,
          color: color,
        ),
        caption2: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          height: 13 / 11,
          letterSpacing: 0.07,
          fontWeight: FontWeight.w400,
          color: color,
        ),
      );

  /// 34pt large navigation title.
  final TextStyle largeTitle;

  /// 28pt primary section title.
  final TextStyle title1;

  /// 22pt secondary title.
  final TextStyle title2;

  /// 20pt tertiary title.
  final TextStyle title3;

  /// 17pt semibold headline.
  final TextStyle headline;

  /// 17pt default body text.
  final TextStyle body;

  /// 16pt callout text.
  final TextStyle callout;

  /// 15pt subheadline text.
  final TextStyle subheadline;

  /// 13pt footnote text.
  final TextStyle footnote;

  /// 12pt primary caption text.
  final TextStyle caption1;

  /// 11pt secondary caption text.
  final TextStyle caption2;

  /// Returns a copy of [style] with monospaced tabular numeral features enabled.
  static TextStyle tabularFigures(TextStyle style) => style.copyWith(
        fontFeatures: const <FontFeature>[
          FontFeature.tabularFigures(),
        ],
      );

  /// Returns a copy with selectively overridden text styles.
  AppleTypography copyWith({
    TextStyle? largeTitle,
    TextStyle? title1,
    TextStyle? title2,
    TextStyle? title3,
    TextStyle? headline,
    TextStyle? body,
    TextStyle? callout,
    TextStyle? subheadline,
    TextStyle? footnote,
    TextStyle? caption1,
    TextStyle? caption2,
  }) =>
      AppleTypography(
        largeTitle: largeTitle ?? this.largeTitle,
        title1: title1 ?? this.title1,
        title2: title2 ?? this.title2,
        title3: title3 ?? this.title3,
        headline: headline ?? this.headline,
        body: body ?? this.body,
        callout: callout ?? this.callout,
        subheadline: subheadline ?? this.subheadline,
        footnote: footnote ?? this.footnote,
        caption1: caption1 ?? this.caption1,
        caption2: caption2 ?? this.caption2,
      );

  /// Linearly interpolates between two [AppleTypography] instances.
  static AppleTypography lerp(
    AppleTypography a,
    AppleTypography b,
    double t,
  ) =>
      AppleTypography(
        largeTitle: TextStyle.lerp(a.largeTitle, b.largeTitle, t)!,
        title1: TextStyle.lerp(a.title1, b.title1, t)!,
        title2: TextStyle.lerp(a.title2, b.title2, t)!,
        title3: TextStyle.lerp(a.title3, b.title3, t)!,
        headline: TextStyle.lerp(a.headline, b.headline, t)!,
        body: TextStyle.lerp(a.body, b.body, t)!,
        callout: TextStyle.lerp(a.callout, b.callout, t)!,
        subheadline: TextStyle.lerp(a.subheadline, b.subheadline, t)!,
        footnote: TextStyle.lerp(a.footnote, b.footnote, t)!,
        caption1: TextStyle.lerp(a.caption1, b.caption1, t)!,
        caption2: TextStyle.lerp(a.caption2, b.caption2, t)!,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleTypography &&
        other.largeTitle == largeTitle &&
        other.title1 == title1 &&
        other.title2 == title2 &&
        other.title3 == title3 &&
        other.headline == headline &&
        other.body == body &&
        other.callout == callout &&
        other.subheadline == subheadline &&
        other.footnote == footnote &&
        other.caption1 == caption1 &&
        other.caption2 == caption2;
  }

  @override
  int get hashCode => Object.hash(
        largeTitle,
        title1,
        title2,
        title3,
        headline,
        body,
        callout,
        subheadline,
        footnote,
        caption1,
        caption2,
      );
}
