import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'controls.dart';
import 'rows.dart';

/// The presets and properties of a component, made of the kit's own controls. It lies on a
/// solid surface or in a sheet of glass, so it draws no ground of its own.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel(this.controller, {super.key});

  final PlaygroundController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Values>(
    valueListenable: controller,
    builder: (BuildContext context, Values values, _) {
      final Color ink = AppleTheme.of(context).colors.label;
      final ComponentSpec spec = controller.spec;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (spec.variants.isNotEmpty) ...<Widget>[
            RowGroup(
              title: 'Presets',
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xxs),
                  child: Wrap(
                    spacing: Gap.xs,
                    runSpacing: Gap.xs,
                    children: <Widget>[
                      for (final Variant v in spec.variants)
                        _PresetButton(
                          name: v.name,
                          selected: values == spec.valuesOf(v),
                          onPressed: () => controller.apply(v),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
          ],
          RowGroup(
            title: 'Properties',
            trailing: GlassPressable(
              onPressed: values == spec.defaults ? null : controller.reset,
              semanticsLabel: 'Reset the properties',
              padding: const EdgeInsets.symmetric(horizontal: Gap.s),
              child: Text('Reset all', style: Type.ui(ink)),
            ),
            children: <Widget>[
              for (final Control<Object> c in spec.controls)
                _row(context, c, values),
            ],
          ),
        ],
      );
    },
  );

  Widget _row(BuildContext context, Control<Object> c, Values values) {
    final Object now = values.map[c.id]!;
    final VoidCallback? reset = now == c.initial
        ? null
        : () => controller.set(c.id, c.initial);
    Widget row({String? value, Widget? control, Widget? below}) => PropertyRow(
      key: ValueKey<String>(c.id),
      label: c.label,
      value: value,
      onReset: reset,
      control: control,
      below: below,
    );
    switch (c) {
      case ChoiceControl():
        if (c.options.length <= ChoiceControl.segmentsUpTo) {
          return row(
            below: SizedBox(
              width: double.infinity,
              child: GlassSegmentedControl<String>(
                children: <String, Widget>{
                  for (final MapEntry<String, String> o in c.options.entries)
                    o.key: Text(o.value),
                },
                groupValue: values.choice(c.id),
                onValueChanged: (String v) => controller.set(c.id, v),
              ),
            ),
          );
        }
        return row(
          below: Padding(
            padding: const EdgeInsets.only(bottom: Gap.xs),
            child: Wrap(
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
          ),
        );
      case NumberControl():
        return row(
          value: c.text(values.number(c.id)),
          below: GlassSlider(
            value: values.number(c.id).clamp(c.min, c.max),
            min: c.min,
            max: c.max,
            divisions: c.divisions,
            semanticsLabel: c.label,
            onChanged: (double v) => controller.set(c.id, v),
          ),
        );
      case CountControl():
        return row(
          value: values.number(c.id).round().toString(),
          control: GlassStepper(
            value: values.number(c.id),
            min: c.min,
            max: c.max,
            semanticsLabel: c.label,
            onChanged: (double v) => controller.set(c.id, v),
          ),
        );
      case FlagControl():
        return row(
          control: GlassSwitch(
            value: values.flag(c.id),
            semanticsLabel: c.label,
            onChanged: (bool v) => controller.set(c.id, v),
          ),
        );
      case ColourControl():
        return row(
          value: c.options[now],
          below: Swatches(
            options: c.options,
            selected: values.map[c.id]! as int,
            prefix: c.label,
            onChanged: (int v) => controller.set(c.id, v),
          ),
        );
    }
  }
}

/// A preset as a button that says clearly whether it is the one shown.
class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.name,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color ink = AppleTheme.of(context).colors.label;
    return GlassPressable(
      onPressed: onPressed,
      semanticsLabel: 'Preset: $name',
      selected: selected,
      fill: selected ? const Color(0xFF1D5FD6) : ink.withValues(alpha: 0.08),
      padding: const EdgeInsets.symmetric(horizontal: Gap.m),
      child: Text(
        name,
        style: Type.ui(selected ? Colors.white : ink, weight: 600),
      ),
    );
  }
}
