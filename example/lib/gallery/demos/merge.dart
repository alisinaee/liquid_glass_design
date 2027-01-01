import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';

Widget _round(
  BuildContext context,
  IconData icon, {
  String? label,
  VoidCallback? onPressed,
  bool draggable = false,
  Object? glassId,
  Object? glassUnion,
  Color? tint,
  double side = 64,
}) => GlassSurface(
  glassId: glassId,
  glassUnion: glassUnion,
  tint: tint,
  onPressed: onPressed,
  draggable: draggable,
  interactive: draggable,
  semanticsLabel: label,
  borderRadius: side / 2,
  cornerExponent: 2,
  child: SizedBox.square(
    dimension: side,
    child: Icon(
      icon,
      size: 26,
      color: tint == null ? AppleTheme.of(context).colors.label : null,
    ),
  ),
);

// Less blur than usual, so that the one lens of a merged shape shows.
GlassOpticalSpec _clearer(BuildContext context) =>
    AppleTheme.of(context).glass.copyWith(blurSigma: 3, rimBlurSigma: 1);

/// A drop that can be pulled into a row of drops.
Widget _merge(BuildContext context) => SizedBox(
  width: 300,
  height: 188,
  child: GlassMerge(
    spacing: 28,
    spec: _clearer(context),
    child: Stack(
      children: <Widget>[
        for (final (int i, IconData icon) in <IconData>[
          Icons.photo_rounded,
          Icons.mic_rounded,
          Icons.videocam_rounded,
        ].indexed)
          Positioned(
            left: 33 + i * 74,
            top: 104,
            child: _round(context, icon, side: 72),
          ),
        Positioned(
          left: 181,
          top: 14,
          child: _round(
            context,
            Icons.open_with_rounded,
            label: 'Drop to pull',
            draggable: true,
            side: 72,
          ),
        ),
      ],
    ),
  ),
);

Widget _union(BuildContext context) => GlassMerge(
  spacing: 16,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _round(context, Icons.remove_rounded, glassUnion: 'zoom', side: 56),
          const SizedBox(width: 20),
          _round(context, Icons.add_rounded, glassUnion: 'zoom', side: 56),
          const SizedBox(width: 44),
          _round(context, Icons.my_location_rounded, side: 56),
        ],
      ),
    ],
  ),
);

/// A button that lets more buttons grow out of it, and takes them back.
Widget _morph(BuildContext context, {bool open = false}) => Keep<bool>(open, (
  BuildContext context,
  bool open,
  ValueChanged<bool> change,
) {
  Widget tool(IconData icon, String name) =>
      _round(context, icon, label: name, glassId: name, onPressed: () {});
  return SizedBox(
    width: 300,
    height: 190,
    child: GlassMerge(
      spacing: 24,
      spec: _clearer(context),
      child: Stack(
        children: <Widget>[
          if (open) ...<Widget>[
            Positioned(
              left: 36,
              top: 100,
              child: tool(Icons.photo_rounded, 'Photo'),
            ),
            Positioned(
              left: 118,
              top: 18,
              child: tool(Icons.mic_rounded, 'Audio'),
            ),
          ],
          Positioned(
            left: 112,
            top: 94,
            child: _round(
              context,
              open ? Icons.close_rounded : Icons.add_rounded,
              label: open ? 'Close tools' : 'Show tools',
              glassId: 'toggle',
              side: 76,
              onPressed: () => change(!open),
            ),
          ),
          if (open)
            Positioned(
              left: 200,
              top: 100,
              child: tool(Icons.videocam_rounded, 'Video'),
            ),
        ],
      ),
    ),
  );
});

final List<Entry> mergeEntries = <Entry>[
  Entry(
    slug: 'merge',
    name: 'GlassMerge',
    category: Category.material,
    summary:
        'Glass that comes closer than the spacing flows into one shape, with one rim and one '
        'shadow. Pull the lone drop into the others.',
    demo: _merge,
    states: <(String, WidgetBuilder)>[
      ('One shape at rest: glassUnion', _union),
    ],
    code: '''
GlassMerge(
  spacing: 28, // closer than this, glass flows together
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(draggable: true, child: Text('Two')),
    ],
  ),
)

// One shape, however far apart:
GlassSurface(glassUnion: 'zoom', child: minus)
GlassSurface(glassUnion: 'zoom', child: plus)''',
  ),
  Entry(
    slug: 'morph',
    name: 'Morphing',
    category: Category.material,
    summary:
        'Glass that appears in a GlassMerge grows out of its neighbour and melts back into it. '
        'Press the button.',
    demo: _morph,
    shot: (BuildContext context) => _morph(context, open: true),
    code: '''
GlassMerge(
  spacing: 24,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (open)
        const GlassSurface(glassId: 'photo', child: Icon(Icons.photo)),
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)''',
  ),
];
