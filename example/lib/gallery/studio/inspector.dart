/// The inspector of the studio, made of the kit's own controls on a solid surface: the tabs,
/// their values, the code, and the bar with what to do with it all.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../backgrounds/player.dart';
import '../controls/code_block.dart';
import '../design/scroll.dart';
import '../design/tokens.dart';
import '../stage/stage.dart';
import 'model.dart';
import 'state.dart';

/// The colours that can be put into the glass.
const Map<int, String> tintColours = <int, String>{
  0: 'None',
  0x3B82F6: 'Blue',
  0x8B5CF6: 'Violet',
  0x10B981: 'Green',
  0xF59E0B: 'Amber',
  0xF43F5E: 'Rose',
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

  /// In a sheet: the code comes after the values, and there is no room to spare.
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
  // Open from the start where there is height for the values too.
  bool? _code;

  StudioModel get model => widget.model;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final double height = MediaQuery.sizeOf(context).height;
    final bool tall = height >= 700;
    final bool code = _code ?? height >= 820;
    Widget tabs = ValueListenableBuilder<StudioTab>(
      valueListenable: widget.tab,
      builder: (BuildContext context, StudioTab tab, _) =>
          GlassSegmentedControl<StudioTab>(
            children: const <StudioTab, Widget>{
              StudioTab.optics: Text('Optics', maxLines: 1),
              StudioTab.shape: Text('Shape', maxLines: 1),
              StudioTab.light: Text('Light', maxLines: 1),
              StudioTab.presets: Text('Looks', maxLines: 1),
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
            builder: (BuildContext context, StudioTab tab, _) => ListView(
              key: ValueKey<StudioTab>(tab),
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: Gap.m),
              children: <Widget>[
                ..._rows(context, tab),
                if (widget.phone) ...<Widget>[
                  const SizedBox(height: Gap.m),
                  _Code(model: model),
                ],
              ],
            ),
          ),
        ),
        if (!widget.phone && tall) ...<Widget>[
          Container(height: 1, color: shade.line),
          Align(
            alignment: Alignment.centerLeft,
            child: GlassPressable(
              onPressed: () => setState(() => _code = !code),
              semanticsLabel: code ? 'Hide the code' : 'Show the code',
              padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
              minSize: 36,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('Code', style: Type.ui(shade.ink)),
                  Icon(
                    code
                        ? Icons.expand_more_rounded
                        : Icons.chevron_right_rounded,
                    size: 18,
                    color: shade.ink,
                  ),
                ],
              ),
            ),
          ),
          if (code)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.24,
              ),
              child: SingleChildScrollView(child: _Code(model: model)),
            ),
          const SizedBox(height: Gap.xs),
        ],
        _Actions(model: model, address: widget.address),
      ],
    );
  }

  List<Widget> _rows(BuildContext context, StudioTab tab) {
    if (tab == StudioTab.presets) return <Widget>[_Looks(model: model)];
    final List<Widget> rows = <Widget>[];
    String group = '';
    void heading(String name) {
      group = name;
      rows.add(_Heading(name));
    }

    if (tab == StudioTab.shape) rows.addAll(_shapeRows(context));
    for (final SpecParam p in specParams) {
      if (p.tab != tab) continue;
      if (p.group != group) heading(p.group);
      rows.add(
        _Number(
          key: ValueKey<String>(p.name),
          model: model,
          label: p.label,
          help: p.help,
          min: p.min,
          max: p.max,
          initial: p.initial,
          get: () => p.get(model.state.spec),
          text: p.text,
          same: p.same,
          set: (double v) => model.change(
            model.state.copyWith(spec: p.put(model.state.spec, p.round(v))),
          ),
        ),
      );
    }
    return rows;
  }

  List<Widget> _shapeRows(BuildContext context) {
    final Shade shade = Shade.of(context);
    final Piece start = StudioState.startPieces.first;
    Widget size(
      String label,
      String help,
      double initial,
      double Function(Piece p) get,
      Piece Function(Piece p, double v) put,
    ) => _Number(
      key: ValueKey<String>(label),
      model: model,
      label: label,
      help: help,
      min: Piece.minSide,
      max: Piece.maxSide,
      initial: initial,
      get: () => get(model.piece),
      text: (double v) => '${v.round()} px',
      same: (double a, double b) => a.round() == b.round(),
      set: (double v) => model.setPiece(put(model.piece, v)),
    );
    return <Widget>[
      const _Heading('Glasses'),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.xs),
        child: Select<int>(
          model: model,
          select: () => model.state.pieces.length,
          builder: (BuildContext context, int count) => Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Number of glasses: $count',
                  style: Type.ui(shade.ink),
                ),
              ),
              GlassStepper(
                value: count.toDouble(),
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
            ],
          ),
        ),
      ),
      _Number(
        key: const ValueKey<String>('spacing'),
        model: model,
        label: 'Merge distance',
        help: 'Glasses closer than this flow into one.',
        min: 0,
        max: StudioState.maxSpacing,
        initial: StudioState.initial().spacing,
        get: () => model.state.spacing,
        text: (double v) => '${v.round()} px',
        same: (double a, double b) => a.round() == b.round(),
        set: (double v) =>
            model.change(model.state.copyWith(spacing: v.roundToDouble())),
      ),
      const _Heading('Size of the chosen glass'),
      size(
        'Width',
        'Or drag a corner of the glass.',
        start.width,
        (Piece p) => p.width,
        (Piece p, double v) => p.copyWith(width: v),
      ),
      size(
        'Height',
        'Arrow keys move a focused glass.',
        start.height,
        (Piece p) => p.height,
        (Piece p, double v) => p.copyWith(height: v),
      ),
      _Number(
        key: const ValueKey<String>('radius'),
        model: model,
        label: 'Corner radius',
        help: 'At most half the shorter side shows.',
        min: 0,
        max: StudioState.maxRadius,
        initial: presetOf(model.state.preset).radius,
        get: () => model.state.radius,
        text: (double v) => '${v.round()} px',
        same: (double a, double b) => a.round() == b.round(),
        set: (double v) =>
            model.change(model.state.copyWith(radius: v.roundToDouble())),
      ),
      const _Heading('Colour in the glass'),
      _Tint(model: model),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.xxs, Gap.m, Gap.xxs, 0),
    child: Semantics(
      header: true,
      child: Text(name, style: Type.h3(Shade.of(context).ink)),
    ),
  );
}

/// Two clicks close to each other, without holding up the first one.
class _DoubleClick extends StatefulWidget {
  const _DoubleClick({required this.onDoubleClick, required this.child});

  final VoidCallback onDoubleClick;
  final Widget child;

  @override
  State<_DoubleClick> createState() => _DoubleClickState();
}

class _DoubleClickState extends State<_DoubleClick> {
  Duration? _first;
  Offset _at = Offset.zero;
  bool _second = false;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (PointerDownEvent e) {
      final Duration? first = _first;
      _second =
          first != null &&
          e.timeStamp - first < kDoubleTapTimeout &&
          (e.position - _at).distance < 24;
      _first = _second ? null : e.timeStamp;
      _at = e.position;
    },
    onPointerUp: (PointerUpEvent e) {
      if (!_second || (e.position - _at).distance >= 24) return;
      // After the control below has taken the click.
      Timer.run(() {
        if (mounted) widget.onDoubleClick();
      });
    },
    child: widget.child,
  );
}

/// One number: its name, its value, a slider and a line that says what it does.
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
  final double initial;
  final double Function() get;
  final ValueChanged<double> set;
  final String Function(double v) text;
  final bool Function(double a, double b) same;

  void _reset() {
    set(initial);
    model.commit();
  }

  @override
  Widget build(BuildContext context) => Select<double>(
    model: model,
    select: get,
    builder: (BuildContext context, double value) {
      final Shade shade = Shade.of(context);
      final bool changed = !same(value, initial);
      return _DoubleClick(
        onDoubleClick: _reset,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xxs, Gap.xs, Gap.xxs, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 28,
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(label, style: Type.ui(shade.ink))),
                    if (changed)
                      GlassPressable(
                        onPressed: _reset,
                        semanticsLabel: 'Reset $label to ${text(initial)}',
                        minSize: 28,
                        child: Icon(
                          Icons.restart_alt_rounded,
                          size: 16,
                          color: shade.dim,
                        ),
                      ),
                    const SizedBox(width: Gap.xxs),
                    Text(
                      text(value),
                      style: Type.ui(changed ? shade.ink : shade.dim).copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              GlassSlider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                semanticsLabel: label,
                onChanged: set,
              ),
              Text(
                '$help Default ${text(initial)}.',
                style: type(12, color: shade.dim, height: 1.35),
              ),
            ],
          ),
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
      final Shade shade = Shade.of(context);
      final int colour = tint & 0xFFFFFF;
      final double strength = tint == 0 ? 0.5 : (tint >>> 24) / 255;
      void set(int rgb, double alpha) => model.change(
        model.state.copyWith(
          tint: rgb == 0 ? 0 : ((alpha * 255).round() << 24) | rgb,
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: Gap.xs),
          Wrap(
            spacing: Gap.xxs,
            children: <Widget>[
              for (final MapEntry<int, String> c in tintColours.entries)
                GlassPressable(
                  onPressed: () {
                    set(c.key, strength);
                    model.commit();
                  },
                  semanticsLabel: 'Tint: ${c.value}',
                  selected: colour == c.key,
                  minSize: 40,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.key == 0 ? null : Color(0xFF000000 | c.key),
                      border: Border.all(
                        color: colour == c.key
                            ? shade.ink
                            : shade.ink.withValues(alpha: 0.3),
                        width: colour == c.key ? 2.5 : 1,
                      ),
                    ),
                    child: c.key == 0
                        ? Icon(Icons.block_rounded, size: 14, color: shade.ink)
                        : null,
                  ),
                ),
            ],
          ),
          if (tint != 0) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text('Strength', style: Type.ui(shade.ink))),
                Text(
                  '${(strength * 100).round()} %',
                  style: Type.ui(shade.ink),
                ),
              ],
            ),
            GlassSlider(
              value: strength,
              min: 0.05,
              semanticsLabel: 'Strength of the tint',
              onChanged: (double v) => set(colour, v),
            ),
          ],
        ],
      );
    },
  );
}

/// The looks, each as a small piece of live glass.
class _Looks extends StatelessWidget {
  const _Looks({required this.model});

  final StudioModel model;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      final int across = room.maxWidth >= 460 ? 3 : 2;
      final double width = (room.maxWidth - (across - 1) * Gap.xs) / across;
      return Select<(String, String)>(
        model: model,
        select: () => (model.state.preset, model.state.wallpaper),
        builder: (BuildContext context, (String, String) now) => Padding(
          padding: const EdgeInsets.only(top: Gap.xs),
          child: Wrap(
            spacing: Gap.xs,
            runSpacing: Gap.xs,
            children: <Widget>[
              for (final Preset p in presets)
                SizedBox(
                  width: width,
                  child: _Look(
                    preset: p,
                    wallpaper: wallpaperOf(now.$2),
                    selected: p.id == now.$1,
                    onPressed: () => model.apply(p),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Look extends StatefulWidget {
  const _Look({
    required this.preset,
    required this.wallpaper,
    required this.selected,
    required this.onPressed,
  });

  final Preset preset;
  final Wallpaper wallpaper;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_Look> createState() => _LookState();
}

class _LookState extends State<_Look> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final Preset p = widget.preset;
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GlassPressable(
        onPressed: widget.onPressed,
        semanticsLabel: 'Look: ${p.name}',
        selected: widget.selected,
        radius: Round.card,
        padding: const EdgeInsets.all(Gap.xxs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 84,
              clipBehavior: Clip.antiAlias,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.selected ? shade.accent : shade.line,
                  width: widget.selected ? 2 : 1,
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: AppleTheme(
                data: stageTheme(
                  widget.wallpaper,
                  Theme.of(context).brightness,
                ),
                child: GlassScene(
                  // It moves while the pointer is over it.
                  background: MovingWallpaper(
                    wallpaper: widget.wallpaper,
                    playing: _over,
                    priority: 16,
                  ),
                  child: Center(
                    child: GlassSurface(
                      // Thick enough that the looks differ at this size.
                      thickness: 300,
                      spec: p.spec.copyWith(
                        blurSigma: p.spec.blurSigma * 0.4,
                        rimBlurSigma: p.spec.rimBlurSigma * 0.4,
                        shadowOpacity: p.spec.shadowOpacity * 0.5,
                      ),
                      borderRadius: p.radius * 0.4,
                      cornerExponent: p.spec.cornerExponent,
                      tint: p.tint == 0 ? null : Color(p.tint),
                      child: const SizedBox(width: 104, height: 60),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Gap.xxs),
            Text(p.name, style: Type.ui(shade.ink)),
          ],
        ),
      ),
    );
  }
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
    Widget words(
      String text,
      IconData icon,
      VoidCallback onPressed, {
      bool primary = false,
    }) {
      final Color ink = primary ? Colors.white : shade.ink;
      return GlassPressable(
        onPressed: onPressed,
        semanticsLabel: text,
        fill: primary ? const Color(0xFF1D5FD6) : shade.raised,
        minSize: 40,
        padding: EdgeInsets.symmetric(horizontal: narrow ? Gap.xs : Gap.s),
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

    Widget icon(String label, IconData data, VoidCallback? onPressed) =>
        GlassPressable(
          onPressed: onPressed,
          semanticsLabel: label,
          minSize: tiny ? 36 : 40,
          child: Icon(data, size: 20, color: shade.ink),
        );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Gap.xs,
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
