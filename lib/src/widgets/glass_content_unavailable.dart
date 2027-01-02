import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// What to show where there is nothing to show: an empty list, no results, no
/// connection. The counterpart of SwiftUI's `ContentUnavailableView`.
///
/// It is not glass, so it may lie on glass. It scrolls when it does not fit.
class GlassContentUnavailable extends StatelessWidget {
  /// Creates a [GlassContentUnavailable].
  const GlassContentUnavailable({
    super.key,
    required this.title,
    this.icon,
    this.description,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.all(24.0),
  });

  /// What is missing.
  final String title;

  /// Picture above the title. It is not read out.
  final Widget? icon;

  /// Why, and what to do.
  final String? description;

  /// Buttons below, usually `GlassButton`s.
  final List<Widget> actions;

  /// Space around the content.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color dim = theme.colors.secondaryLabel;
    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                ExcludeSemantics(
                  child: IconTheme.merge(
                    data: IconThemeData(color: dim, size: 52.0),
                    child: icon!,
                  ),
                ),
                const SizedBox(height: 14.0),
              ],
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.typography.title2.copyWith(
                    color: theme.colors.label,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (description != null) ...<Widget>[
                const SizedBox(height: 6.0),
                Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: theme.typography.subheadline.copyWith(color: dim),
                ),
              ],
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18.0),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10.0,
                  runSpacing: 10.0,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
