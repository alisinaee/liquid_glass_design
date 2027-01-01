import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// A small count or mark on the top end corner of [child], or alone. Solid,
/// so that it stays readable and may lie on glass.
class GlassBadge extends StatelessWidget {
  /// Creates a [GlassBadge]. With neither [count] nor [label] it is a dot.
  const GlassBadge({
    super.key,
    this.child,
    this.count,
    this.label,
    this.color,
    this.semanticsLabel,
  });

  /// Widget that is marked.
  final Widget? child;

  /// Number shown; zero hides the badge and above 99 reads "99+".
  final int? count;

  /// Text shown instead of a number.
  final String? label;

  /// Fill colour.
  final Color? color;

  /// What screen readers say; the text when omitted, "New" for a dot.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    if (count != null && count! <= 0) {
      return child ?? const SizedBox.shrink();
    }
    final String? text = label ?? (count == null ? null : (count! > 99 ? '99+' : '$count'));
    // Dark ink on the light accents, white on the deep ones.
    final Color fill = color ?? theme.colors.coral.plate;
    final Color ink = fill.computeLuminance() > 0.4
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);

    final Widget mark = Semantics(
      container: true,
      label: semanticsLabel ?? text ?? 'New',
      excludeSemantics: true,
      child: Container(
        constraints: text == null
            ? const BoxConstraints.tightFor(width: 10.0, height: 10.0)
            : const BoxConstraints(minWidth: 18.0, minHeight: 18.0),
        padding: text == null ? null : const EdgeInsets.symmetric(horizontal: 5.0),
        decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
        child: text == null
            ? null
            : Center(
                widthFactor: 1.0,
                heightFactor: 1.0,
                child: Text(
                  text,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                  style: theme.typography.caption2.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
      ),
    );
    if (child == null) {
      return mark;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child!,
        // A dot sits on the corner, a count hangs over it.
        PositionedDirectional(
          top: text == null ? 1.0 : -4.0,
          end: text == null ? 1.0 : -6.0,
          child: mark,
        ),
      ],
    );
  }
}
