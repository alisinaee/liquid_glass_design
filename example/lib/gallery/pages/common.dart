import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../entry.dart';

const String repository = 'https://github.com/alisinaee/liquid_glass_design';

/// Opens the portfolio that lies beside the gallery, or the one online from elsewhere.
Future<void> openPortfolio() => launchUrl(
  kIsWeb
      ? Uri.base.resolve('portfolio/')
      : Uri.parse('https://alisinaee.github.io/liquid_glass_design/portfolio/'),
  webOnlyWindowName: '_self',
);

/// The height the top bar takes, without the safe area.
const double topBarHeight = 74;

/// The bar at the top of a page: the kit's button groups with the title between them.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.title, this.onBack});

  final String? title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: GlassLayerGroup(
              child: Row(
                children: <Widget>[
                  if (onBack != null)
                    GlassButtonGroup(
                      items: <GlassToolbarItem>[
                        GlassToolbarItem(
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          semanticsLabel: 'All components',
                        ),
                      ],
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: title == null
                        ? const SizedBox.shrink()
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Plate(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  title!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.typography.headline.copyWith(
                                    color: theme.colors.label,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  GlassButtonGroup(
                    items: <GlassToolbarItem>[
                      GlassToolbarItem(
                        onPressed: () => launchUrl(Uri.parse(repository)),
                        icon: const Icon(Icons.code_rounded),
                        semanticsLabel: 'Source on GitHub',
                      ),
                      GlassToolbarItem(
                        onPressed: () => GalleryApp.toggleTheme(context),
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                        semanticsLabel: dark
                            ? 'Light appearance'
                            : 'Dark appearance',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The demo of a component, scaled down where it does not fit.
class Stage extends StatelessWidget {
  const Stage({super.key, required this.width, required this.builder});

  Stage.of(Entry entry, {Key? key})
    : this(key: key, width: entry.width, builder: entry.demo);

  final double width;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: width,
      child: Center(
        heightFactor: 1,
        child: GlassLayerGroup(child: Builder(builder: builder)),
      ),
    ),
  );
}

/// The frame of a tile or a stage. It has no fill: the glass in it looks at the background.
BoxDecoration frame(BuildContext context, {double radius = 28}) =>
    BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppleTheme.of(context).colors.label.withValues(alpha: 0.14),
      ),
    );

/// A fade under the bars. Only on the web: with Impeller the layer of the fade would hide the
/// background from the glass in the content.
Widget edgeFade({double bottom = 0, required Widget child}) => kIsWeb
    ? GlassScrollEdge(top: topBarHeight, bottom: bottom, child: child)
    : child;
