import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_theme.dart';

/// Translucent Liquid Glass navigation toolbar suitable for top app chrome.
class GlassNavigationBar extends StatelessWidget {
  /// Creates a [GlassNavigationBar].
  const GlassNavigationBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.height = 56.0,
    this.borderRadius = 22.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 14.0),
    this.tierPolicy,
    this.spec,
  });

  /// Centered or leading title widget.
  final Widget title;

  /// Optional leading widget (e.g., back button).
  final Widget? leading;

  /// Optional trailing action widgets.
  final Widget? trailing;

  /// Preferred toolbar height.
  final double height;

  /// Superellipse corner radius.
  final double borderRadius;

  /// Horizontal inner padding.
  final EdgeInsetsGeometry padding;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassSurface(
      spec: spec ?? theme.glass,
      tierPolicy: tierPolicy,
      borderRadius: borderRadius,
      padding: padding,
      child: SizedBox(
        height: height,
        child: NavigationToolbar(
          leading: leading,
          middle: DefaultTextStyle.merge(
            style: theme.typography.headline.copyWith(
              color: theme.colors.label,
            ),
            child: title,
          ),
          trailing: trailing,
          middleSpacing: 12.0,
        ),
      ),
    );
  }
}

/// Pinned collapsing sliver navigation bar rendered on a Liquid Glass surface.
class SliverGlassNavigationBar extends StatelessWidget {
  /// Creates a [SliverGlassNavigationBar].
  const SliverGlassNavigationBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.expandedHeight = 104.0,
    this.collapsedHeight = 56.0,
    this.tierPolicy,
    this.spec,
  });

  /// Navigation title widget.
  final Widget title;

  /// Optional leading widget.
  final Widget? leading;

  /// Optional trailing actions widget.
  final Widget? trailing;

  /// Height when fully expanded.
  final double expandedHeight;

  /// Height when collapsed and pinned.
  final double collapsedHeight;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.maybePaddingOf(context)?.top ?? 0.0;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SliverGlassHeaderDelegate(
        title: title,
        leading: leading,
        trailing: trailing,
        minExtent: collapsedHeight + topInset,
        maxExtent: expandedHeight + topInset,
        topInset: topInset,
        tierPolicy: tierPolicy,
        spec: spec,
      ),
    );
  }
}

class _SliverGlassHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SliverGlassHeaderDelegate({
    required this.title,
    required this.leading,
    required this.trailing,
    required this.minExtent,
    required this.maxExtent,
    required this.topInset,
    required this.tierPolicy,
    required this.spec,
  });

  final Widget title;
  final Widget? leading;
  final Widget? trailing;
  @override
  final double minExtent;
  @override
  final double maxExtent;
  final double topInset;
  final GlassTierPolicy? tierPolicy;
  final GlassOpticalSpec? spec;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final AppleThemeData theme = AppleTheme.of(context);
    final double range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final double t = (shrinkOffset / range).clamp(0.0, 1.0);

    final TextStyle style = TextStyle.lerp(
      theme.typography.largeTitle,
      theme.typography.headline,
      t,
    )!
        .copyWith(color: theme.colors.label);

    return GlassSurface(
      spec: spec ?? theme.glass,
      tierPolicy: tierPolicy,
      borderRadius: 0.0,
      cornerExponent: 2.0,
      padding: EdgeInsets.only(
        top: topInset,
        left: 16.0,
        right: 16.0,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: minExtent - topInset,
            child: Row(
              children: <Widget>[
                if (leading != null) leading!,
                const Spacer(),
                if (trailing != null) trailing!,
              ],
            ),
          ),
          Align(
            alignment: Alignment.lerp(
              Alignment.bottomLeft,
              Alignment.center,
              t,
            )!,
            child: Padding(
              padding: EdgeInsets.only(bottom: (1.0 - t) * 10.0),
              child: DefaultTextStyle.merge(
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: title,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SliverGlassHeaderDelegate oldDelegate) =>
      title != oldDelegate.title ||
      leading != oldDelegate.leading ||
      trailing != oldDelegate.trailing ||
      minExtent != oldDelegate.minExtent ||
      maxExtent != oldDelegate.maxExtent ||
      topInset != oldDelegate.topInset ||
      tierPolicy != oldDelegate.tierPolicy ||
      spec != oldDelegate.spec;
}
