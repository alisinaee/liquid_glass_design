// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Interactive Glass Inspector mirroring `res_web/lab.html`.
class LabView extends StatefulWidget {
  const LabView({
    super.key,
    required this.tier,
    required this.onTierChanged,
    required this.spec,
    required this.onSpecChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final GlassRendererTier tier;
  final ValueChanged<GlassRendererTier> onTierChanged;
  final GlassOpticalSpec spec;
  final ValueChanged<GlassOpticalSpec> onSpecChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<LabView> createState() => _LabViewState();
}

class _LabViewState extends State<LabView> {
  double _avgFrameMs = 0.0;
  double _fps = 60.0;
  String _preset = 'resWeb';

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) {
      return;
    }
    double totalMs = 0.0;
    for (final FrameTiming t in timings) {
      totalMs += t.totalSpan.inMicroseconds / 1000.0;
    }
    final double avg = totalMs / timings.length;
    if (avg <= 0) {
      return;
    }
    setState(() {
      _avgFrameMs = avg;
      _fps = (1000.0 / avg).clamp(1.0, 120.0);
    });
  }

  void _applyPreset(String name) {
    setState(() => _preset = name);
    final GlassOpticalSpec next = switch (name) {
      'iosRegular' => GlassOpticalSpec.iosRegular,
      'iosClear' => GlassOpticalSpec.iosClear,
      'frosted' => GlassOpticalSpec.frosted,
      'droplet' => GlassOpticalSpec.droplet,
      _ => GlassOpticalSpec.resWebDefault,
    };
    widget.onSpecChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 820;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 28 : 16,
        isWide ? 24 : 16,
        isWide ? 28 : 16,
        112,
      ),
      children: <Widget>[
        GlassSurface(
          borderRadius: theme.radii.card,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Glass Inspector',
                        style: theme.typography.title1.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colors.label,
                        ),
                      ),
                      Text(
                        'Live 3-tier renderer switcher and optical parameter lab',
                        style: theme.typography.subheadline.copyWith(
                          color: theme.colors.secondaryLabel,
                        ),
                      ),
                    ],
                  ),
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: theme.colors.green.plate.withValues(alpha: 0.2),
                      shape: SuperellipseBorder(radius: theme.radii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        '${_fps.toStringAsFixed(0)} FPS · ${_avgFrameMs.toStringAsFixed(1)} ms',
                        style: AppleTypography.tabularFigures(
                          theme.typography.caption1.copyWith(
                            color: theme.colors.green.line,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Renderer Tier',
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 8),
              GlassSegmentedControl<GlassRendererTier>(
                groupValue: widget.tier,
                onValueChanged: widget.onTierChanged,
                children: const <GlassRendererTier, Widget>{
                  GlassRendererTier.impellerShader: Text('Tier 1 · Impeller'),
                  GlassRendererTier.fastFallback: Text('Tier 2 · Fallback'),
                  GlassRendererTier.accessible: Text('Tier 3 · Accessible'),
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Dark Mode',
                      style: theme.typography.headline.copyWith(
                        color: theme.colors.label,
                      ),
                    ),
                  ),
                  GlassSwitch(
                    value: widget.darkMode,
                    semanticsLabel: 'Toggle dark mode',
                    onChanged: widget.onDarkModeChanged,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Optical Preset',
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final (String id, String label)
                      in const <(String, String)>[
                    ('resWeb', 'ResWeb Default'),
                    ('iosRegular', 'iOS Regular'),
                    ('iosClear', 'iOS Clear'),
                    ('frosted', 'Frosted'),
                    ('droplet', 'Droplet'),
                  ])
                    GlassButton(
                      variant: _preset == id
                          ? GlassButtonVariant.prominent
                          : GlassButtonVariant.regular,
                      onPressed: () => _applyPreset(id),
                      child: Text(label),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _LabeledSlider(
                label: 'Blur Sigma',
                valueLabel: widget.spec.blurSigma.toStringAsFixed(1),
                value: widget.spec.blurSigma,
                max: 48,
                onChanged: (double v) =>
                    widget.onSpecChanged(widget.spec.copyWith(blurSigma: v)),
              ),
              _LabeledSlider(
                label: 'Edge Bend (Refraction)',
                valueLabel: widget.spec.edgeBend.toStringAsFixed(0),
                value: widget.spec.edgeBend,
                max: 150,
                onChanged: (double v) =>
                    widget.onSpecChanged(widget.spec.copyWith(edgeBend: v)),
              ),
              _LabeledSlider(
                label: 'Rim Strength',
                valueLabel: widget.spec.rimStrength.toStringAsFixed(2),
                value: widget.spec.rimStrength,
                max: 2,
                onChanged: (double v) =>
                    widget.onSpecChanged(widget.spec.copyWith(rimStrength: v)),
              ),
              _LabeledSlider(
                label: 'Tint (-1 dark .. +1 light)',
                valueLabel: widget.spec.tint.toStringAsFixed(2),
                value: widget.spec.tint,
                min: -1,
                onChanged: (double v) =>
                    widget.onSpecChanged(widget.spec.copyWith(tint: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassSurface(
          spec: widget.spec,
          borderRadius: theme.radii.card,
          draggable: true,
          interactive: true,
          hoverGlow: 0.25,
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Draggable Live Glass Sample',
                style: theme.typography.title2.copyWith(
                  color: theme.colors.label,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Drag this card over the ambient orbs to inspect refraction, rim highlights, and tier fallback behavior.',
                style: theme.typography.body.copyWith(
                  color: theme.colors.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: theme.typography.subheadline.copyWith(
                    color: theme.colors.label,
                  ),
                ),
              ),
              Text(
                valueLabel,
                style: AppleTypography.tabularFigures(
                  theme.typography.caption1.copyWith(
                    color: theme.colors.sky.line,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GlassSlider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
