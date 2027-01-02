import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Neon that lights the glass: a sign over a turning card, a lit button, merged drops between
/// two tubes and a lamp that is not seen itself. The switch turns the tubes off and on.
///
/// It draws no background of its own: it looks best on a dark one.
class NeonDemo extends StatefulWidget {
  const NeonDemo({super.key});

  @override
  State<NeonDemo> createState() => _NeonDemoState();
}

class _NeonDemoState extends State<NeonDemo> {
  static const Color _cyan = Color(0xFF00E5FF);
  static const Color _amber = Color(0xFFFFB020);
  static const Color _green = Color(0xFF30D158);

  bool _on = true;
  bool _lamp = false;

  @override
  Widget build(BuildContext context) {
    return GlassGlowScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          NeonText('Open late', on: _on, style: const TextStyle(fontSize: 54)),
          const SizedBox(height: 14),
          GlassCard(
            tilt: GlassTilt.card,
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 260,
              child: Column(
                children: <Widget>[
                  const Text('The sign lights the rim of this card.'),
                  const SizedBox(height: 14),
                  NeonPath(
                    size: const Size(200, 18),
                    color: _amber,
                    glow: 10,
                    reach: 110,
                    on: _on,
                    path: _wave,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              NeonIcon(
                Icons.favorite,
                size: 56,
                on: _on,
                semanticLabel: 'Heart',
              ),
              const SizedBox(width: 22),
              GlassMerge(
                spacing: 28,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final double size in <double>[84, 62]) ...<Widget>[
                      GlassSurface(
                        borderRadius: size / 2,
                        child: SizedBox.square(dimension: size),
                      ),
                      if (size == 84) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 22),
              NeonIcon(
                Icons.music_note,
                size: 56,
                color: _cyan,
                on: _on,
                semanticLabel: 'Music',
              ),
            ],
          ),
          const SizedBox(height: 28),
          GlassSurface(
            borderRadius: 32,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
            onPressed: () => setState(() => _on = !_on),
            semanticsLabel: _on ? 'Turn the neon off' : 'Turn the neon on',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                NeonIcon(
                  Icons.power_settings_new,
                  filled: true,
                  size: 30,
                  color: _cyan,
                  on: _on,
                ),
                const SizedBox(width: 10),
                const ExcludeSemantics(child: Text('Neon')),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlassGlow(
                color: _green,
                intensity: _lamp ? 1 : 0,
                child: GlassSwitch(
                  value: _lamp,
                  semanticsLabel: 'Lamp without a tube',
                  onChanged: (bool value) => setState(() => _lamp = value),
                ),
              ),
              const SizedBox(width: 14),
              const GlassCard(child: Text('A GlassGlow: light with no tube')),
            ],
          ),
        ],
      ),
    );
  }

  static Path _wave(Size size) {
    final double mid = size.height / 2;
    final Path path = Path()..moveTo(0, mid);
    const int waves = 4;
    for (int i = 0; i < waves; i++) {
      final double w = size.width / waves;
      path.quadraticBezierTo(
        w * (i + 0.5),
        i.isEven ? 0 : size.height,
        w * (i + 1),
        mid,
      );
    }
    return path;
  }
}
