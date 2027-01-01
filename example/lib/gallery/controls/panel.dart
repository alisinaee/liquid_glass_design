import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'controls.dart';

/// The controls of a component, made of the kit's own. It lies on a solid surface or in a
/// sheet of glass, so it draws no ground of its own.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel(this.controller, {super.key});

  final PlaygroundController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Values>(
    valueListenable: controller,
    builder: (BuildContext context, Values values, _) {
      final AppleThemeData theme = AppleTheme.of(context);
      final Color ink = theme.colors.label;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Properties', style: Type.h3(ink)),
                ),
              ),
              GlassPressable(
                onPressed: values == controller.spec.defaults
                    ? null
                    : controller.reset,
                semanticsLabel: 'Reset the properties',
                padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                child: Text('Reset', style: Type.ui(ink)),
              ),
            ],
          ),
          for (final Control<Object> c in controller.spec.controls)
            Padding(
              padding: const EdgeInsets.only(top: Gap.m),
              child: _row(context, c, values),
            ),
        ],
      );
    },
  );

  Widget _row(BuildContext context, Control<Object> c, Values values) {
    final Color ink = AppleTheme.of(context).colors.label;
    final Widget name = Text(c.label, style: Type.ui(ink));
    // A label beside its value, and a control below.
    Widget stacked(Widget control, [String? value]) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: name),
            if (value != null)
              Text(
                value,
                style: Type.ui(ink.withValues(alpha: 0.72)).copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.xs),
        control,
      ],
    );
    Widget beside(Widget control) => Row(
      children: <Widget>[
        Expanded(child: name),
        control,
      ],
    );
    switch (c) {
      case ChoiceControl():
        if (c.options.length <= ChoiceControl.segmentsUpTo) {
          return stacked(
            GlassSegmentedControl<String>(
              children: <String, Widget>{
                for (final MapEntry<String, String> o in c.options.entries)
                  o.key: Text(o.value),
              },
              groupValue: values.choice(c.id),
              onValueChanged: (String v) => controller.set(c.id, v),
            ),
          );
        }
        return stacked(
          Wrap(
            spacing: Gap.xs,
            runSpacing: Gap.xs,
            children: <Widget>[
              for (final MapEntry<String, String> o in c.options.entries)
                GlassChip(
                  label: o.value,
                  selected: values.choice(c.id) == o.key,
                  onPressed: () => controller.set(c.id, o.key),
                ),
            ],
          ),
        );
      case NumberControl():
        return stacked(
          GlassSlider(
            value: values.number(c.id).clamp(c.min, c.max),
            min: c.min,
            max: c.max,
            divisions: c.divisions,
            semanticsLabel: c.label,
            onChanged: (double v) => controller.set(c.id, v),
          ),
          c.text(values.number(c.id)),
        );
      case CountControl():
        return beside(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(values.number(c.id).round().toString(), style: Type.ui(ink)),
              const SizedBox(width: Gap.s),
              GlassStepper(
                value: values.number(c.id),
                min: c.min,
                max: c.max,
                semanticsLabel: c.label,
                onChanged: (double v) => controller.set(c.id, v),
              ),
            ],
          ),
        );
      case FlagControl():
        return beside(
          GlassSwitch(
            value: values.flag(c.id),
            semanticsLabel: c.label,
            onChanged: (bool v) => controller.set(c.id, v),
          ),
        );
      case ColourControl():
        final int now = values.map[c.id]! as int;
        return stacked(
          Wrap(
            spacing: Gap.xxs,
            children: <Widget>[
              for (final MapEntry<int, String> o in c.options.entries)
                GlassPressable(
                  onPressed: () => controller.set(c.id, o.key),
                  semanticsLabel: '${c.label}: ${o.value}',
                  selected: now == o.key,
                  minSize: 36,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: o.key == 0 ? null : Color(o.key),
                      border: Border.all(
                        color: now == o.key ? ink : ink.withValues(alpha: 0.3),
                        width: now == o.key ? 2.5 : 1,
                      ),
                    ),
                    child: o.key == 0
                        ? Icon(Icons.block_rounded, size: 14, color: ink)
                        : null,
                  ),
                ),
            ],
          ),
          c.options[now],
        );
    }
  }
}
