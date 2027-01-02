/// The inspector of the studio, made of the kit's own controls on a solid surface: the looks,
/// the values to adjust, the code, and the bar with what to do with it all.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/code_block.dart';
import '../controls/look_picker.dart';
import '../controls/rows.dart';
import '../design/scroll.dart';
import '../design/tokens.dart';
import 'feel.dart';
import 'model.dart';
import 'state.dart';

/// The colours that can be put into the glass.
const Map<int, String> tintColours = <int, String>{
  0: 'None',
  0xF59E0B: 'Amber',
  0xF43F5E: 'Rose',
  0x8B5CF6: 'Violet',
  0x3B82F6: 'Blue',
  0x0EA5E9: 'Ocean',
  0x10B981: 'Green',
};

/// The link that shows the studio as it is at [address].
String shareLink(String address) {
  final String site = kIsWeb
      ? '${Uri.base.removeFragment()}'
      : 'https://alisinaee.github.io/liquid_glass_design/';
  return '$site#$address';
}

class Inspector extends StatefulWidget {
  const Inspector({
    super.key,
    required this.model,
    required this.tab,
    required this.address,
    required this.phone,
    this.dragHandle,
  });

  final StudioModel model;
  final ValueNotifier<StudioTab> tab;

  /// The address of what is shown, for the link.
  final String Function() address;

  /// In a sheet: the looks are one strip while there is little room.
  final bool phone;

  /// Wraps the tabs, so that the sheet can be dragged there too.
  final Widget Function(Widget child)? dragHandle;

  @override
  State<Inspector> createState() => _InspectorState();
}

class _InspectorState extends State<Inspector> {
  final SmoothScrollController _scroll = SmoothScrollController(
    debugLabel: 'studio inspector',
  );

  // Which folds are open, and which group of looks is shown; kept while tabs change.
  final Set<String> _open = <String>{};
  PresetGroup? _filter;

  StudioModel get model => widget.model;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget tabs = ValueListenableBuilder<StudioTab>(
      valueListenable: widget.tab,
      builder: (BuildContext context, StudioTab tab, _) =>
          GlassSegmentedControl<StudioTab>(
            children: const <StudioTab, Widget>{
              StudioTab.looks: Text('Looks', maxLines: 1),
              StudioTab.adjust: Text('Adjust', maxLines: 1),
              StudioTab.code: Text('Code', maxLines: 1),
            },
            groupValue: tab,
            onValueChanged: (StudioTab to) {
              widget.tab.value = to;
              if (_scroll.hasClients) _scroll.jumpTo(0);
            },
          ),
    );
    tabs = widget.dragHandle?.call(tabs) ?? tabs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        tabs,
        const SizedBox(height: Gap.xs),
        Expanded(
          child: ValueListenableBuilder<StudioTab>(
            valueListenable: widget.tab,
            builder: (BuildContext context, StudioTab tab, _) => switch (tab) {
              StudioTab.looks => _looks(context),
              StudioTab.adjust => _list(tab, <Widget>[
                _Feels(model: model),
                _Shape(model: model),
                _all(context),
              ]),
              StudioTab.code => _list(tab, <Widget>[_Code(model: model)]),
            },
          ),
        ),
        const SizedBox(height: Gap.xs),
        _Actions(model: model, address: widget.address),
      ],
    );
  }

  Widget _list(StudioTab tab, List<Widget> children) => ListView(
    key: ValueKey<StudioTab>(tab),
    controller: _scroll,
    padding: const EdgeInsets.only(bottom: Gap.m),
    children: children,
  );

  Widget _looks(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      if (widget.phone && room.maxHeight < 300) {
        return ListView(
          key: const ValueKey<String>('strip'),
          controller: _scroll,
          padding: EdgeInsets.zero,
          children: <Widget>[
            Select<String>(
              model: model,
              select: () => model.state.preset,
              builder: (BuildContext context, String preset) => LookPicker(
                compact: room.maxHeight < 126,
                selected: preset,
                onChanged: model.apply,
              ),
            ),
          ],
        );
      }
      return _Grid(
        model: model,
        scroll: _scroll,
        width: room.maxWidth,
        filter: _filter,
        onFilter: (PresetGroup? g) {
          setState(() => _filter = g);
          if (_scroll.hasClients) _scroll.jumpTo(0);
        },
      );
    },
  );

  // Every value of the spec, folded away.
  Widget _all(BuildContext context) {
    final bool open = _open.contains('All values');
    void toggle(String name) => setState(
      () => _open.contains(name) ? _open.remove(name) : _open.add(name),
    );
    final Map<String, List<SpecParam>> groups = <String, List<SpecParam>>{};
    for (final SpecParam p in specParams) {
      (groups[p.group] ??= <SpecParam>[]).add(p);
    }
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Fold(
        title: 'All values',
        open: open,
        onToggle: () => toggle('All values'),
        children: <Widget>[
          for (final MapEntry<String, List<SpecParam>> g in groups.entries)
            Select<bool>(
              model: model,
              select: () {
                final GlassOpticalSpec base = presetOf(model.state.preset).spec;
                return g.value.any(
                  (SpecParam p) =>
                      !p.same(p.get(model.state.spec), p.get(base)),
                );
              },
              builder: (BuildContext context, bool changed) => Fold(
                title: g.key,
                changed: changed,
                open: _open.contains(g.key),
                onToggle: () => toggle(g.key),
                children: <Widget>[
                  for (final SpecParam p in g.value)
                    _Number(
                      key: ValueKey<String>(p.name),
                      model: model,
                      label: p.label,
                      help: p.help,
                      min: p.min,
                      max: p.max,
                      initial: () => p.get(presetOf(model.state.preset).spec),
                      get: () => p.get(model.state.spec),
                      text: p.text,
                      same: p.same,
                      set: (double v) => model.change(
                        model.state.copyWith(
                          spec: p.put(model.state.spec, p.round(v)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The looks by group, two to a row, each over the background of its scene. Only the rows
/// on the screen are built.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.model,
    required this.scroll,
    required this.width,
    required this.filter,
    required this.onFilter,
  });

  final StudioModel model;
  final ScrollController scroll;
  final double width;
  final PresetGroup? filter;
  final ValueChanged<PresetGroup?> onFilter;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final int across = width >= 560 ? 3 : 2;
    final double card = (width - (across - 1) * Gap.xs) / across;
    final double height = ((card - 6) * 0.72).roundToDouble();
    final List<Widget Function()> rows = <Widget Function()>[
      () => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          children: <Widget>[
            for (final PresetGroup? g in <PresetGroup?>[
              null,
              ...PresetGroup.values,
            ])
              GlassPressable(
                onPressed: () => onFilter(g),
                semanticsLabel: 'Show ${g?.label ?? 'All'}',
                selected: filter == g,
                fill: filter == g ? shade.raised : null,
                padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                child: Text(
                  g?.label ?? 'All',
                  style: Type.ui(
                    filter == g ? shade.ink : shade.dim,
                    weight: filter == g ? 700 : 500,
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
    for (final PresetGroup g in PresetGroup.values) {
      if (filter != null && filter != g) continue;
      final List<Preset> of = presets
          .where((Preset p) => p.group == g)
          .toList();
      rows.add(
        () => Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xxs, Gap.m, 0, Gap.xs),
          child: Semantics(
            header: true,
            child: Text(g.label, style: Type.h3(shade.ink)),
          ),
        ),
      );
      for (int i = 0; i < of.length; i += across) {
        rows.add(
          () => Padding(
            padding: const EdgeInsets.only(bottom: Gap.xs),
            child: Select<String>(
              model: model,
              select: () => presetOf(model.state.preset).id,
              builder: (BuildContext context, String chosen) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int j = 0; j < across; j++) ...<Widget>[
                    if (j > 0) const SizedBox(width: Gap.xs),
                    Expanded(
                      child: i + j < of.length
                          ? LookCard(
                              preset: of[i + j],
                              height: height,
                              selected: chosen == of[i + j].id,
                              onPressed: () => model.apply(of[i + j]),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }
    }
    return ListView.builder(
      key: const ValueKey<StudioTab>(StudioTab.looks),
      controller: scroll,
      padding: const EdgeInsets.only(bottom: Gap.m),
      itemCount: rows.length,
      itemBuilder: (BuildContext context, int i) => rows[i](),
    );
  }
}

/// The five big sliders.
class _Feels extends StatelessWidget {
  const _Feels({required this.model});

  final StudioModel model;

  @override
  Widget build(BuildContext context) => RowGroup(
    title: 'Feel',
    children: <Widget>[
      for (final Feel f in feels)
        Select<(double, bool)>(
          model: model,
          select: () => (
            f.of(model.state.spec),
            f.changed(model.state.spec, presetOf(model.state.preset).spec),
          ),
          builder: (BuildContext context, (double, bool) now) {
            void set(GlassOpticalSpec spec) =>
                model.change(model.state.copyWith(spec: spec));
            return PropertyRow(
              label: f.label,
              help: f.help,
              value: '${now.$1.round()}',
              onReset: now.$2
                  ? () {
                      set(
                        f.restore(
                          model.state.spec,
                          presetOf(model.state.preset).spec,
                        ),
                      );
                      model.commit();
                    }
                  : null,
              below: GlassSlider(
                value: now.$1,
                max: 100,
                divisions: 100,
                semanticsLabel: f.label,
                onChanged: (double v) => set(f.apply(model.state.spec, v)),
              ),
            );
          },
        ),
    ],
  );
}

/// Corners, colour and the glasses themselves.
class _Shape extends StatelessWidget {
  const _Shape({required this.model});

  final StudioModel model;

  @override
  Widget build(BuildContext context) => Select<(StudioSubject, int)>(
    model: model,
    select: () => (model.state.subject, model.state.pieces.length),
    builder: (BuildContext context, (StudioSubject, int) now) {
      final bool shapes = now.$1 == StudioSubject.shapes;
      Widget size(
        String label,
        String help,
        double Function(Piece p) get,
        Piece Function(Piece p, double v) put,
      ) => _Number(
        key: ValueKey<String>(label),
        model: model,
        label: label,
        help: help,
        min: Piece.minSide,
        max: Piece.maxSide,
        initial: () => get(
          presetOf(model.state.preset).pieces[model.selected.clamp(
            0,
            presetOf(model.state.preset).pieces.length - 1,
          )],
        ),
        get: () => get(model.piece),
        text: (double v) => '${v.round()} px',
        same: (double a, double b) => a.round() == b.round(),
        set: (double v) => model.setPiece(put(model.piece, v)),
      );
      return RowGroup(
        title: 'Shape',
        children: <Widget>[
          _Number(
            key: const ValueKey<String>('radius'),
            model: model,
            label: 'Corner radius',
            help: 'At most half the shorter side shows.',
            min: 0,
            max: StudioState.maxRadius,
            initial: () => presetOf(model.state.preset).radius,
            get: () => model.state.radius,
            text: (double v) => '${v.round()} px',
            same: (double a, double b) => a.round() == b.round(),
            set: (double v) =>
                model.change(model.state.copyWith(radius: v.roundToDouble())),
          ),
          _Tint(model: model),
          if (shapes) ...<Widget>[
            PropertyRow(
              label: 'Glasses',
              value: '${now.$2}',
              control: GlassStepper(
                value: now.$2.toDouble(),
                min: 1,
                max: StudioState.spare.length.toDouble(),
                semanticsLabel: 'Number of glasses',
                onChanged: (double v) {
                  model
                    ..change(model.state.withCount(v.round()))
                    ..selected = v.round() - 1
                    ..commit();
                },
              ),
            ),
            _Number(
              key: const ValueKey<String>('spacing'),
              model: model,
              label: 'Merge distance',
              help: 'Glasses closer than this flow into one.',
              min: 0,
              max: StudioState.maxSpacing,
              initial: () => presetOf(model.state.preset).spacing,
              get: () => model.state.spacing,
              text: (double v) => '${v.round()} px',
              same: (double a, double b) => a.round() == b.round(),
              set: (double v) => model.change(
                model.state.copyWith(spacing: v.roundToDouble()),
              ),
            ),
            size(
              'Width',
              'Of the chosen glass. Or drag one of its corners.',
              (Piece p) => p.width,
              (Piece p, double v) => p.copyWith(width: v),
            ),
            size(
              'Height',
              'Arrow keys move a focused glass.',
              (Piece p) => p.height,
              (Piece p, double v) => p.copyWith(height: v),
            ),
          ],
        ],
      );
    },
  );
}

/// One number of the state: a line with its name and value, and a slider.
class _Number extends StatelessWidget {
  const _Number({
    super.key,
    required this.model,
    required this.label,
    required this.help,
    required this.min,
    required this.max,
    required this.initial,
    required this.get,
    required this.set,
    required this.text,
    required this.same,
  });

  final StudioModel model;
  final String label;
  final String help;
  final double min;
  final double max;

  /// What the chosen look has.
  final double Function() initial;
  final double Function() get;
  final ValueChanged<double> set;
  final String Function(double v) text;
  final bool Function(double a, double b) same;

  @override
  Widget build(BuildContext context) => Select<(double, double)>(
    model: model,
    select: () => (get(), initial()),
    builder: (BuildContext context, (double, double) now) {
      final (double value, double from) = now;
      return PropertyRow(
        label: label,
        help: help,
        value: text(value),
        resetLabel: 'Reset $label to ${text(from)}',
        onReset: same(value, from)
            ? null
            : () {
                set(from);
                model.commit();
              },
        below: GlassSlider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          semanticsLabel: label,
          onChanged: set,
        ),
      );
    },
  );
}

class _Tint extends StatelessWidget {
  const _Tint({required this.model});

  final StudioModel model;

  @override
  Widget build(BuildContext context) => Select<int>(
    model: model,
    select: () => model.state.tint,
    builder: (BuildContext context, int tint) {
      final int colour = tint & 0xFFFFFF;
      final double strength = tint == 0 ? 0.5 : (tint >>> 24) / 255;
      void set(int rgb, double alpha) => model.change(
        model.state.copyWith(
          tint: rgb == 0 ? 0 : ((alpha * 255).round() << 24) | rgb,
        ),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PropertyRow(
            label: 'Tint',
            value: tintColours[colour] ?? 'Custom',
            below: Swatches(
              options: <int, String>{
                for (final MapEntry<int, String> c in tintColours.entries)
                  c.key == 0 ? 0 : 0xFF000000 | c.key: c.value,
              },
              selected: colour == 0 ? 0 : 0xFF000000 | colour,
              prefix: 'Tint',
              onChanged: (int v) {
                set(v & 0xFFFFFF, strength);
                model.commit();
              },
            ),
          ),
          if (tint != 0)
            PropertyRow(
              label: 'Strength',
              value: '${(strength * 100).round()} %',
              below: GlassSlider(
                value: strength,
                min: 0.05,
                semanticsLabel: 'Strength of the tint',
                onChanged: (double v) => set(colour, v),
              ),
            ),
        ],
      );
    },
  );
}

/// The code of what is shown. While something is dragged it follows a few times a second,
/// not in every frame: laying out the text is work that the glass should not wait for.
class _Code extends StatefulWidget {
  const _Code({required this.model});

  final StudioModel model;

  @override
  State<_Code> createState() => _CodeState();
}

class _CodeState extends State<_Code> {
  // Highlighting the code anew is work that a drag cannot spare: once it rests.
  static const Duration _rest = Duration(milliseconds: 250);

  late String _code = widget.model.state.code;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_changed);
  }

  void _changed() {
    _wait?.cancel();
    _wait = Timer(_rest, () {
      final String code = widget.model.state.code;
      if (mounted && code != _code) setState(() => _code = code);
    });
  }

  @override
  void dispose() {
    widget.model.removeListener(_changed);
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CodeBlock(_code));
}

/// Copy, share, undo, redo and reset: always in reach.
class _Actions extends StatelessWidget {
  const _Actions({required this.model, required this.address});

  final StudioModel model;
  final String Function() address;

  Future<void> _share(BuildContext context) async {
    model.commit();
    await Clipboard.setData(ClipboardData(text: shareLink(address())));
    if (context.mounted) {
      showGlassToast(context: context, message: 'Link copied');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    // The narrowest sheets have room for one word.
    final bool narrow = MediaQuery.sizeOf(context).width < 430;
    final bool tiny = MediaQuery.sizeOf(context).width < 360;
    // A short screen has room for one line of icons only.
    final bool short = MediaQuery.sizeOf(context).height < 500;
    Widget words(
      String text,
      IconData icon,
      VoidCallback onPressed, {
      bool primary = false,
    }) {
      final Color ink = primary ? Colors.white : shade.ink;
      if (short) {
        return Hint(
          text,
          above: true,
          child: GlassPressable(
            onPressed: onPressed,
            semanticsLabel: text,
            fill: primary ? const Color(0xFF1D5FD6) : shade.raised,
            minSize: 36,
            child: Icon(icon, size: 18, color: ink),
          ),
        );
      }
      return GlassPressable(
        onPressed: onPressed,
        semanticsLabel: text,
        fill: primary ? const Color(0xFF1D5FD6) : shade.raised,
        padding: EdgeInsets.symmetric(horizontal: narrow ? Gap.xs : 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!tiny) ...<Widget>[
              Icon(icon, size: 16, color: ink),
              const SizedBox(width: 6),
            ],
            Text(
              narrow ? text.split(' ').first : text,
              style: Type.ui(ink, weight: 600),
            ),
          ],
        ),
      );
    }

    Widget icon(String label, IconData data, VoidCallback? onPressed) => Hint(
      label,
      above: true,
      child: GlassPressable(
        onPressed: onPressed,
        semanticsLabel: label,
        minSize: 36,
        child: Icon(data, size: 20, color: shade.ink),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Gap.xxs,
      runSpacing: Gap.xxs,
      children: <Widget>[
        Wrap(
          spacing: Gap.xs,
          runSpacing: Gap.xxs,
          children: <Widget>[
            words('Copy code', Icons.copy_rounded, () {
              model.commit();
              copyText(context, model.state.code).ignore();
            }, primary: true),
            words('Share link', Icons.link_rounded, () => _share(context)),
          ],
        ),
        ListenableBuilder(
          listenable: model,
          builder: (BuildContext context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              icon(
                'Undo',
                Icons.undo_rounded,
                model.canUndo ? model.undo : null,
              ),
              icon(
                'Redo',
                Icons.redo_rounded,
                model.canRedo ? model.redo : null,
              ),
              icon(
                'Reset everything',
                Icons.restart_alt_rounded,
                model.state == StudioState.initial() ? null : model.reset,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
