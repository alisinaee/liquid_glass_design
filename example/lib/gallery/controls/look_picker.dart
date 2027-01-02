/// The looks of the studio to pick from: a strip of small cards of real glass, each over the
/// background of its own scene.
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../design/tokens.dart';
import '../studio/state.dart';

/// A small still picture of [preset]: its glass over its background. Nothing in it moves, so
/// that many of them cost nothing after their first frame.
class LookSpecimen extends StatelessWidget {
  const LookSpecimen(this.preset, {super.key});

  final Preset preset;

  @override
  Widget build(BuildContext context) {
    final Wallpaper wallpaper = wallpaperOf(preset.wallpaper);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) {
              final Size size = room.biggest;
              final double side = size.shortestSide;
              // Round looks stay round; the others fill the card.
              final bool round = preset.radius >= 200;
              final Size glass = round
                  ? Size.square(side * 0.76)
                  : Size(size.width * 0.74, size.height * 0.68);
              // The values of a look are made for a side of 420: small glass is made
              // thicker than its size, so that its kind still shows.
              final double k = (glass.shortestSide / 230).clamp(0.2, 1.0);
              return GlassScene(
                background: CustomPaint(
                  size: Size.infinite,
                  painter: WallpaperPainter(
                    wallpaper,
                    AlwaysStoppedAnimation<WallpaperMoment>(
                      WallpaperMoment(wallpaper.still),
                    ),
                    MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
                child: Center(
                  child: GlassSurface(
                    thickness: 260,
                    spec: preset.spec.copyWith(
                      blurSigma: preset.spec.blurSigma * k,
                      rimBlurSigma: preset.spec.rimBlurSigma * k,
                      edgeWidth: preset.spec.edgeWidth * k,
                      edgeBend: preset.spec.edgeBend * k,
                      clearWidth: preset.spec.clearWidth * k,
                      waveHeight: preset.spec.waveHeight * k,
                      waveSize: preset.spec.waveSize * k,
                      shadowOpacity: preset.spec.shadowOpacity * 0.5,
                    ),
                    borderRadius: preset.radius * k,
                    cornerExponent: preset.spec.cornerExponent,
                    tint: preset.tint == 0 ? null : Color(preset.tint),
                    child: SizedBox.fromSize(size: glass),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One look as a card to press: its specimen, its name and, if there is room, what it is
/// like.
class LookCard extends StatelessWidget {
  const LookCard({
    super.key,
    required this.preset,
    required this.selected,
    required this.onPressed,
    this.height = 96,
    this.note = true,
  });

  final Preset preset;
  final bool selected;
  final VoidCallback onPressed;

  /// Of the specimen.
  final double height;
  final bool note;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return GlassPressable(
      onPressed: onPressed,
      semanticsLabel: 'Look: ${preset.name}',
      selected: selected,
      radius: Round.card,
      padding: const EdgeInsets.all(3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: height,
            clipBehavior: Clip.antiAlias,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? shade.accent : shade.line,
                width: selected ? 3 : 1,
              ),
            ),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
            child: LookSpecimen(preset),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xxs, Gap.xxs, Gap.xxs, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  preset.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Type.ui(shade.ink, weight: selected ? 700 : 500),
                ),
                if (note)
                  Text(
                    preset.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type(11, color: shade.dim, height: 1.3),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The looks in one row that scrolls sideways, with the chosen one in view.
class LookPicker extends StatefulWidget {
  const LookPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  /// The id of the chosen look; empty for none of them.
  final String selected;
  final ValueChanged<Preset> onChanged;

  /// Smaller cards with a name only.
  final bool compact;

  @override
  State<LookPicker> createState() => _LookPickerState();
}

class _LookPickerState extends State<LookPicker> {
  ScrollController? _scroll;

  double get _width => widget.compact ? 84 : 128;

  ScrollController _controller() {
    final int at = presets.indexOf(presetOf(widget.selected));
    return _scroll ??= ScrollController(
      initialScrollOffset: at < 2 ? 0 : (at - 1) * (_width + Gap.xs),
    );
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double height = widget.compact ? 56 : 84;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Looks',
      child: SizedBox(
        height: height + 6 + (widget.compact ? 24 : 38) * scale,
        child: ScrollConfiguration(
          behavior: const _Dragged(),
          child: ListView.separated(
            controller: _controller(),
            scrollDirection: Axis.horizontal,
            itemCount: presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.xs),
            itemBuilder: (BuildContext context, int i) => SizedBox(
              width: _width,
              child: Align(
                alignment: Alignment.topCenter,
                child: LookCard(
                  preset: presets[i],
                  selected:
                      widget.selected.isNotEmpty &&
                      presetOf(widget.selected).id == presets[i].id,
                  height: height,
                  note: !widget.compact,
                  onPressed: () => widget.onChanged(presets[i]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A mouse drags the strip too: there is no wheel that goes sideways.
class _Dragged extends MaterialScrollBehavior {
  const _Dragged();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
