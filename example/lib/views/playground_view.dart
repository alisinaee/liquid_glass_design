// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Interactive component playground exercising every Phase 3 `liquid_glass_design` widget.
class PlaygroundView extends StatefulWidget {
  const PlaygroundView({super.key});

  @override
  State<PlaygroundView> createState() => _PlaygroundViewState();
}

class _PlaygroundViewState extends State<PlaygroundView> {
  String _segment = 'Design';
  bool _notifications = true;
  bool _reducedMotion = false;
  double _slider = 0.65;
  String _lastAction = 'Ready';

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 820;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 28 : 16,
        24,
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
              Text(
                'Component Playground',
                style: theme.typography.title1.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Last action: $_lastAction',
                style: theme.typography.subheadline.copyWith(
                  color: theme.colors.sky.line,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Buttons',
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  GlassButton(
                    variant: GlassButtonVariant.prominent,
                    onPressed: () =>
                        setState(() => _lastAction = 'Prominent tap'),
                    child: const Text('Prominent'),
                  ),
                  GlassButton(
                    onPressed: () =>
                        setState(() => _lastAction = 'Regular tap'),
                    child: const Text('Regular'),
                  ),
                  GlassButton(
                    variant: GlassButtonVariant.tinted,
                    onPressed: () => setState(() => _lastAction = 'Tinted tap'),
                    child: const Text('Tinted'),
                  ),
                  GlassButton(
                    variant: GlassButtonVariant.icon,
                    semanticsLabel: 'Add',
                    onPressed: () => setState(() => _lastAction = 'Icon tap'),
                    child: const Icon(Icons.add),
                  ),
                  const GlassButton(
                    onPressed: null,
                    child: Text('Disabled'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Segmented Control',
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 320,
                child: GlassSegmentedControl<String>(
                  groupValue: _segment,
                  onValueChanged: (String v) => setState(() {
                    _segment = v;
                    _lastAction = 'Segment: $v';
                  }),
                  children: const <String, Widget>{
                    'Design': Text('Design'),
                    'Motion': Text('Motion'),
                    'Code': Text('Code'),
                  },
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Glass Switch',
                      style: theme.typography.headline.copyWith(
                        color: theme.colors.label,
                      ),
                    ),
                  ),
                  GlassSwitch(
                    value: _notifications,
                    onChanged: (bool v) => setState(() {
                      _notifications = v;
                      _lastAction = 'Switch: $v';
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Secondary Switch',
                      style: theme.typography.subheadline.copyWith(
                        color: theme.colors.secondaryLabel,
                      ),
                    ),
                  ),
                  GlassSwitch(
                    value: _reducedMotion,
                    activeColor: theme.colors.indigo.plate,
                    onChanged: (bool v) => setState(() {
                      _reducedMotion = v;
                      _lastAction = 'Secondary: $v';
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Glass Slider (${(_slider * 100).round()}%)',
                style: theme.typography.headline.copyWith(
                  color: theme.colors.label,
                ),
              ),
              const SizedBox(height: 6),
              GlassSlider(
                value: _slider,
                onChanged: (double v) => setState(() => _slider = v),
              ),
              const SizedBox(height: 22),
              GlassButton(
                variant: GlassButtonVariant.prominent,
                onPressed: () {
                  showGlassSheet<void>(
                    context: context,
                    builder: (BuildContext sheetContext) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Adaptive Glass Sheet',
                          style: theme.typography.title2.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colors.label,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bottom sheet on compact viewports, floating centered glass dialog on desktop and web.',
                          style: theme.typography.body.copyWith(
                            color: theme.colors.secondaryLabel,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GlassButton(
                          variant: GlassButtonVariant.prominent,
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Present Adaptive Glass Sheet'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: <Widget>[
            GlassContextMenu(
              items: <GlassMenuItem>[
                GlassMenuItem(
                  label: 'Copy Install Command',
                  icon: const Icon(Icons.copy_rounded),
                  onSelected: () =>
                      setState(() => _lastAction = 'Copied install'),
                ),
                GlassMenuItem(
                  label: 'View on pub.dev',
                  icon: const Icon(Icons.open_in_new_rounded),
                  onSelected: () =>
                      setState(() => _lastAction = 'Opened pub.dev'),
                ),
                GlassMenuItem(
                  label: 'Reset Lab',
                  icon: const Icon(Icons.restart_alt_rounded),
                  destructive: true,
                  onSelected: () => setState(() => _lastAction = 'Reset lab'),
                ),
              ],
            ),
            GlassPopover(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Glass Popover',
                    style: theme.typography.headline.copyWith(
                      color: theme.colors.label,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Automatically adapts across Impeller shader, fast BackdropFilter fallback, and high-contrast Tier 3.',
                    style: theme.typography.subheadline.copyWith(
                      color: theme.colors.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
