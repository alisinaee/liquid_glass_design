import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/registry.dart';
import '../design/later.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';

/// A live part of a component on a small stage, which moves under the pointer, and its name
/// below, which opens its page. The stage grows into the stage of the page.
class ComponentTile extends StatelessWidget {
  const ComponentTile(
    this.component, {
    super.key,
    this.height = 240,
    this.caption,
    this.size,
    this.maxScale = 1.4,
  });

  final Component component;

  /// Of the stage.
  final double height;

  /// A shorter text than the summary of the component.
  final String? caption;

  /// The box the component is laid out in, where its own leaves it small.
  final Size? size;
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final ComponentInfo info = component.info;
    final spec = component.spec;
    final (String wallpaper, double phase) = lookOf(component);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Later(
          // The background alone until its turn: no empty hole, and cheap.
          placeholder: StagePlaceholder(
            wallpaper: wallpaper,
            phase: phase,
            height: height,
            radius: Round.card,
          ),
          builder: (BuildContext context) => Stage(
            natural: spec == null,
            heroTag: 'stage-${info.slug}',
            wallpaper: wallpaper,
            phase: phase,
            height: height,
            toolbar: false,
            playOnHover: true,
            radius: Round.card,
            fill: 0.72,
            maxScale: maxScale,
            size:
                size ??
                spec?.size ??
                Size(component.demo.width, component.demo.height),
            child: spec != null
                ? _SpecDemo(component)
                : Center(child: Builder(builder: component.demo.demo)),
          ),
        ),
        const SizedBox(height: Gap.xs),
        GlassPressable(
          onPressed: () => SiteNav.of(context).go('/${info.slug}'),
          semanticsLabel: 'Open ${info.name}',
          radius: Round.control,
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.xs,
            vertical: Gap.xs,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      info.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.ui(shade.ink, weight: 600),
                    ),
                    Text(
                      caption ?? info.summary,
                      maxLines: caption == null ? 3 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.ui(shade.dim, weight: 400),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.xs),
              Icon(Icons.arrow_forward_rounded, size: 18, color: shade.dim),
            ],
          ),
        ),
      ],
    );
  }
}

// A playground component with values of its own.
class _SpecDemo extends StatefulWidget {
  const _SpecDemo(this.component);

  final Component component;

  @override
  State<_SpecDemo> createState() => _SpecDemoState();
}

class _SpecDemoState extends State<_SpecDemo> {
  late final spec = widget.component.spec!;
  late var values = spec.defaults;

  @override
  Widget build(BuildContext context) => spec.build(
    context,
    values,
    (String id, Object v) => setState(() => values = values.set(id, v)),
  );
}
