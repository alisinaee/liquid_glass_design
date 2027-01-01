import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../catalog/registry.dart';
import '../design/tokens.dart';
import '../stage/stage.dart';

Component _component(String slug) => componentOf(slug)!;

// A still background, so that a picture can be taken again.
class _Still extends StatelessWidget {
  const _Still(this.wallpaper, {required this.child});

  final String wallpaper;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: StageScene(
      wallpaper: wallpaperOf(wallpaper),
      playing: false,
      child: child,
    ),
  );
}

/// A component alone on its background, for pictures.
class ShotPage extends StatelessWidget {
  const ShotPage(this.component, {super.key});

  final Component component;

  @override
  Widget build(BuildContext context) => _Still(
    component.wallpaper,
    child: LayoutBuilder(
      // Drawn at the larger size, not scaled up as a picture: the component fills most of
      // the frame.
      builder: (BuildContext context, BoxConstraints frame) => Center(
        child: SizedBox(
          width: frame.maxWidth * 0.72,
          height: frame.maxHeight * 0.82,
          child: FittedBox(
            child: SizedBox(
              width: component.demo.shotWidth,
              child: Center(
                heightFactor: 1,
                child: GlassLayerGroup(
                  child: Builder(
                    builder: component.demo.shot ?? component.demo.demo,
                  ),
                ),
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
  Widget build(BuildContext context) => _Still(
    'orbits',
    child: Builder(
      builder: (BuildContext context) {
        final AppleThemeData theme = AppleTheme.of(context);
        Widget demo(String slug) =>
            Builder(builder: _component(slug).demo.demo);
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
                              style: type(
                                44,
                                weight: 700,
                                color: theme.colors.label,
                                spacing: -1,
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
      },
    ),
  );
}
