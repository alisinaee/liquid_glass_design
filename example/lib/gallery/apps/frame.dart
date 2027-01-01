/// The page of one app: on a wide screen a device frame beside what it is made of, on a
/// phone the app alone, with a way back.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../controls/code_block.dart';
import '../design/tokens.dart';
import '../pages/page.dart';
import '../shell/nav.dart';
import 'shared.dart';

/// The size the apps are drawn at in their frame.
const Size deviceSize = Size(390, 844);
const double _bezel = 10;

class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.name,
    required this.about,
    required this.uses,
    required this.code,
    required this.app,
  });

  final String name;
  final String about;

  /// The components it is made of, by their addresses.
  final List<String> uses;
  final String code;
  final WidgetBuilder app;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  // The app keeps its state when the window gets narrow or wide.
  final GlobalKey _app = GlobalKey();

  Widget _live(VoidCallback? back) => AppHost(
    back: back,
    child: Builder(key: _app, builder: widget.app),
  );

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    final SiteRouting routing = SiteNav.of(context);
    if (screen.phone) {
      return Title(
        title: '${widget.name} · Liquid Glass Design',
        color: shade.accent,
        child: Material(
          color: shade.page,
          child: RepaintBoundary(child: _live(routing.back)),
        ),
      );
    }
    final Widget head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            GlassButton(
              onPressed: routing.back,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.arrow_back_rounded, size: 18),
                  SizedBox(width: Gap.xs),
                  Text('Examples'),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
            GlassButton(
              variant: GlassButtonVariant.icon,
              semanticsLabel: shade.dark
                  ? 'Light appearance'
                  : 'Dark appearance',
              onPressed: routing.toggleTheme,
              child: Icon(
                shade.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.l),
        Semantics(
          header: true,
          child: Text(widget.name, style: Type.h1(screen, shade.ink)),
        ),
        const SizedBox(height: Gap.s),
        Text(widget.about, style: Type.body(shade.dim)),
      ],
    );
    final Widget parts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('Made with', style: Type.h3(shade.ink)),
        ),
        const SizedBox(height: Gap.s),
        Wrap(
          spacing: Gap.xs,
          runSpacing: Gap.xs,
          children: <Widget>[
            for (final String slug in widget.uses)
              GlassPressable(
                onPressed: () => routing.go('/$slug'),
                semanticsLabel: componentOf(slug)!.info.name,
                fill: shade.raised,
                radius: Round.pill,
                minSize: 36,
                padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                child: Text(
                  componentOf(slug)!.info.name,
                  style: Type.ui(shade.ink),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.l),
        CodeBlock(widget.code),
      ],
    );
    return SitePage(
      title: widget.name,
      deep: true,
      bare: true,
      slivers: <Widget>[
        pageBox(
          context,
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) {
              final bool beside = room.maxWidth >= 720;
              final double scale = <double>[
                1,
                (screen.height - 2 * Gap.l) / (deviceSize.height + 2 * _bezel),
                room.maxWidth / (deviceSize.width + 2 * _bezel),
              ].reduce(math.min).clamp(0.5, 1.0);
              final Widget device = DeviceFrame(
                scale: scale,
                child: _live(null),
              );
              if (!beside) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    head,
                    const SizedBox(height: Gap.l),
                    Center(child: device),
                    const SizedBox(height: Gap.xl),
                    parts,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        head,
                        const SizedBox(height: Gap.xl),
                        parts,
                      ],
                    ),
                  ),
                  const SizedBox(width: Gap.xxl),
                  device,
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A plain phone around [child], which is laid out at [deviceSize].
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({super.key, required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return SizedBox(
      width: (deviceSize.width + 2 * _bezel) * scale,
      height: (deviceSize.height + 2 * _bezel) * scale,
      child: FittedBox(
        child: Container(
          padding: const EdgeInsets.all(_bezel),
          decoration: BoxDecoration(
            color: const Color(0xFF050506),
            borderRadius: BorderRadius.circular(54),
            border: Border.all(
              color: shade.dark
                  ? const Color(0x33FFFFFF)
                  : const Color(0x66000000),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(44),
            child: SizedBox.fromSize(
              size: deviceSize,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: deviceSize,
                  padding: const EdgeInsets.only(top: 36, bottom: 16),
                  viewPadding: const EdgeInsets.only(top: 36, bottom: 16),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    RepaintBoundary(child: child),
                    // The camera.
                    const Positioned(
                      top: 10,
                      left: 147,
                      width: 96,
                      height: 24,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xFF050506),
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
