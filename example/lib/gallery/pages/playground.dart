/// The playground: a placeholder until the studio is there.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import '../stage/stage.dart';
import 'page.dart';

class PlaygroundPage extends StatelessWidget {
  const PlaygroundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    return SitePage(
      title: 'Playground',
      slivers: <Widget>[
        pageBox(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text('Playground', style: Type.h1(screen, shade.ink)),
              ),
              const SizedBox(height: Gap.s),
              Text(
                'The studio for every value of the glass is being built. '
                'Until then, drag these two into each other.',
                style: Type.body(shade.dim),
              ),
              const SizedBox(height: Gap.l),
              Stage(
                wallpaper: 'grid',
                height: screen.phone ? 360 : 560,
                size: const Size(360, 240),
                child: Builder(
                  builder: (BuildContext context) {
                    final Color ink = AppleTheme.of(context).colors.label;
                    Widget drop(IconData icon, String name, double side) =>
                        GlassSurface(
                          draggable: true,
                          interactive: true,
                          stretch: 1.4,
                          borderRadius: side / 2,
                          cornerExponent: 2,
                          semanticsLabel: name,
                          child: SizedBox.square(
                            dimension: side,
                            child: Icon(icon, color: ink),
                          ),
                        );
                    return GlassMerge(
                      spacing: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          drop(Icons.water_drop_rounded, 'Large drop', 140),
                          const SizedBox(width: 28),
                          drop(Icons.blur_on_rounded, 'Small drop', 96),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          maxWidth: Measure.column,
        ),
      ],
    );
  }
}
