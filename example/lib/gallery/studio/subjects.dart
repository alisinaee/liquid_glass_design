/// Pieces of real UI made of the kit, on glass with the look of the studio, so that the look
/// is seen on something that is used.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'state.dart';

/// The size each is drawn at.
const Map<StudioSubject, Size> subjectSizes = <StudioSubject, Size>{
  StudioSubject.card: Size(340, 248),
  StudioSubject.controls: Size(372, 268),
  StudioSubject.player: Size(390, 216),
};

class SubjectView extends StatefulWidget {
  const SubjectView({super.key, required this.state});

  final StudioState state;

  @override
  State<SubjectView> createState() => _SubjectViewState();
}

class _SubjectViewState extends State<SubjectView> {
  int _tab = 0;
  bool _on = true;
  bool _playing = true;
  double _at = 0.34;

  @override
  Widget build(BuildContext context) {
    final StudioState state = widget.state;
    // Light glass has dark writing.
    final bool light = state.spec.tint > 0.25;
    final AppleThemeData base = light
        ? AppleThemeData.light()
        : AppleThemeData.dark();
    final AppleThemeData theme = base.copyWith(
      colors: base.colors.copyWith(secondaryLabel: base.colors.label),
      glass: state.spec,
    );
    final Color ink = theme.colors.label;
    // Clear glass gives writing nothing to stand on: a soft shadow keeps it readable.
    final List<Shadow> shadows = <Shadow>[
      Shadow(
        color: light ? const Color(0x99FFFFFF) : const Color(0xB3000000),
        blurRadius: 10,
      ),
    ];
    final Color? tint = state.tint == 0 ? null : Color(state.tint);
    Widget glass(Widget child, {EdgeInsets? padding, double? radius}) =>
        GlassSurface(
          glassId: 'subject',
          spec: state.spec,
          borderRadius: radius ?? state.subjectRadius,
          cornerExponent: state.spec.cornerExponent,
          tint: tint,
          padding: padding ?? const EdgeInsets.all(20),
          child: child,
        );
    final Size size = subjectSizes[state.subject]!;
    return AppleTheme(
      data: theme,
      child: DefaultTextStyle.merge(
        style: type(14, color: ink).copyWith(shadows: shadows),
        child: IconTheme.merge(
          data: IconThemeData(color: ink, shadows: shadows),
          child: SizedBox.fromSize(
            size: size,
            child: GlassLayerGroup(
              child: switch (state.subject) {
                StudioSubject.card => _card(glass, ink, shadows),
                StudioSubject.controls => _controls(ink, shadows),
                StudioSubject.player => _player(glass, ink, shadows),
                StudioSubject.shapes => const SizedBox.shrink(),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(
    Widget Function(Widget child, {EdgeInsets? padding, double? radius}) glass,
    Color ink,
    List<Shadow> shadows,
  ) {
    TextStyle text(double size, [int weight = 500]) => type(
      size,
      weight: weight,
      color: ink,
      height: 1.25,
    ).copyWith(shadows: shadows);
    return glass(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('Lisbon', style: text(18, 600)),
              const Spacer(),
              const Icon(Icons.wb_sunny_rounded, size: 28),
            ],
          ),
          Text('24°', style: text(64, 300)),
          Text('Sunny, light wind from the sea', style: text(14)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final (String hour, IconData icon, String degrees)
                  in const <(String, IconData, String)>[
                    ('Now', Icons.wb_sunny_rounded, '24°'),
                    ('13', Icons.wb_sunny_rounded, '26°'),
                    ('14', Icons.wb_cloudy_rounded, '25°'),
                    ('15', Icons.cloud_rounded, '23°'),
                    ('16', Icons.water_drop_rounded, '21°'),
                  ])
                Column(
                  children: <Widget>[
                    Text(hour, style: text(12)),
                    const SizedBox(height: 4),
                    Icon(icon, size: 18),
                    const SizedBox(height: 4),
                    Text(degrees, style: text(13, 600)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controls(Color ink, List<Shadow> shadows) {
    final GlassOpticalSpec spec = widget.state.spec;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: GlassButton(
                onPressed: () {},
                spec: spec,
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: Gap.s),
            Expanded(
              child: GlassButton(
                onPressed: () {},
                spec: spec,
                variant: GlassButtonVariant.prominent,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
        GlassCard(
          spec: spec,
          borderRadius: widget.state.radius.clamp(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: 12),
          child: Row(
            children: <Widget>[
              const Icon(Icons.wifi_rounded),
              const SizedBox(width: Gap.s),
              const Expanded(child: Text('Wi-Fi')),
              GlassSwitch(
                value: _on,
                semanticsLabel: 'Wi-Fi',
                onChanged: (bool v) => setState(() => _on = v),
              ),
            ],
          ),
        ),
        GlassSegmentedControl<int>(
          spec: spec,
          children: const <int, Widget>{
            0: Text('Day'),
            1: Text('Week'),
            2: Text('Month'),
          },
          groupValue: _tab,
          onValueChanged: (int v) => setState(() => _tab = v),
        ),
        GlassTabBar(
          spec: spec,
          currentIndex: _tab,
          onTap: (int v) => setState(() => _tab = v),
          items: const <GlassTabItem>[
            GlassTabItem(label: 'Home', icon: Icon(Icons.home_rounded)),
            GlassTabItem(label: 'Saved', icon: Icon(Icons.bookmark_rounded)),
            GlassTabItem(label: 'Profile', icon: Icon(Icons.person_rounded)),
          ],
        ),
      ],
    );
  }

  Widget _player(
    Widget Function(Widget child, {EdgeInsets? padding, double? radius}) glass,
    Color ink,
    List<Shadow> shadows,
  ) {
    TextStyle text(double size, [int weight = 500]) => type(
      size,
      weight: weight,
      color: ink,
      height: 1.3,
    ).copyWith(shadows: shadows);
    Widget button(String label, IconData icon, VoidCallback onPressed) =>
        GlassPressable(
          onPressed: onPressed,
          semanticsLabel: label,
          child: Icon(icon, size: 30, color: ink),
        );
    return glass(
      Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFFFFB020), Color(0xFFEC2178)],
                  ),
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Low Tide', style: text(17, 600)),
                    Text('Harbour Lights', style: text(13)),
                  ],
                ),
              ),
              const Icon(Icons.favorite_rounded),
            ],
          ),
          const Spacer(),
          GlassSlider(
            value: _at,
            semanticsLabel: 'Position in the song',
            onChanged: (double v) => setState(() => _at = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              button(
                'Previous song',
                Icons.skip_previous_rounded,
                () => setState(() => _at = 0),
              ),
              const SizedBox(width: Gap.l),
              button(
                _playing ? 'Pause the song' : 'Play the song',
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                () => setState(() => _playing = !_playing),
              ),
              const SizedBox(width: Gap.l),
              button(
                'Next song',
                Icons.skip_next_rounded,
                () => setState(() => _at = 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
