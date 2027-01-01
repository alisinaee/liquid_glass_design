import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog.dart';
import '../entry.dart';

Entry _entry(String slug) => catalog.firstWhere((Entry e) => e.slug == slug);

/// A component alone on the background, for pictures.
class ShotPage extends StatelessWidget {
  const ShotPage(this.entry, {super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Drawn at the larger size, not scaled up as a picture: the component fills most of the frame.
    builder: (BuildContext context, BoxConstraints frame) => Center(
      child: SizedBox(
        width: frame.maxWidth * 0.72,
        height: frame.maxHeight * 0.82,
        child: FittedBox(
          child: SizedBox(
            width: entry.shotWidth,
            child: Center(
              heightFactor: 1,
              child: GlassLayerGroup(
                child: Builder(builder: entry.shot ?? entry.demo),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Several components together: the picture at the top of the README.
class HeroShot extends StatelessWidget {
  const HeroShot({super.key});

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    Widget demo(String slug) => Builder(builder: _entry(slug).demo);
    // Three columns of one height: the same top and bottom edge, the same gaps.
    Widget column(double width, List<Widget> children) => SizedBox(
      width: width,
      height: 440,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    return Center(
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: GlassLayerGroup(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                column(240, <Widget>[
                  demo('toolbar'),
                  demo('list'),
                  demo('search-bar'),
                  demo('card'),
                ]),
                const SizedBox(width: 22),
                column(300, <Widget>[
                  GlassSurface(
                    spec: theme.glass.copyWith(
                      blurSigma: 2,
                      edgeWidth: 110,
                      edgeBend: 220,
                    ),
                    borderRadius: 48,
                    child: SizedBox(
                      height: 156,
                      child: Center(
                        child: Text(
                          'Liquid Glass',
                          style: theme.typography.largeTitle.copyWith(
                            color: theme.colors.label,
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                            shadows: theme.brightness == Brightness.dark
                                ? const <Shadow>[
                                    Shadow(
                                      blurRadius: 12,
                                      color: Colors.black54,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  demo('segmented-control'),
                  demo('slider'),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: GlassButton(
                          onPressed: () {},
                          variant: GlassButtonVariant.prominent,
                          child: const Text('Get started'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassButton(
                          onPressed: () {},
                          child: const Text('Learn more'),
                        ),
                      ),
                    ],
                  ),
                  demo('tab-bar'),
                ]),
                const SizedBox(width: 22),
                column(240, <Widget>[
                  demo('alert'),
                  demo('context-menu'),
                  demo('toast'),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
