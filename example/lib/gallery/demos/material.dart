import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';
import 'merge.dart';

Widget _label(BuildContext context, String text, {double size = 15}) => Text(
  text,
  style: AppleTheme.of(context).typography.subheadline.copyWith(
    color: AppleTheme.of(context).colors.label,
    fontSize: size,
    fontWeight: FontWeight.w600,
  ),
);

/// A piece of glass with a word on it.
Widget _piece(
  BuildContext context,
  String text, {
  GlassOpticalSpec? spec,
  double width = 120,
  double height = 80,
  double radius = 28,
}) => GlassSurface(
  spec: spec,
  borderRadius: radius,
  child: SizedBox(
    width: width,
    height: height,
    child: Center(child: _label(context, text, size: 14)),
  ),
);

const List<(String, GlassOpticalSpec)> _presets = <(String, GlassOpticalSpec)>[
  ('Regular', GlassOpticalSpec.iosRegular),
  ('Clear', GlassOpticalSpec.iosClear),
  ('Frosted', GlassOpticalSpec.frosted),
  ('Droplet', GlassOpticalSpec.droplet),
];

Widget _variants(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  alignment: WrapAlignment.center,
  children: <Widget>[
    for (final (String name, GlassOpticalSpec spec) in _presets)
      _piece(context, name, spec: spec, width: 132, height: 72),
  ],
);

const List<(String, Color)> _colours = <(String, Color)>[
  ('Blue', Color(0xFF007AFF)),
  ('Green', Color(0xFF1E9E48)),
  ('Orange', Color(0xFFFF9500)),
  ('Pink', Color(0xFFE0245E)),
];

Widget _tints(BuildContext context) => Keep<double>(0.75, (
  BuildContext context,
  double strength,
  ValueChanged<double> change,
) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      GlassLayerGroup(
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final (String name, Color colour) in _colours)
              GlassSurface(
                tint: colour.withValues(alpha: strength),
                borderRadius: 28,
                child: SizedBox(
                  width: 140,
                  height: 62,
                  child: Center(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: 292,
        child: GlassSlider(
          value: strength,
          min: 0.4,
          semanticsLabel: 'Tint strength',
          onChanged: change,
        ),
      ),
    ],
  );
});

Widget _corners(BuildContext context, double exponent, String text) =>
    Container(
      width: 120,
      height: 96,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: const Color(0xFF0066D6),
        shape: SuperellipseBorder(
          radius: 36,
          cornerExponent: exponent,
          side: const BorderSide(color: Colors.white, width: 2),
        ),
      ),
      child: Text(
        text,
        style: AppleTheme.of(context).typography.footnote.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

class _SpringDot extends StatefulWidget {
  const _SpringDot(this.name, this.damping);

  final String name;
  final double damping;

  @override
  State<_SpringDot> createState() => _SpringDotState();
}

class _SpringDotState extends State<_SpringDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
  );
  bool _end = false;

  void _go() {
    _end = !_end;
    final double to = _end ? 1 : 0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = to;
    } else {
      _at.animateWith(
        GlassSpring(
          start: _at.value,
          end: to,
          dampingRatio: widget.damping,
          frequency: 1.6,
        ),
      );
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Semantics(
      button: true,
      label: '${widget.name} spring, damping ${widget.damping}. Run',
      excludeSemantics: true,
      child: InkWell(
        onTap: _go,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _label(context, '${widget.name} · ${widget.damping}', size: 13),
              const SizedBox(height: 6),
              SizedBox(
                height: 24,
                child: AnimatedBuilder(
                  animation: _at,
                  builder: (BuildContext context, _) => Align(
                    // The track leaves room for the overshoot.
                    alignment: Alignment(-0.8 + 1.6 * _at.value, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colors.sky.plate,
                      ),
                      child: const SizedBox.square(dimension: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _jelly(BuildContext context) => GlassSurface(
  draggable: true,
  interactive: true,
  stretch: 1.6,
  borderRadius: 44,
  semanticsLabel: 'Glass that can be pulled',
  child: SizedBox(
    width: 180,
    height: 110,
    child: Center(child: _label(context, 'Pull me')),
  ),
);

// One row of pieces with deep shadows, close enough to fall on each other.
Widget _row(BuildContext context, {required bool grouped}) {
  final GlassOpticalSpec spec = AppleTheme.of(context).glass.copyWith(
    shadowOpacity: 0.85,
    shadowSize: 120,
    shadowOffsetY: 0,
    rimStrength: 1.8,
    // Apart, each piece is lit from its own side.
  );
  final GlassLight one = GlassLight(angleDegrees: 300);
  Widget piece(int i) => _piece(
    context,
    <String>['One', 'Two', 'Three'][i],
    spec: grouped
        ? spec
        : spec.copyWith(lightAngleDegrees: <double>[300, 60, 180][i]),
    width: 92,
    height: 62,
    radius: 22,
  );
  // Overlapping, so that it shows on whom each one casts its shadow.
  final Widget row = SizedBox(
    width: 240,
    height: 62,
    child: Stack(
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Positioned(
            left: i * 74,
            child: grouped ? piece(i) : GlassLayerGroup(child: piece(i)),
          ),
      ],
    ),
  );
  return grouped ? GlassLayerGroup(light: one, child: row) : row;
}

Widget _group(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    Plate(child: _label(context, 'On their own', size: 12)),
    const SizedBox(height: 6),
    _row(context, grouped: false),
    const SizedBox(height: 14),
    Plate(child: _label(context, 'In one GlassLayerGroup', size: 12)),
    const SizedBox(height: 6),
    _row(context, grouped: true),
  ],
);

/// Three pieces lit from three sides, each with its lamp on that side.
Widget _lamps(BuildContext context) {
  final GlassOpticalSpec base = AppleTheme.of(context).glass;
  Widget lit(String name, double degrees, IconData arrow) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      _piece(
        context,
        name,
        spec: base.copyWith(
          lightAngleDegrees: degrees,
          rimStrength: 3,
          rimWidth: 3,
          gloss: 1,
          lightSpread: 0.7,
          lightFar: 0.05,
          innerDark: 0.8,
        ),
        width: 92,
        height: 92,
        radius: 46,
      ),
      const SizedBox(height: 10),
      Plate(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(arrow, size: 16, color: AppleTheme.of(context).colors.label),
            const SizedBox(width: 4),
            _label(context, '${degrees.round()}°', size: 12),
          ],
        ),
      ),
    ],
  );
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      lit('Left', 270, Icons.west_rounded),
      const SizedBox(width: 12),
      lit('Above', 0, Icons.north_rounded),
      const SizedBox(width: 12),
      lit('Right', 90, Icons.east_rounded),
    ],
  );
}

class _Lit extends StatefulWidget {
  const _Lit();

  @override
  State<_Lit> createState() => _LitState();
}

class _LitState extends State<_Lit> {
  final GlassLight _light = GlassLight(spin: 45);

  @override
  Widget build(BuildContext context) => GlassLayerGroup(
    light: _light,
    child: _piece(context, 'Moving light', width: 200, height: 110, radius: 40),
  );
}

const List<(String, double, Color)> _springs = <(String, double, Color)>[
  ('Bouncy 0.35', 0.35, Color(0xFFFF9F0A)),
  ('Snappy 0.7', 0.7, Color(0xFF30D5C8)),
  ('Critical 1.0', 1, Color(0xFFBF7AF0)),
];

/// The way each spring takes from the lower line to the upper one, over a second and a half.
class _CurvePainter extends CustomPainter {
  const _CurvePainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double value) => size.height * (1 - value / 1.4);
    final Paint guide = Paint()
      ..color = ink.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (final double v in <double>[0, 1]) {
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y(v)), Offset(x + 4, y(v)), guide);
      }
    }
    for (final (_, double damping, Color color) in _springs) {
      final GlassSpring spring = GlassSpring(
        start: 0,
        end: 1,
        dampingRatio: damping,
        frequency: 1.6,
      );
      final Path path = Path()..moveTo(0, y(0));
      for (double x = 1; x <= size.width; x++) {
        path.lineTo(x, y(spring.x(x / size.width * 1.5)));
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.ink != ink;
}

Widget _curves(BuildContext context) => GlassSurface(
  borderRadius: 30,
  padding: const EdgeInsets.all(16),
  child: SizedBox(
    width: 260,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 104,
          width: double.infinity,
          child: CustomPaint(
            painter: _CurvePainter(AppleTheme.of(context).colors.label),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            for (final (String name, _, Color color) in _springs)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(width: 10, height: 3, color: color),
                  const SizedBox(width: 4),
                  _label(context, name, size: 11),
                ],
              ),
          ],
        ),
      ],
    ),
  ),
);

class _ScenePainter extends CustomPainter {
  const _ScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF14213D),
    );
    const List<int> colors = <int>[
      0xFFFCA311,
      0xFFE5E5E5,
      0xFFEF476F,
      0xFF06D6A0,
    ];
    for (int i = 0; i * 18 < size.width + size.height; i++) {
      canvas.drawLine(
        Offset(i * 18, 0),
        Offset(i * 18 - size.height, size.height),
        Paint()
          ..strokeWidth = 7
          ..color = Color(colors[i % colors.length]),
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => false;
}

Widget _scene(BuildContext context) => ClipRRect(
  borderRadius: BorderRadius.circular(20),
  child: SizedBox(
    width: 300,
    height: 170,
    child: GlassScene(
      background: const CustomPaint(painter: _ScenePainter()),
      child: Center(
        child: GlassSurface(
          spec: GlassOpticalSpec.iosClear,
          draggable: true,
          interactive: true,
          borderRadius: 36,
          semanticsLabel: 'Clear glass over stripes',
          child: const SizedBox(
            width: 150,
            height: 76,
            child: Center(
              child: Text(
                'Drag me',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  shadows: <Shadow>[Shadow(blurRadius: 6)],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

final List<Entry> materialEntries = <Entry>[
  Entry(
    slug: 'surface',
    shotWidth: 236,
    name: 'GlassSurface',
    category: Category.material,
    summary:
        'The material itself. It bends, blurs and tints what lies behind it, catches light on '
        'its rim and throws a shadow. Every other piece of the kit is made of it.',
    demo: (BuildContext context) =>
        _piece(context, 'Glass', width: 220, height: 120, radius: 40),
    states: <(String, WidgetBuilder)>[
      (
        'Pressable',
        (BuildContext context) => GlassSurface(
          onPressed: () {},
          hoverScale: 0.04,
          hoverGlow: 0.2,
          semanticsLabel: 'Pressable glass',
          child: SizedBox(
            width: 140,
            height: 72,
            child: Center(child: _label(context, 'Press me')),
          ),
        ),
      ),
    ],
    code: '''
GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(24),
  child: const Text('Glass'),
)''',
  ),
  Entry(
    slug: 'variants',
    shotWidth: 276,
    name: 'GlassOpticalSpec',
    category: Category.material,
    summary:
        'Four looks. Regular for most controls, clear only over rich pictures, frosted where '
        'text must stay calm, droplet as a lens.',
    demo: _variants,
    code: '''
GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)''',
  ),
  Entry(
    slug: 'tint',
    width: 300,
    shotWidth: 300,
    name: 'Tint',
    category: Category.material,
    summary:
        'A colour in the glass: what lies behind still shows through it. Its alpha says how '
        'strong it is. A look can also be darker or lighter.',
    demo: _tints,
    code: '''
GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)

// Only darker or lighter, from -1 to 1:
GlassSurface(spec: AppleTheme.of(context).glass.copyWith(tint: 0.35), child: child)''',
  ),
  Entry(
    slug: 'corners',
    shotWidth: 256,
    name: 'SuperellipseBorder',
    category: Category.material,
    summary: 'Continuous corners: the curve starts early and never kinks.',
    demo: (BuildContext context) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _corners(context, 2, 'Circular'),
        const SizedBox(width: 16),
        _corners(context, 5, 'Continuous'),
      ],
    ),
    code: '''
Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)''',
  ),
  Entry(
    slug: 'springs',
    shotWidth: 292,
    name: 'GlassSpring',
    category: Category.material,
    summary:
        'Movement is made of damped springs, the same at every frame rate. Glass can be pulled '
        'like jelly. Less damping swings past the end before it settles.',
    demo: _curves,
    states: <(String, WidgetBuilder)>[
      ('Glass that can be pulled', _jelly),
      (
        'Tap a dot to run it',
        (BuildContext context) => const Plate(
          child: SizedBox(
            width: 260,
            child: Column(
              children: <Widget>[
                _SpringDot('Bouncy', 0.35),
                _SpringDot('Snappy', 0.7),
                _SpringDot('Critical', 1),
              ],
            ),
          ),
        ),
      ),
    ],
    code: '''
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);''',
  ),
  Entry(
    slug: 'layer-group',
    shotWidth: 284,
    name: 'GlassLayerGroup',
    category: Category.material,
    summary:
        'Pieces that belong together share one light and one copy of the screen, and their '
        'shadows never fall on each other.',
    demo: _group,
    code: '''
GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(child: Text('Two')),
    ],
  ),
)''',
  ),
  ...mergeEntries,
  Entry(
    slug: 'light',
    shotWidth: 300,
    name: 'GlassLight',
    category: Category.material,
    summary: 'The light on the rim can come from anywhere, and can go round.',
    demo: _lamps,
    width: 300,
    states: <(String, WidgetBuilder)>[
      ('Going round', (BuildContext context) => const _Lit()),
    ],
    code: '''
final light = GlassLight(angleDegrees: 325, spin: 45); // keep it in a State

GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
)''',
  ),
  Entry(
    slug: 'scene',
    shotWidth: 300,
    name: 'GlassScene',
    category: Category.material,
    summary:
        'On the web and with Skia, glass bends what is given to it as the background of a '
        'scene. With Impeller it reads the live screen.',
    demo: _scene,
    code: '''
GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)''',
  ),
];
