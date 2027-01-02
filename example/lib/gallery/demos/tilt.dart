import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Glass that turns in space under the pointer or a finger: a card with layers at several
/// heights, a button and a round button, and the presets to pick from.
///
/// It draws no background of its own: put it on a busy one.
class TiltDemo extends StatefulWidget {
  const TiltDemo({super.key});

  @override
  State<TiltDemo> createState() => _TiltDemoState();
}

class _TiltDemoState extends State<TiltDemo> {
  static const List<(String, GlassTilt?)> _presets = <(String, GlassTilt?)>[
    ('Off', null),
    ('Subtle', GlassTilt.subtle),
    ('Card', GlassTilt.card),
    ('Button', GlassTilt.button),
  ];

  int _preset = 2;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final GlassTilt? tilt = _presets[_preset].$2;
    TextStyle style(
      double size, [
      FontWeight weight = FontWeight.w600,
      Color? colour,
    ]) => theme.typography.subheadline.copyWith(
      color: colour ?? theme.colors.label,
      fontSize: size,
      fontWeight: weight,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        GlassCard(
          tilt: tilt,
          padding: const EdgeInsets.all(28),
          child: SizedBox(
            width: 280,
            height: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GlassDepth(
                  z: 36,
                  child: Text('Aurora', style: style(30, FontWeight.w700)),
                ),
                const SizedBox(height: 6),
                GlassDepth(
                  z: 20,
                  child: Text(
                    'Three layers float above the face.',
                    style: style(
                      14,
                      FontWeight.w500,
                      theme.colors.secondaryLabel,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    GlassDepth(
                      z: 8,
                      child: Text('•••• 2048', style: style(15)),
                    ),
                    GlassDepth(
                      z: 28,
                      child: Icon(
                        Icons.contactless_rounded,
                        size: 30,
                        color: theme.colors.label,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            GlassButton(
              tilt: tilt == null ? null : GlassTilt.button,
              controlSize: GlassControlSize.extraLarge,
              onPressed: () {},
              child: const Text('Press me'),
            ),
            const SizedBox(width: 24),
            GlassButton(
              tilt: tilt == null ? null : GlassTilt.button,
              variant: GlassButtonVariant.icon,
              controlSize: GlassControlSize.extraLarge,
              shape: GlassButtonShape.circle,
              semanticsLabel: 'Favourite',
              onPressed: () {},
              child: const Icon(Icons.favorite_rounded),
            ),
          ],
        ),
        const SizedBox(height: 32),
        GlassLayerGroup(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (final (int i, (String name, _)) in _presets.indexed)
                GlassButton(
                  variant: i == _preset
                      ? GlassButtonVariant.prominent
                      : GlassButtonVariant.regular,
                  controlSize: GlassControlSize.small,
                  onPressed: () => setState(() => _preset = i),
                  child: Text(name),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
