/// Live stages of SwiftUI's names for the glass: the effect, concentric corners, the
/// background that runs on and the inspector.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import 'common.dart';

// GlassEffect

const Map<int, String> _tints = <int, String>{
  0: 'None',
  0x8C0A84FF: 'Blue',
  0x8CBF5AF2: 'Violet',
  0x8C30D158: 'Green',
  0x8CFF9F0A: 'Amber',
};

String _effectCode(Values v) {
  final String kind = v.choice('glass');
  final String shape = v.choice('shape');
  final Color? tint = v.colour('tint');
  final String glass =
      'Glass.$kind'
      '${tint == null ? '' : '.tint(const ${dartColour(tint)})'}'
      '${v.flag('interactive') ? '.interactive()' : ''}';
  final String child = shape == 'circle'
      ? 'const Icon(Icons.play_arrow)'
      : "const Text('Liquid Glass')";
  return dartCall('$child.glassEffect', <(String, String?)>[
    ('glass', glass == 'Glass.regular' ? null : glass),
    (
      'shape',
      switch (shape) {
        'circle' => 'const GlassShape.circle()',
        'rounded' =>
          'const GlassShape.roundedRectangle(${n(v.number('radius'))})',
        _ => null,
      },
    ),
    ('padding', 'const EdgeInsets.all(20)'),
  ]);
}

Widget _effect(BuildContext context, Values v, SetValue set) {
  final String shape = v.choice('shape');
  final Glass glass = switch (v.choice('glass')) {
    'clear' => Glass.clear,
    'identity' => Glass.identity,
    _ => Glass.regular,
  }.tint(v.colour('tint')).interactive(v.flag('interactive'));
  final Widget child = shape == 'circle'
      ? Icon(Icons.play_arrow_rounded, size: 52, color: inkOf(context))
      : say(context, 'Liquid Glass', size: 28, weight: FontWeight.w700);
  return Center(
    child: child.glassEffect(
      glass: glass,
      shape: switch (shape) {
        'circle' => const GlassShape.circle(),
        'rounded' => GlassShape.roundedRectangle(v.number('radius')),
        _ => const GlassShape.capsule(),
      },
      padding: shape == 'circle'
          ? const EdgeInsets.all(28)
          : const EdgeInsets.symmetric(horizontal: 36, vertical: 26),
    ),
  );
}

const ComponentSpec glassEffectSpec = ComponentSpec(
  size: Size(300, 140),
  wallpaper: 'ribbon',
  build: _effect,
  code: _effectCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'glass',
      'Glass',
      initial: 'regular',
      options: <String, String>{
        'regular': 'Regular',
        'clear': 'Clear',
        'identity': 'Identity',
      },
    ),
    ChoiceControl(
      'shape',
      'Shape',
      initial: 'capsule',
      options: <String, String>{
        'capsule': 'Capsule',
        'circle': 'Circle',
        'rounded': 'Rounded',
      },
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 22,
      min: 8,
      max: 40,
      unit: ' px',
    ),
    ColourControl('tint', 'Tint', options: _tints),
    FlagControl('interactive', 'Interactive', initial: true),
  ],
  variants: <Variant>[
    Variant('Capsule', <String, Object>{}),
    Variant('Tinted', <String, Object>{'tint': 0x8C0A84FF}),
    Variant('Circle', <String, Object>{'shape': 'circle', 'tint': 0x8CBF5AF2}),
    Variant('Clear, rounded', <String, Object>{
      'glass': 'clear',
      'shape': 'rounded',
    }),
  ],
);

// Concentric corners

String _concentricCode(Values v) {
  final int levels = v.number('levels').round();
  String child = '';
  for (int i = levels; i > 0; i--) {
    child = dartCall('GlassConcentricRectangle', <(String, String?)>[
      ('inset', n(v.number('inset'))),
      ('minimum', unless(n(v.number('minimum')), '0', n(v.number('minimum')))),
      ('color', 'Color(0x1CFFFFFF)'),
      ('child', child.isEmpty ? null : child),
    ]);
  }
  return dartCall('const GlassSurface', <(String, String?)>[
    ('borderRadius', n(v.number('radius'))),
    (
      'child',
      dartCall('SizedBox', <(String, String?)>[
        ('width', '250'),
        ('height', '170'),
        ('child', child),
      ]),
    ),
  ]);
}

Widget _concentric(BuildContext context, Values v, SetValue set) {
  final int levels = v.number('levels').round();
  final Color ink = inkOf(context);
  Widget child = Center(child: Icon(Icons.album_rounded, size: 34, color: ink));
  for (int i = levels; i > 0; i--) {
    child = GlassConcentricRectangle(
      inset: v.number('inset'),
      minimum: v.number('minimum'),
      color: ink.withValues(alpha: 0.11),
      child: child,
    );
  }
  return Center(
    child: GlassSurface(
      borderRadius: v.number('radius'),
      child: SizedBox(width: 250, height: 170, child: child),
    ),
  );
}

const ComponentSpec concentricSpec = ComponentSpec(
  size: Size(270, 190),
  wallpaper: 'arcs',
  build: _concentric,
  code: _concentricCode,
  controls: <Control<Object>>[
    NumberControl(
      'radius',
      'Outer radius',
      initial: 44,
      min: 16,
      max: 64,
      unit: ' px',
    ),
    NumberControl('inset', 'Inset', initial: 12, min: 4, max: 24, unit: ' px'),
    NumberControl(
      'minimum',
      'Smallest radius',
      initial: 6,
      min: 0,
      max: 20,
      unit: ' px',
    ),
    CountControl('levels', 'Shapes inside', initial: 2, min: 1, max: 3),
  ],
  variants: <Variant>[
    Variant('Card', <String, Object>{}),
    Variant('Very round', <String, Object>{'radius': 64.0, 'levels': 3.0}),
    Variant('Tight', <String, Object>{'inset': 5.0, 'radius': 28.0}),
    Variant('One inside', <String, Object>{'levels': 1.0, 'inset': 16.0}),
  ],
);

// Background extension

/// A picture drawn here: a sun going down behind two ridges.
class Dusk extends CustomPainter {
  const Dusk();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF1E1B4B),
            Color(0xFF7C2D92),
            Color(0xFFF97316),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      Offset(w * 0.32, h * 0.52),
      h * 0.22,
      Paint()..color = const Color(0xFFFDE68A),
    );
    Path ridge(double y, double lift, double peak) => Path()
      ..moveTo(0, h * y)
      ..quadraticBezierTo(w * peak, h * (y - lift), w * 0.62, h * y)
      ..quadraticBezierTo(w * 0.84, h * (y + 0.1), w, h * (y - 0.14))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ridge(0.68, 0.3, 0.24),
      Paint()..color = const Color(0xFF3B1D6E),
    );
    canvas.drawPath(
      ridge(0.82, -0.12, 0.3),
      Paint()..color = const Color(0xFF14103A),
    );
  }

  @override
  bool shouldRepaint(Dusk old) => false;
}

String _extensionCode(Values v) {
  final String e = n(v.number('extent'));
  return dartCall('GlassBackgroundExtension', <(String, String?)>[
    (
      'extent',
      switch (v.choice('side')) {
        'bottom' => 'const EdgeInsets.only(bottom: $e)',
        'all' => 'const EdgeInsets.all($e)',
        _ => 'const EdgeInsetsDirectional.only(start: $e)',
      },
    ),
    ('blurSigma', unless(n(v.number('blur')), '18', n(v.number('blur')))),
    ('child', "Image.asset('assets/dusk.webp', fit: BoxFit.cover)"),
  ]);
}

Widget _extension(BuildContext context, Values v, SetValue set) {
  final double e = v.number('extent');
  final String side = v.choice('side');
  final Color ink = inkOf(context);
  return Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: 330,
        height: 210,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: GlassBackgroundExtension(
                extent: switch (side) {
                  'bottom' => EdgeInsets.only(bottom: e),
                  'all' => EdgeInsets.all(e),
                  _ => EdgeInsetsDirectional.only(start: e),
                },
                blurSigma: v.number('blur'),
                child: const CustomPaint(size: Size.infinite, painter: Dusk()),
              ),
            ),
            if (side == 'start')
              PositionedDirectional(
                start: 8,
                top: 8,
                bottom: 8,
                width: e - 16,
                child: GlassSurface(
                  borderRadius: 18,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 18,
                    children: <Widget>[
                      for (final IconData i in const <IconData>[
                        Icons.home_rounded,
                        Icons.photo_rounded,
                        Icons.map_rounded,
                      ])
                        Icon(i, color: ink),
                    ],
                  ),
                ),
              ),
            if (side == 'bottom')
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                height: e - 16,
                child: GlassSurface(
                  borderRadius: 40,
                  child: Center(
                    child: say(context, 'Dusk over the ridge', size: 13),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

const ComponentSpec backgroundExtensionSpec = ComponentSpec(
  size: Size(340, 220),
  wallpaper: 'grid',
  build: _extension,
  code: _extensionCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'side',
      'Carried on',
      initial: 'start',
      options: <String, String>{
        'start': 'Sidebar',
        'bottom': 'Below',
        'all': 'All round',
      },
    ),
    NumberControl(
      'extent',
      'How far',
      initial: 76,
      min: 56,
      max: 100,
      unit: ' px',
    ),
    NumberControl('blur', 'Blur', initial: 18, min: 0, max: 30),
  ],
  variants: <Variant>[
    Variant('Under a sidebar', <String, Object>{}),
    Variant('Under a footer', <String, Object>{
      'side': 'bottom',
      'extent': 60.0,
    }),
    Variant('All round', <String, Object>{'side': 'all', 'extent': 56.0}),
    Variant('Sharp mirror', <String, Object>{'blur': 0.0, 'extent': 96.0}),
  ],
);

// Inspector

String _inspectorCode(Values v) =>
    dartCall('GlassInspector', <(String, String?)>[
      ('isPresented', 'open'),
      ('onDismiss', '() => setState(() => open = false)'),
      ('width', unless(n(v.number('width')), '320', n(v.number('width')))),
      ('breakpoint', v.choice('layout') == 'sheet' ? '1000' : null),
      ('inspector', "const Text('Details')"),
      ('child', "const Text('Document')"),
    ]);

Widget _inspector(BuildContext context, Values v, SetValue set) {
  final bool shown = v.flag('shown');
  Widget line(String name, String value) => Row(
    children: <Widget>[
      Expanded(child: say(context, name, size: 13, dim: 0.85)),
      say(context, value, size: 13),
    ],
  );
  return Center(
    // The dim of the sheet ends in round corners.
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        width: 460,
        height: 270,
        child: GlassInspector(
          isPresented: shown,
          onDismiss: () => set('shown', false),
          width: v.number('width'),
          breakpoint: v.choice('layout') == 'sheet' ? 1000 : 300,
          inspector: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: <Widget>[
              say(context, 'Details', size: 17),
              line('Kind', 'Photo'),
              line('Size', '2.4 MB'),
              line('Taken', 'Today'),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: <Widget>[
                say(context, 'Harbour at dusk', size: 17),
                GlassButton(
                  onPressed: () => set('shown', !shown),
                  child: Text(shown ? 'Hide details' : 'Show details'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const ComponentSpec inspectorSpec = ComponentSpec(
  size: Size(470, 280),
  wallpaper: 'grid',
  calm: true,
  build: _inspector,
  code: _inspectorCode,
  controls: <Control<Object>>[
    FlagControl('shown', 'Shown', initial: true),
    ChoiceControl(
      'layout',
      'Layout',
      initial: 'column',
      options: <String, String>{'column': 'Column', 'sheet': 'Sheet'},
    ),
    NumberControl(
      'width',
      'Column width',
      initial: 190,
      min: 150,
      max: 240,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Column', <String, Object>{}),
    Variant('Wide column', <String, Object>{'width': 240.0}),
    Variant('Sheet', <String, Object>{'layout': 'sheet'}),
    Variant('Put away', <String, Object>{'shown': false}),
  ],
);
